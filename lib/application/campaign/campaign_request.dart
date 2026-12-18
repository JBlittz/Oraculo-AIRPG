import 'dart:convert';

/// O que o jogador preencheu ao criar uma campanha.
class CampaignRequest {
  const CampaignRequest({
    required this.worldId,
    required this.name,
    this.classId,
    this.className = '',
    this.customWorld = '',
    this.appearance = '',
    this.background = '',
  });

  /// `cinzas_de_velmora`, `ecos_de_neon` ou `livre`.
  final String worldId;
  final String name;

  /// Classe pronta (só Velmora).
  final String? classId;

  /// Texto da classe (Neon e aventura livre).
  final String className;

  /// Texto do mundo (só aventura livre).
  final String customWorld;
  final String appearance;
  final String background;

  String toJsonString() => jsonEncode({
    'worldId': worldId,
    'name': name,
    'classId': classId,
    'className': className,
    'customWorld': customWorld,
    'appearance': appearance,
    'background': background,
  });

  static CampaignRequest? fromJsonString(String? raw) {
    if (raw == null) return null;
    try {
      final j = (jsonDecode(raw) as Map).cast<String, Object?>();
      return CampaignRequest(
        worldId: j['worldId'] as String,
        name: j['name'] as String,
        classId: j['classId'] as String?,
        className: (j['className'] as String?) ?? '',
        customWorld: (j['customWorld'] as String?) ?? '',
        appearance: (j['appearance'] as String?) ?? '',
        background: (j['background'] as String?) ?? '',
      );
    } catch (_) {
      return null;
    }
  }
}
