import 'dart:typed_data';

/// Falha ao gerar uma imagem, com mensagem pronta para o jogador.
class ImageGenerationFailure implements Exception {
  const ImageGenerationFailure(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() =>
      'ImageGenerationFailure: $message${cause != null ? ' — $cause' : ''}';
}

/// Gera imagens a partir de texto, no aparelho. Uma geração por vez.
abstract interface class ImageGenerator {
  /// Gera uma imagem (PNG) com o modelo guardado em [modelPath].
  /// [onProgress] recebe a fração de 0 a 1 (nulo se indeterminado).
  /// Lança [ImageGenerationFailure].
  Future<Uint8List> generate({
    required String modelPath,
    required String prompt,
    int? seed,
    void Function(double? fraction)? onProgress,
  });

  /// Interrompe a geração em andamento, se houver.
  Future<void> cancel();
}
