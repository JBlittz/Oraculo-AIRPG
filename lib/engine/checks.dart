import 'dice.dart';

/// Teste de d20: d20 + modificador contra uma CD.
///
/// - 1 natural: falha automática.
/// - 20 natural: sucesso automático.
/// - Vantagem: dois d20, vale o maior.
class D20Test {
  const D20Test({
    required this.rolls,
    required this.natural,
    required this.modifier,
    required this.target,
    required this.advantage,
  });

  /// Todos os d20 rolados (dois se houve vantagem).
  final List<int> rolls;

  /// O d20 que vale.
  final int natural;
  final int modifier;

  /// CD (ou CA, em ataques).
  final int target;
  final bool advantage;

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
}) {
  final first = roller.rollDie(20);
  final second = advantage ? roller.rollDie(20) : null;
  final rolls = [first, ?second];
  final natural = second == null ? first : (first >= second ? first : second);
  return D20Test(
    rolls: rolls,
    natural: natural,
    modifier: modifier,
    target: target,
    advantage: advantage,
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
}) {
  final test = rollD20Test(
    roller,
    modifier: attackModifier,
    target: armorClass,
    advantage: advantage,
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
