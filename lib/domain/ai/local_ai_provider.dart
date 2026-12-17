import '../entities/ai_model.dart';
import '../entities/inference_settings.dart';

/// Estado do runtime de IA local.
enum RuntimeStatus { unloaded, loading, ready, generating, unloading, error }

class RuntimeState {
  const RuntimeState({
    required this.status,
    this.modelId,
    this.activeBackend,
    this.loadDuration,
    this.errorMessage,
    this.settings,
  });

  const RuntimeState.unloaded() : this(status: RuntimeStatus.unloaded);

  final RuntimeStatus status;
  final String? modelId;

  /// Backend efetivamente carregado (pode diferir do solicitado).
  final String? activeBackend;
  final Duration? loadDuration;
  final String? errorMessage;

  /// Configurações com que o modelo foi carregado.
  final InferenceSettings? settings;

  bool get isReady =>
      status == RuntimeStatus.ready || status == RuntimeStatus.generating;
}

/// O que o runtime suporta. A interface só exibe o que estiver aqui.
class InferenceCapabilities {
  const InferenceCapabilities({
    required this.streaming,
    required this.cancellation,
    required this.temperature,
    required this.topK,
    required this.topP,
    required this.maxOutputTokens,
    required this.contextTokenOptions,
    required this.backends,
  });

  final bool streaming;
  final bool cancellation;
  final bool temperature;
  final bool topK;
  final bool topP;
  final bool maxOutputTokens;
  final List<int> contextTokenOptions;
  final List<BackendPreference> backends;
}

class ModelLoadRequest {
  const ModelLoadRequest({
    required this.model,
    required this.filePath,
    required this.settings,
  });

  final AIModel model;
  final String filePath;
  final InferenceSettings settings;
}

enum TurnRole { user, assistant }

class ConversationTurn {
  const ConversationTurn(this.role, this.text);

  final TurnRole role;
  final String text;
}

class GenerationRequest {
  const GenerationRequest({
    required this.conversationId,
    required this.systemPrompt,
    required this.history,
    required this.userMessage,
    required this.settings,
  });

  /// Identifica a conversa para reaproveitar o estado do runtime.
  final String conversationId;
  final String systemPrompt;

  /// Turnos anteriores (já recortados para caber na janela), sem a mensagem
  /// atual.
  final List<ConversationTurn> history;
  final String userMessage;
  final InferenceSettings settings;
}

enum GenerationStopReason { completed, cancelled }

sealed class GenerationEvent {
  const GenerationEvent();
}

class GenerationChunk extends GenerationEvent {
  const GenerationChunk(this.text);
  final String text;
}

class GenerationFinished extends GenerationEvent {
  const GenerationFinished(this.reason);
  final GenerationStopReason reason;
}

enum AiErrorKind {
  notInstalled,
  notLoaded,
  busy,
  loadFailed,
  outOfMemory,
  contextLimit,
  generationFailed,
}

class AiProviderException implements Exception {
  const AiProviderException(this.kind, this.message, [this.cause]);

  final AiErrorKind kind;

  /// Mensagem compreensível, em português, para exibir ao usuário.
  final String message;
  final Object? cause;

  @override
  String toString() =>
      'AiProviderException($kind): $message'
      '${cause != null ? ' — $cause' : ''}';
}

/// Abstração do runtime local. A interface e os casos de uso dependem apenas
/// deste contrato; nenhuma outra camada importa o pacote de inferência.
abstract interface class ModelFileRegistrar {
  /// Identificador do runtime (casa com `AIModel.runtimeId`).
  String get runtimeId;

  /// Prepara o runtime para usar o arquivo já baixado e verificado.
  /// Não carrega o modelo na memória.
  Future<void> registerModelFile(AIModel model, String filePath);

  /// Remove o registro do arquivo no runtime (o arquivo é apagado por quem
  /// chamou). Descarrega o modelo antes, se estiver carregado.
  Future<void> unregisterModelFile(AIModel model, String filePath);
}

abstract interface class LocalAIProvider implements ModelFileRegistrar {
  @override
  String get runtimeId;

  InferenceCapabilities get capabilities;

  RuntimeState get state;
  Stream<RuntimeState> get stateChanges;

  Future<void> load(ModelLoadRequest request);
  Future<void> unload();

  /// Gera uma resposta. Lança [AiProviderException] com
  /// [AiErrorKind.busy] se já houver uma geração em andamento.
  Stream<GenerationEvent> generate(GenerationRequest request);

  /// Interrompe a geração atual, se houver.
  Future<void> cancelGeneration();

  /// Esquece o estado de conversa mantido em memória.
  Future<void> resetConversation();

  Future<void> dispose();
}
