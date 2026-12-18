import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/entities/inference_settings.dart';
import '../../domain/entities/model_installation.dart';
import '../../domain/repositories/model_repository.dart';
import '../database/app_database.dart';

class DriftModelRepository implements ModelRepository {
  DriftModelRepository(this._db);

  final AppDatabase _db;

  @override
  Future<ModelInstallation?> getInstallation(String modelId) async {
    final row = await (_db.select(
      _db.modelInstallations,
    )..where((m) => m.modelId.equals(modelId))).getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<List<ModelInstallation>> allInstallations() async =>
      (await _db.select(_db.modelInstallations).get()).map(_toEntity).toList();

  @override
  Future<void> saveInstallation(ModelInstallation i) => _db
      .into(_db.modelInstallations)
      .insertOnConflictUpdate(
        ModelInstallationsCompanion.insert(
          modelId: i.modelId,
          status: i.status.name,
          downloadedBytes: Value(i.downloadedBytes),
          totalBytes: Value(i.totalBytes),
          filePath: Value(i.filePath),
          verifiedSha256: Value(i.verifiedSha256),
          revision: Value(i.revision),
          errorMessage: Value(i.errorMessage),
          installedAt: Value(i.installedAt),
          updatedAt: i.updatedAt ?? DateTime.now(),
        ),
      );

  @override
  Future<void> deleteInstallation(String modelId) => (_db.delete(
    _db.modelInstallations,
  )..where((m) => m.modelId.equals(modelId))).go();

  ModelInstallation _toEntity(InstallationRow r) => ModelInstallation(
    modelId: r.modelId,
    status: InstallStatus.values.firstWhere(
      (s) => s.name == r.status,
      orElse: () => InstallStatus.notInstalled,
    ),
    downloadedBytes: r.downloadedBytes,
    totalBytes: r.totalBytes,
    filePath: r.filePath,
    verifiedSha256: r.verifiedSha256,
    revision: r.revision,
    errorMessage: r.errorMessage,
    installedAt: r.installedAt,
    updatedAt: r.updatedAt,
  );
}

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  static const _inferenceKey = 'inference_settings';
  static const _selectedModelKey = 'selected_model';
  static const _imageEnabledKey = 'image_generation_enabled';

  Future<String?> _get(String key) async => (await (_db.select(
    _db.appSettings,
  )..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Future<void> _set(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.appSettings)..where((s) => s.key.equals(key))).go();
    } else {
      await _db
          .into(_db.appSettings)
          .insertOnConflictUpdate(SettingRow(key: key, value: value));
    }
  }

  @override
  Future<InferenceSettings> loadInferenceSettings() async {
    final raw = await _get(_inferenceKey);
    if (raw == null) return const InferenceSettings();
    try {
      return InferenceSettings.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    } catch (_) {
      return const InferenceSettings();
    }
  }

  @override
  Future<void> saveInferenceSettings(InferenceSettings settings) =>
      _set(_inferenceKey, jsonEncode(settings.toJson()));

  @override
  Future<String?> selectedModelId() => _get(_selectedModelKey);

  @override
  Future<void> setSelectedModelId(String? modelId) =>
      _set(_selectedModelKey, modelId);

  @override
  Future<bool> imageGenerationEnabled() async =>
      (await _get(_imageEnabledKey)) != 'false';

  @override
  Future<void> setImageGenerationEnabled(bool enabled) =>
      _set(_imageEnabledKey, enabled ? 'true' : 'false');
}
