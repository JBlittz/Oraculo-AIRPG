import '../../engine/character.dart';
import '../../engine/combat.dart';
import 'background_spec.dart';

/// Estado da criação da campanha (mundo, classe e ajustes ao jogador).
enum SetupStatus {
  ready,
  creating,
  failed;

  static SetupStatus fromStorage(String? v) => SetupStatus.values.firstWhere(
    (s) => s.name == v,
    orElse: () => SetupStatus.ready,
  );
}

/// Uma campanha: conversa com o Mestre, com personagem opcional.
class ChatSession {
  const ChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.modelId,
    this.promptId,
    this.promptVersion,
    this.lastMessagePreview,
    this.background,
    this.backgroundLocked = false,
    this.imageStyle,
    this.worldId,
    this.character,
    this.combat,
    this.worldDoc,
    this.storyPlan,
    this.setupStatus = SetupStatus.ready,
    this.setupStep = 0,
    this.setupError,
    this.setupInput,
    this.directMode = false,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Modelo usado na conversa (o último que respondeu).
  final String? modelId;

  /// Prompt de sistema usado na criação (id + versão), para rastreabilidade.
  final String? promptId;
  final int? promptVersion;

  /// Trecho da última mensagem, preenchido em listagens.
  final String? lastMessagePreview;

  /// Fundo do chat e se o Mestre está impedido de mudá-lo sozinho.
  final BackgroundSpec? background;
  final bool backgroundLocked;

  /// Estilo visual das imagens desta campanha (mantido entre imagens).
  final String? imageStyle;

  /// Campanha com regras: mundo, personagem e combate em andamento.
  final String? worldId;
  final Character? character;
  final Combat? combat;

  /// Documento do mundo (lista de consulta) feito para esta campanha; nulo
  /// nos mundos prontos, que vêm dos dados do app.
  final String? worldDoc;

  /// Planejamento secreto da história (marcos e ajustes ao jogador). Nunca
  /// aparece na interface.
  final String? storyPlan;

  final SetupStatus setupStatus;

  /// Etapa em andamento: 0 mundo, 1 classe, 2 jogador, 3 pronto.
  final int setupStep;
  final String? setupError;

  /// Pedido de criação (JSON), guardado para tentar de novo.
  final String? setupInput;

  /// Modo direto: respostas curtas, devolvendo a vez ao jogador com frequência.
  final bool directMode;

  bool get isRpg => character != null;
  bool get isReady => setupStatus == SetupStatus.ready;
}
