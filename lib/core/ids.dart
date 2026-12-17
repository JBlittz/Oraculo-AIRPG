import 'dart:math';

final Random _random = Random.secure();

/// Identificador aleatório de 128 bits em hexadecimal.
String newId() {
  final b = List<int>.generate(16, (_) => _random.nextInt(256));
  return b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
}
