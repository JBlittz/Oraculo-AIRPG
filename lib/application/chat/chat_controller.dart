import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/ids.dart';
import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/repositories/chat_repository.dart';
import '../prompts/prompt_registry.dart';
import '../runtime/model_runtime_controller.dart';
import 'context_window_planner.dart';

enum ChatPhase { idle, loadingModel, generating }

/// Estado e casos de uso de uma conversa: carregar histórico, enviar mensagem,
/// receber a resposta em streaming e interromper.
class ChatController extends ChangeNotifier {
  ChatController({
    required this._repository,
    required this._runtime,
    this.planner = const ContextWindowPlanner(),
    this._sessionId,
    this.pageSize = 60,
  });

  final ChatRepository _repository;
  final ModelRuntimeController _runtime;
  final ContextWindowPlanner planner;
  final int pageSize;

  String? _sessionId;
  ChatSession? _session;
  final List<ChatMessage> _messages = [];
  bool _hasOlder = false;
  bool _loadingHistory = false;
  ChatPhase _phase = ChatPhase.idle;
  String? _error;
  bool _disposed = false;

  /// Texto parcial da resposta em andamento (atualizado a cada fragmento).
  final ValueNotifier<String> streamingText = ValueNotifier('');

  String? get sessionId => _sessionId;
  ChatSession? get session => _session;
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get hasOlder => _hasOlder;
  bool get loadingHistory => _loadingHistory;
  ChatPhase get phase => _phase;
  bool get isBusy => _phase != ChatPhase.idle;
  String? get error => _error;

  Future<void> load() async {
    final id = _sessionId;
    if (id == null) return;
    _loadingHistory = true;
    _notify();
    try {
      _session = await _repository.getSession(id);
      final recent = await _repository.recentMessages(id, limit: pageSize);
      _messages
        ..clear()
        ..addAll(recent);
      _hasOlder = recent.length >= pageSize;
    } finally {
      _loadingHistory = false;
      _notify();
    }
  }

  Future<void> loadOlder() async {
    final id = _sessionId;
    if (id == null || !_hasOlder || _loadingHistory || _messages.isEmpty) {
      return;
    }
    _loadingHistory = true;
    _notify();
    try {
      final older = await _repository.messagesBefore(
        id,
        _messages.first.createdAt,
        limit: pageSize,
      );
      _messages.insertAll(0, older);
      _hasOlder = older.length >= pageSize;
    } finally {
      _loadingHistory = false;
      _notify();
    }
  }

  void clearError() {
    _error = null;
    _notify();
  }

  /// Envia a mensagem do jogador e gera a resposta do Mestre.
  /// Retorna `false` se a mensagem não foi aceita (vazia ou geração em curso).
  Future<bool> send(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || isBusy) return false;

    _error = null;
    final model = _runtime.selectedModel;
    if (model == null) {
      _error =
          'Nenhum modelo instalado. Baixe o Gemma 4 E4B para conversar com o '
          'Mestre.';
      _notify();
      return false;
    }

    // 1. Garante o modelo na memória.
    if (!_runtime.state.isReady) {
      _phase = ChatPhase.loadingModel;
      _notify();
      try {
        await _runtime.ensureLoaded();
      } on AiProviderException catch (e) {
        _phase = ChatPhase.idle;
        _error = e.message;
        _notify();
        return false;
      } catch (e) {
        _phase = ChatPhase.idle;
        _error = 'Não foi possível carregar o modelo: $e';
        _notify();
        return false;
      }
    }

    // 2. Persiste a mensagem do jogador (cria a conversa se for a primeira).
    final prompt = await _promptForSession();
    final previous = List<ChatMessage>.of(_messages);
    var sessionId = _sessionId;
    if (sessionId == null) {
      final created = await _repository.createSession(
        title: _titleFrom(text),
        modelId: model.id,
        promptId: prompt.id,
        promptVersion: prompt.version,
      );
      sessionId = created.id;
      _sessionId = sessionId;
      _session = created;
    }
    final userMessage = ChatMessage(
      id: newId(),
      sessionId: sessionId,
      role: MessageRole.user,
      content: text,
      createdAt: DateTime.now(),
    );
    await _repository.addMessage(userMessage);
    _messages.add(userMessage);

