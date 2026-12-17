import 'dart:async';
import 'dart:io';

import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';

import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/ai_model.dart';
import '../../domain/entities/inference_settings.dart';

/// Implementação de [LocalAIProvider] sobre LiteRT-LM, via `flutter_edge_ai`
/// + `flutter_edge_ai_litertlm`. É o único arquivo do app que importa esses
/// pacotes.
///
/// O download é feito pelo próprio app; aqui o arquivo já verificado é apenas
/// registrado no runtime com `installModel(...).fromFile(path)`.
class GemmaLiteRtProvider implements LocalAIProvider {
  GemmaLiteRtProvider();

  static const String id = 'litert-lm';

  bool _initialized = false;
  InferenceModel? _model;
  AIModel? _loadedModel;
  InferenceChat? _chat;
  _ChatKey? _chatKey;

  /// Quantos turnos (usuário + Mestre) o `_chat` contém, segundo o app.
  int _chatTurns = 0;
  bool _generating = false;
  bool _cancelRequested = false;

  final _states = StreamController<RuntimeState>.broadcast();
  RuntimeState _state = const RuntimeState.unloaded();

  @override
  String get runtimeId => id;

  @override
  InferenceCapabilities get capabilities => const InferenceCapabilities(
    streaming: true,
    cancellation: true,
    temperature: true,
    topK: true,
    topP: true,
    maxOutputTokens: true,
    // O mínimo efetivo em CPU/GPU é 1024 (o runtime eleva valores menores).
    contextTokenOptions: [2048, 4096, 8192],
    backends: [BackendPreference.auto, BackendPreference.cpu],
  );

  @override
  RuntimeState get state => _state;

  @override
  Stream<RuntimeState> get stateChanges => _states.stream;

  void _emit(RuntimeState s) {
    _state = s;
    if (!_states.isClosed) _states.add(s);
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await FlutterEdgeAi.initialize(inferenceEngines: [const LiteRtLmEngine()]);
    _initialized = true;
  }

  @override
  Future<void> registerModelFile(AIModel model, String filePath) async {
    await _ensureInitialized();
    await FlutterEdgeAi.installModel(
      modelType: _modelType(model),
      fileType: ModelFileType.litertlm,
    ).fromFile(filePath).install();
  }

  @override
  Future<void> unregisterModelFile(AIModel model, String filePath) async {
    await unload();
    await _ensureInitialized();
    try {
      await FlutterEdgeAi.uninstallModel(filePath);
    } catch (_) {
      // Registro ausente ou já removido: o arquivo é apagado pelo chamador.
    }
  }

  @override
  Future<void> load(ModelLoadRequest request) async {
    if (_generating) {
      throw const AiProviderException(
        AiErrorKind.busy,
        'Aguarde o fim da resposta atual antes de recarregar o modelo.',
      );
    }
    if (!await File(request.filePath).exists()) {
      throw const AiProviderException(
        AiErrorKind.notInstalled,
        'O arquivo do modelo não foi encontrado. Instale-o novamente.',
      );
    }
    final current = _state;
    if (current.isReady &&
        current.modelId == request.model.id &&
        current.settings != null &&
        !current.settings!.requiresReloadComparedTo(request.settings)) {
      return;
    }

    await _closeChat();
    _emit(
      RuntimeState(status: RuntimeStatus.loading, modelId: request.model.id),
    );
    final watch = Stopwatch()..start();
    try {
      await _ensureInitialized();
      // Garante que o arquivo pedido é o modelo ativo do runtime.
      await registerModelFile(request.model, request.filePath);
      final model = await FlutterEdgeAi.getActiveModel(
        maxTokens: request.settings.contextTokens,
        preferredBackend: switch (request.settings.backend) {
          BackendPreference.auto => PreferredBackend.gpu,
          BackendPreference.cpu => PreferredBackend.cpu,
        },
        supportImage: false,
        supportAudio: false,
        maxConcurrentSessions: 1,
      );
      _model = model;
      _loadedModel = request.model;
      watch.stop();
      _emit(
        RuntimeState(
          status: RuntimeStatus.ready,
          modelId: request.model.id,
          activeBackend: model.activeBackend?.name,
          loadDuration: watch.elapsed,
          settings: request.settings,
        ),
      );
    } catch (e) {
      _model = null;
      _loadedModel = null;
      final err = _mapLoadError(e);
      _emit(
        RuntimeState(
          status: RuntimeStatus.error,
          modelId: request.model.id,
          errorMessage: err.message,
        ),
      );
      throw err;
    }
  }

  @override
  Future<void> unload() async {
    if (_generating) await cancelGeneration();
    final model = _model;
    if (model == null && _state.status == RuntimeStatus.unloaded) return;
    _emit(
      RuntimeState(status: RuntimeStatus.unloading, modelId: _state.modelId),
    );
    await _closeChat();
    _model = null;
    _loadedModel = null;
    try {
      await model?.close();
    } catch (_) {}
    _emit(const RuntimeState.unloaded());
  }

