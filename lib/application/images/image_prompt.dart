import '../../domain/entities/campaign_image.dart';

/// Monta o texto enviado ao gerador de imagens: regras do app + o que o
/// Mestre descreveu + o estilo da campanha.
abstract final class ImagePrompt {
  /// O codificador de texto do modelo enxerga cerca de 77 tokens; passar disso
  /// só corta o fim do texto.
  static const int maxChars = 300;

  /// Regras fixas do app, por tipo de imagem.
  static String _composition(ImageKind kind) => switch (kind) {
    ImageKind.figure => 'portrait, one character, centered, upper body',
    ImageKind.place => 'wide establishing shot, atmospheric landscape',
    ImageKind.object => 'single object, close-up, centered, plain background',
  };

  static const String _always = 'no text, no letters, no watermark';

  static String compose({
    required ImageKind kind,
    required String description,
    String? style,
  }) {
    final s = (style ?? '').trim();
    final parts = [
      if (s.isNotEmpty) s,
      description.trim(),
      _composition(kind),
      _always,
    ];
    final text = parts.join(', ');
    if (text.length <= maxChars) return text;
    // Corta a descrição, que é a parte mais longa, e mantém as regras.
    final fixed = [
      if (s.isNotEmpty) s,
      _composition(kind),
      _always,
    ].join(', ');
    final room = maxChars - fixed.length - 2;
    final d = description.trim();
    final cut = room > 20 ? d.substring(0, d.length.clamp(0, room)) : '';
    return [
      if (s.isNotEmpty) s,
      if (cut.isNotEmpty) cut.trim(),
      _composition(kind),
      _always,
    ].join(', ');
  }
}