    // 3. Gera a resposta.
    _phase = ChatPhase.generating;
    streamingText.value = '';
    _notify();

    final settings = _runtime.settings;
    final history = planner.plan(
      systemPrompt: prompt.text,
      previous: previous,
      userMessage: text,
      settings: settings,
    );
    final provider = _runtime.activeProvider!;
    final buffer = StringBuffer();
    final watch = Stopwatch()..start();
    Duration? firstChunk;
    var chunks = 0;
    var stopReason = GenerationStopReason.completed;
    try {
      final stream = provider.generate(
        GenerationRequest(
          conversationId: sessionId,
          systemPrompt: prompt.text,
          history: history,
          userMessage: text,
          settings: settings,
        ),
      );
      await for (final event in stream) {
        switch (event) {
          case GenerationChunk(:final text):
            firstChunk ??= watch.elapsed;
            chunks++;
            buffer.write(text);
            if (!_disposed) streamingText.value = buffer.toString();
          case GenerationFinished(:final reason):
            stopReason = reason;
        }
      }
    } on AiProviderException catch (e) {
      _error = e.message;
      if (kDebugMode) debugPrint('Geração falhou: $e');
      stopReason = GenerationStopReason.cancelled;
    } catch (e) {
      _error = 'Erro inesperado durante a geração: $e';
      stopReason = GenerationStopReason.cancelled;
    }
    watch.stop();

    // 4. Persiste a resposta (completa ou parcial).
    final reply = buffer.toString().trim();
    if (reply.isNotEmpty) {
      final master = ChatMessage(
        id: newId(),
        sessionId: sessionId,
        role: MessageRole.master,
        content: reply,
        createdAt: DateTime.now(),
        status: stopReason == GenerationStopReason.cancelled
            ? MessageStatus.interrupted
            : MessageStatus.complete,
        modelId: model.id,
        metrics: GenerationMetrics(
          timeToFirstChunk: firstChunk,
          totalDuration: watch.elapsed,
          chunkCount: chunks,
          characterCount: reply.length,
          backend: _runtime.state.activeBackend,
        ),
      );
      await _repository.addMessage(master);
      _messages.add(master);
    } else if (_error == null && stopReason == GenerationStopReason.completed) {
      _error = 'O modelo terminou sem produzir texto. Tente reformular.';
    }

    if (!_disposed) streamingText.value = '';
    _phase = ChatPhase.idle;
    _runtime.touch();
    _notify();
    return true;
  }

  Future<void> stop() async {
    if (_phase != ChatPhase.generating) return;
    await _runtime.activeProvider?.cancelGeneration();
  }

  Future<void> rename(String title) async {
    final id = _sessionId;
    final t = title.trim();
    if (id == null || t.isEmpty) return;
    await _repository.renameSession(id, t);
    _session = await _repository.getSession(id);
    _notify();
  }

  Future<void> deleteSession() async {
    final id = _sessionId;
    if (id == null) return;
    await _runtime.activeProvider?.resetConversation();
    await _repository.deleteSession(id);
  }

  Future<PromptTemplate> _promptForSession() async {
    final s = _session;
    return PromptRegistry.find(s?.promptId, s?.promptVersion) ??
        PromptRegistry.current;
  }

  static String _titleFrom(String text) {
    final line = text.split('\n').first.trim();
    return line.length <= 48 ? line : '${line.substring(0, 47)}…';
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    // Sair da tela interrompe a resposta; o trecho já gerado é salvo.
    if (_phase == ChatPhase.generating) {
      unawaited(_runtime.activeProvider?.cancelGeneration());
    }
    streamingText.dispose();
    super.dispose();
  }
}
