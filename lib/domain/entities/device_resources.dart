/// Recursos do dispositivo informados pela plataforma.
class StorageInfo {
  const StorageInfo({required this.freeBytes, required this.totalBytes});

  final int freeBytes;
  final int totalBytes;
}

/// Memória física. No Android vem de `ActivityManager.MemoryInfo`
/// (`totalMem`/`availMem`), que não inclui swap/zram ("RAM virtual").
class MemoryInfo {
  const MemoryInfo({
    required this.totalPhysicalBytes,
    required this.availableBytes,
    required this.lowMemory,
  });

  final int totalPhysicalBytes;
  final int availableBytes;
  final bool lowMemory;
}
