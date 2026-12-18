import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/ids.dart';
import '../../domain/ai/image_generator.dart';
import '../../domain/entities/ai_model.dart';
import '../../domain/entities/campaign_image.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/repositories/model_repository.dart';
import '../../domain/services/image_storage.dart';
import '../models/model_installation_controller.dart';

/// Geração e guarda das imagens das campanhas. O modelo de imagem é
/// opcional: pode estar instalado e desligado.
class ImageService extends ChangeNotifier {
  ImageService({
    required this.model,
    required this._installations,
    required this._settings,
    required this._generator,
    required this._storage,
    required this._chats,
  }) {
    _installations.addListener(notifyListeners);
  }

  final AIModel model;
  final ModelInstallationController _installations;
  final SettingsRepository _settings;
  final ImageGenerator _generator;
  final ImageStorage _storage;
  final ChatRepository _chats;

  bool _enabled = true;
  bool _generating = false;

  /// Progresso da imagem em geração (nulo = indeterminado).
  final ValueNotifier<double?> progress = ValueNotifier(null);

  bool get installed => _installations.installationOf(model).isInstalled;

  /// Ligado pelo usuário (vale mesmo com o modelo apagado).
  bool get enabled => _enabled;

  /// Pronto para gerar: instalado e ligado.
  bool get available => installed && _enabled;
  bool get generating => _generating;

  Future<void> initialize() async {
    _enabled = await _settings.imageGenerationEnabled();
    notifyListeners();
  }

  Future<void> setEnabled(bool value) async {
    if (_enabled == value) return;
    _enabled = value;
    notifyListeners();
    await _settings.setImageGenerationEnabled(value);
    if (!value) await cancel();
  }

  String pathOf(CampaignImage image) => _storage.pathOf(image.fileName);

  /// Gera, salva no disco e registra na campanha. Lança
  /// [ImageGenerationFailure].
  Future<CampaignImage> generate({
    required String sessionId,
    required ImageKind kind,
    required String prompt,
  }) async {
    final path = _installations.installedPathOf(model);
    if (!_enabled || path == null) {
      throw const ImageGenerationFailure(
        'O gerador de imagens está desligado ou não está instalado.',
      );
    }
    if (_generating) {
      throw const ImageGenerationFailure('Já há uma imagem sendo gerada.');
    }
    _generating = true;
    progress.value = null;
    notifyListeners();
    try {
      final bytes = await _generator.generate(
        modelPath: path,
        prompt: prompt,
        onProgress: (f) => progress.value = f,
      );
      final id = newId();
      final fileName = await _storage.save(sessionId, id, bytes);
      final image = CampaignImage(
        id: id,
        sessionId: sessionId,
        fileName: fileName,
        kind: kind,
        prompt: prompt,
        createdAt: DateTime.now(),
      );
      await _chats.addImage(image);
      return image;
    } finally {
      _generating = false;
      progress.value = null;
      notifyListeners();
    }
  }

  Future<void> cancel() => _generator.cancel();

  /// Apaga a imagem do disco, da galeria e do chat.
  Future<void> remove(CampaignImage image) async {
    await _storage.delete(image.fileName);
    await _chats.deleteImage(image.id);
  }

  /// Apaga os arquivos de uma campanha (o banco é limpo pelo repositório).
  Future<void> deleteCampaignFiles(String sessionId) =>
      _storage.deleteSession(sessionId);

  @override
  void dispose() {
    _installations.removeListener(notifyListeners);
    progress.dispose();
    super.dispose();
  }
}
