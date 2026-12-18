import '../entities/inference_settings.dart';
import '../entities/model_installation.dart';

abstract interface class ModelRepository {
  Future<ModelInstallation?> getInstallation(String modelId);
  Future<List<ModelInstallation>> allInstallations();
  Future<void> saveInstallation(ModelInstallation installation);
  Future<void> deleteInstallation(String modelId);
}

abstract interface class SettingsRepository {
  Future<InferenceSettings> loadInferenceSettings();
  Future<void> saveInferenceSettings(InferenceSettings settings);
  Future<String?> selectedModelId();
  Future<void> setSelectedModelId(String? modelId);

  /// Gerador de imagens ligado (padrão: sim). Independe de o modelo estar
  /// instalado: dá para desligar sem apagar.
  Future<bool> imageGenerationEnabled();
  Future<void> setImageGenerationEnabled(bool enabled);
}
