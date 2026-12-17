import 'package:flutter/services.dart';

import '../../domain/entities/device_resources.dart';
import '../../domain/services/model_file_services.dart';

/// Consulta espaço livre e memória física pelo canal nativo `airpg/device`
/// (implementado em `MainActivity.kt` e `AppDelegate.swift`).
class PlatformDeviceResources implements DeviceResources {
  const PlatformDeviceResources();

  static const _channel = MethodChannel('airpg/device');

  @override
  Future<StorageInfo?> storageFor(String path) async {
    try {
      final r = await _channel.invokeMapMethod<String, Object?>('storageInfo', {
        'path': path,
      });
      if (r == null) return null;
      return StorageInfo(
        freeBytes: (r['freeBytes'] as num).toInt(),
        totalBytes: (r['totalBytes'] as num).toInt(),
      );
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<MemoryInfo?> memory() async {
    try {
      final r = await _channel.invokeMapMethod<String, Object?>('memoryInfo');
      if (r == null) return null;
      return MemoryInfo(
        totalPhysicalBytes: (r['totalBytes'] as num).toInt(),
        availableBytes: (r['availableBytes'] as num).toInt(),
        lowMemory: r['lowMemory'] as bool? ?? false,
      );
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// iOS: marca o caminho para não entrar no backup do iCloud.
  @override
  Future<void> excludeFromBackup(String path) async {
    try {
      await _channel.invokeMethod<void>('excludeFromBackup', {'path': path});
    } on MissingPluginException {
      // Android usa regras de backup no manifesto.
    } on PlatformException {
      // Não impede a instalação.
    }
  }
}
