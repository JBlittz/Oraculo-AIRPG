import 'dart:math' as math;

import 'skills.dart';

/// Nível máximo.
const int maxLevel = 100;

/// Curva padrão de XP: `round(100 × (n−1)^1,6)` (mundos podem trocar).
const double defaultXpBase = 100;
const double defaultXpExponent = 1.6;

/// XP total acumulada necessária para chegar ao nível [level].
/// Nível 1 = 0; nível 100 = 155.961 na curva padrão.
int xpForLevel(
  int level, {
  double base = defaultXpBase,
  double exponent = defaultXpExponent,
}) {
  if (level <= 1) return 0;
  final n = math.min(level, maxLevel) - 1;
  return (base * math.pow(n, exponent)).round();
}

/// Nível correspondente a [xp] acumulada.
int levelForXp(
  int xp, {
  double base = defaultXpBase,
  double exponent = defaultXpExponent,
}) {
  var level = 1;
  while (level < maxLevel &&
      xp >= xpForLevel(level + 1, base: base, exponent: exponent)) {
    level++;
  }
  return level;
}

/// XP que falta do nível atual para o seguinte (0 no nível máximo).
int xpBetweenLevels(
  int level, {
  double base = defaultXpBase,
  double exponent = defaultXpExponent,
}) {
  if (level >= maxLevel) return 0;
  return xpForLevel(level + 1, base: base, exponent: exponent) -
      xpForLevel(level, base: base, exponent: exponent);
}

/// Máximo de XP por concessão: 50% do trecho entre o nível atual e o
/// seguinte, arredondado para baixo, com mínimo de 1. No nível máximo, 0.
int maxXpPerGrant(
  int level, {
  double base = defaultXpBase,
  double exponent = defaultXpExponent,
}) {
  if (level >= maxLevel) return 0;
  final half = xpBetweenLevels(level, base: base, exponent: exponent) ~/ 2;
  return half < 1 ? 1 : half;
}

/// Usos exigidos para a próxima melhora de [skillId], dado quantas vezes ela
/// já foi treinada: o total cresce 50% (arredondado para cima) a cada treino
/// (2 → 3 → 5 → 8 → 12 → 18…). `improve_skill` não conta como treino.
int usesForNextImprovement(String skillId, int timesTrained) {
  var uses = skillsById[skillId]?.baseUses ?? fallbackBaseUses;
  for (var i = 0; i < timesTrained; i++) {
    uses = (uses * 3 + 1) ~/ 2; // ceil(uses × 1,5) em inteiros
  }
  return uses;
}
