import 'dart:typed_data';

/// Guarda os arquivos de imagem das campanhas no disco do aparelho.
abstract interface class ImageStorage {
  /// Salva [bytes] e devolve o nome do arquivo (relativo à pasta do app).
  Future<String> save(String sessionId, String imageId, Uint8List bytes);

  /// Caminho absoluto de um arquivo salvo.
  String pathOf(String fileName);

  Future<void> delete(String fileName);

  /// Apaga todas as imagens de uma campanha.
  Future<void> deleteSession(String sessionId);
}
