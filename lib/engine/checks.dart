import 'dice.dart';

/// Como o d20 é rolado.
enum RollMode {
  normal,

  /// Dois d20, vale o maior.
  advantage,

  /// Dois d20, vale o menor.
  disadvantage,
}

/// Faixa aceita de CD (dificuldade) e do bônus circunstancial.
const int minTarget = 5;
const int maxTarget = 30;
const int maxCircumstantial = 5;

/// Teste de d20: d20 + modificador contra uma CD.
///
/// - 1 natural: falha automática.
/// - 20 natural: sucesso automático.
/// - Vantagem: dois d20, vale o maior. Desvantagem: vale o menor.
class D20Test {
  const D20Test({
    required this.rolls,
    required this.natural,
    required this.modifier,
    required this.target,
    this.mode = RollMode.normal,
  });

  /// Todos os d20 rolados (dois se houve vantagem).
  final List<int> rolls;

  /// O d20 que vale.
  final int natural;
  final int modifier;

  /// CD (ou CA, em ataques).
  final int target;
  final RollMode mode;

  bool get advantage => mode == RollMode.advantage;

  /// O d20 que sobrou (descartado) quando houve dois, senão nulo.
  int? get discarded {
    if (rolls.length < 2) return null;
    final other = List<int>.of(rolls)..remove(natural);
    return other.isEmpty ? natural : other.first;
  }

  int get total => natural + modifier;
  bool get naturalOne => natural == 1;
  bool get naturalTwenty => natural == 20;

  bool get success {
    if (naturalOne) return false;
    if (naturalTwenty) return true;
    return total >= target;
  }
}

D20Test rollD20Test(
  DiceRoller roller, {
  required int modifier,
  required int target,
  bool advantage = false,
  RollMode? mode,
}) {
  final effective =
      mode ?? (advantage ? RollMode.advantage : RollMode.normal);
  final first = roller.rollDie(20);
  final second = effective == RollMode.normal ? null : roller.rollDie(20);
  final rolls = [first, ?second];
  final int natural;
  if (second == null) {
    natural = first;
  } else if (effective == RollMode.advantage) {
    natural = first >= second ? first : second;
  } else {
    natural = first <= second ? first : second;
  }
  return D20Test(
    rolls: rolls,
    natural: natural,
    modifier: modifier,
    target: target,
    mode: effective,
  );
}

/// Ataque: teste de d20 contra a CA e, se acertar, rolagem de dano.
class AttackResult {
  const AttackResult({required this.test, required this.critical, this.damage});

  final D20Test test;

  /// Crítico (20 natural): dobra a quantidade de dados de dano.
  final bool critical;

  /// Nulo quando errou.
  final DiceRoll? damage;

  bool get hit => test.success;
}

AttackResult rollAttack(
  DiceRoller roller, {
  required int attackModifier,
  required int armorClass,
  required DiceExpression damage,
  bool advantage = false,
  RollMode? mode,
}) {
  final test = rollD20Test(
    roller,
    modifier: attackModifier,
    target: armorClass,
    advantage: advantage,
    mode: mode,
  );
  if (!test.success) {
    return AttackResult(test: test, critical: false);
  }
  final critical = test.naturalTwenty;
  // Crítico dobra a quantidade de dados, não o modificador.
  final expression = critical ? damage.withCount(damage.count * 2) : damage;
  return AttackResult(
    test: test,
    critical: critical,
    damage: roller.roll(expression),
  );
}