  @override
  Stream<GenerationEvent> generate(GenerationRequest request) async* {
    if (_generating) {
      throw const AiProviderException(
        AiErrorKind.busy,
        'O Mestre ainda está respondendo. Aguarde ou interrompa a resposta.',
      );
    }
    final model = _model;
    if (model == null || !_state.isReady) {
      throw const AiProviderException(
        AiErrorKind.notLoaded,
        'O modelo não está carregado.',
      );
    }

    _generating = true;
    _cancelRequested = false;
    final ready = _state;
    _emit(
      RuntimeState(
        status: RuntimeStatus.generating,
        modelId: ready.modelId,
        activeBackend: ready.activeBackend,
        loadDuration: ready.loadDuration,
        settings: ready.settings,
      ),
    );
    try {
      var history = request.history;
      for (var attempt = 0; ; attempt++) {
        final chat = await _chatFor(model, request, history);
        var produced = false;
        try {
          await chat.addQueryChunk(
            Message(text: request.userMessage, isUser: true),
          );
          await for (final response in chat.generateChatResponseAsync()) {
            if (response is TextResponse && response.token.isNotEmpty) {
              produced = true;
              yield GenerationChunk(response.token);
            }
          }
          // O runtime mantém no chat a troca interrompida que gerou texto e
          // descarta a que não gerou nada.
          _chatTurns += produced ? 2 : 0;
          if (!produced && !_cancelRequested) {
            // Força reconstrução na próxima vez: estado incerto.
            await _closeChat();
          }
          yield GenerationFinished(
            _cancelRequested
                ? GenerationStopReason.cancelled
                : GenerationStopReason.completed,
          );
          return;
        } on ContextLimitException catch (e) {
          await _closeChat();
          if (attempt >= 2 || history.isEmpty || _cancelRequested) {
            throw AiProviderException(
              AiErrorKind.contextLimit,
              'A mensagem não coube na janela de contexto do modelo. Tente '
              'uma mensagem menor ou aumente o contexto nas configurações.',
              e,
            );
          }
          // Descarta a metade mais antiga do histórico e tenta de novo.
          history = history.sublist(history.length ~/ 2);
          if (history.isNotEmpty && history.first.role == TurnRole.assistant) {
            history = history.sublist(1);
          }
        }
      }
    } on AiProviderException {
      rethrow;
    } catch (e) {
      await _closeChat();
      throw AiProviderException(
        _looksLikeMemory(e)
            ? AiErrorKind.outOfMemory
            : AiErrorKind.generationFailed,
        _looksLikeMemory(e)
            ? 'O aparelho ficou sem memória durante a geração. Feche outros '
                  'apps ou reduza a janela de contexto.'
            : 'O modelo falhou ao gerar a resposta.',
        e,
      );
    } finally {
      _generating = false;
      _cancelRequested = false;
      if (_model != null && _state.status == RuntimeStatus.generating) {
        _emit(ready);
      }
    }
  }

  @override
  Future<void> cancelGeneration() async {
    if (!_generating) return;
    _cancelRequested = true;
    try {
      await _chat?.stopGeneration();
    } catch (_) {}
  }

  @override
  Future<void> resetConversation() => _closeChat();

  @override
  Future<void> dispose() async {
    await unload();
    await _states.close();
  }

  Future<InferenceChat> _chatFor(
    InferenceModel model,
    GenerationRequest request,
    List<ConversationTurn> history,
  ) async {
    final key = _ChatKey(
      request.conversationId,
      request.systemPrompt,
      request.settings,
    );
    final existing = _chat;
    if (existing != null && _chatKey == key && _chatTurns == history.length) {
      return existing;
    }
    await _closeChat();
    final s = request.settings;
    final chat = await model.openChat(
      systemInstruction: request.systemPrompt,
      maxOutputTokens: s.maxOutputTokens,
      temperature: s.temperature,
      topK: s.topK,
      topP: s.topP,
      // Semente variável: sem ela o runtime repete a primeira amostragem.
      randomSeed: DateTime.now().microsecondsSinceEpoch & 0x7fffffff,
      modelType: _loadedModel == null
          ? ModelType.gemma4
          : _modelType(_loadedModel!),
      enableThinking: false,
    );
    if (history.isNotEmpty) {
      await chat.clearHistory(
        replayHistory: [
          for (final t in history)
            Message(text: t.text, isUser: t.role == TurnRole.user),
        ],
      );
    }
    _chat = chat;
    _chatKey = key;
    _chatTurns = history.length;
    return chat;
  }

  Future<void> _closeChat() async {
    final chat = _chat;
    _chat = null;
    _chatKey = null;
    _chatTurns = 0;
    if (chat != null) {
      try {
        await chat.close();
      } catch (_) {}
    }
  }

  static ModelType _modelType(AIModel model) =>
      switch (model.runtimeModelType) {
        'gemma4' => ModelType.gemma4,
        'gemmaIt' => ModelType.gemmaIt,
        'qwen3' => ModelType.qwen3,
        _ => ModelType.general,
      };

  static bool _looksLikeMemory(Object e) {
    final s = e.toString().toLowerCase();
    return s.contains('out of memory') ||
        s.contains('oom') ||
        s.contains('bad_alloc') ||
        s.contains('failed to allocate');
  }

  static AiProviderException _mapLoadError(Object e) {
    if (e is AiProviderException) return e;
    if (e is NoActiveModelError) {
      return AiProviderException(
        AiErrorKind.notInstalled,
        'Nenhum modelo instalado no runtime. Instale o modelo novamente.',
        e,
      );
    }
    if (_looksLikeMemory(e)) {
      return AiProviderException(
        AiErrorKind.outOfMemory,
        'Memória insuficiente para carregar o modelo. Feche outros apps ou '
        'reduza a janela de contexto.',
        e,
      );
    }
    return AiProviderException(
      AiErrorKind.loadFailed,
      'Não foi possível carregar o modelo.',
      e,
    );
  }
}

class _ChatKey {
  const _ChatKey(this.conversationId, this.systemPrompt, this.settings);

  final String conversationId;
  final String systemPrompt;
  final InferenceSettings settings;

  @override
  bool operator ==(Object other) =>
      other is _ChatKey &&
      other.conversationId == conversationId &&
      other.systemPrompt == systemPrompt &&
      other.settings == settings;

  @override
  int get hashCode => Object.hash(conversationId, systemPrompt, settings);
}
