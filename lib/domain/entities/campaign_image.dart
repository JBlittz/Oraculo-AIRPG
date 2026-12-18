/// O que a imagem mostra. O Mestre só informa isto ao pedir permissão.
enum ImageKind {
  figure('Figura importante'),
  place('Lugar'),
  object('Objeto');

  const ImageKind(this.label);
  final String label;

  static ImageKind? fromText(String text) {
    final t = text.trim().toLowerCase();
    if (t.startsWith('fig') || t.startsWith('pers') || t.startsWith('pess')) {
      return ImageKind.figure;
    }
    if (t.startsWith('lug') || t.startsWith('loc') || t.startsWith('cen')) {
      return ImageKind.place;
    }
    if (t.startsWith('obj') || t.startsWith('ite')) return ImageKind.object;
    return null;
  }
}

/// Imagem gerada numa campanha. O arquivo fica no disco; a imagem nunca
/// entra no contexto do Mestre.
class CampaignImage {
  const CampaignImage({
    required this.id,
    required this.sessionId,
    required this.fileName,
    required this.kind,
    required this.prompt,
    required this.createdAt,
  });

  final String id;
  final String sessionId;

  /// Caminho relativo à pasta de imagens do app.
  final String fileName;
  final ImageKind kind;
  final String prompt;
  final DateTime createdAt;
}
