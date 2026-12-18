import '../../engine/character.dart';
import '../../engine/combat.dart';
import 'background_spec.dart';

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

  bool get isRpg => character != null;
}
