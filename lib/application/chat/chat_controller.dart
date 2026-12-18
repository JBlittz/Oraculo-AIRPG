import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/ids.dart';
import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/entities/memory_note.dart';
import '../../domain/repositories/chat_repository.dart';
import '../prompts/prompt_registry.dart';
import '../runtime/model_runtime_controller.dart';
import 'adventure_memory.dart';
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
  List<MemoryNote> _notes = [];

  /// Primeira mensagem ainda enviada ao modelo. Evita reavaliar (e recarregar
  /// o chat do runtime a cada mensagem) o que já saiu da janela de contexto.
  String? _windowStartId;

  /// Quantas mensagens recentes o planejador consulta no banco por envio.
  static const int planningFetchLimit = 600;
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

  /// Pontos importantes (memória fixa) desta aventura.
  List<MemoryNote> get notes => List.unmodifiable(_notes);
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
      _notes = await _repository.memoryNotes(id);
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
          'Nenhum modelo instalado. Baixe um modelo de texto para conversar '
          'com o Mestre.';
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
    var sessionId = _sessionId;
    // O histórico do planejamento vem do banco (não só do que está na tela):
    // com janelas grandes, cabem bem mais mensagens do que a página exibida.
    final previous = sessionId == null
        ? <ChatMessage>[]
        : await _repository.recentMessages(
            sessionId,
            limit: planningFetchLimit,
          );
    if (sessionId == null) _windowStartId = null;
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
    final systemPrompt = AdventureMemory.compose(
      base: prompt.text,
      notes: _notes,
      contextTokens: settings.contextTokens,
      planner: planner,
    );
    final startIdx = _windowStartId == null
        ? 0
        : previous.indexWhere((m) => m.id == _windowStartId).clamp(0, 1 << 30);
    final plan = planner.planWindow(
      systemPrompt: systemPrompt,
      previous: previous.sublist(startIdx),
      userMessage: text,
      settings: settings,
    );
    final firstSent = startIdx + plan.firstIndex;
    _windowStartId = firstSent < previous.length
        ? previous[firstSent].id
        : null;
    final history = plan.turns;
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
          systemPrompt: systemPrompt,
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
            if (!_disposed) {
              streamingText.value = AdventureMemory.visibleText(
                buffer.toString(),
                streaming: true,
              );
            }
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
    final raw = buffer.toString();
    final reply = AdventureMemory.visibleText(raw, streaming: true).trim();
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

    // 5. Memória fixa: pontos que o Mestre julgou importantes.
    final fresh = AdventureMemory.newOnly(AdventureMemory.extract(raw), _notes);
    for (final point in fresh) {
      final note = MemoryNote(
        id: newId(),
        sessionId: sessionId,
        text: point,
        createdAt: DateTime.now(),
      );
      await _repository.addMemoryNote(note);
      _notes = [..._notes, note];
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

  Future<void> addNote(String text) async {
    final id = _sessionId;
    final t = text.trim();
    if (id == null || t.isEmpty) return;
    final note = MemoryNote(
      id: newId(),
      sessionId: id,
      text: t.length <= AdventureMemory.maxNoteChars
          ? t
          : t.substring(0, AdventureMemory.maxNoteChars),
      createdAt: DateTime.now(),
      source: MemoryNoteSource.user,
    );
    await _repository.addMemoryNote(note);
    _notes = [..._notes, note];
    _notify();
  }

  Future<void> editNote(MemoryNote note, String text) async {
    final t = text.trim();
    if (t.isEmpty) return;
    await _repository.updateMemoryNote(note.id, t);
    _notes = [
      for (final n in _notes) n.id == note.id ? n.copyWith(text: t) : n,
    ];
    _notify();
  }

  Future<void> deleteNote(MemoryNote note) async {
    await _repository.deleteMemoryNote(note.id);
    _notes = [
      for (final n in _notes)
        if (n.id != note.id) n,
    ];
    _notify();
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
