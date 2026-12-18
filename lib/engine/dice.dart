import 'dart:math';

/// Dados aceitos pelo motor: d4, d6, d8, d10, d12, d20 e d100 (exceção).
const List<int> supportedDiceSides = [4, 6, 8, 10, 12, 20, 100];

/// Máximo de dados em uma expressão.
const int maxDiceInExpression = 20;

/// Expressão de dados como `2d6+3`, `d20-1` ou `1d100`.
class DiceExpression {
  const DiceExpression({
    required this.count,
    required this.sides,
    this.modifier = 0,
  });

  final int count;
  final int sides;
  final int modifier;

  static final RegExp _pattern = RegExp(
    r'^\s*(\d*)\s*[dD]\s*(\d+)\s*(?:([+-])\s*(\d+))?\s*$',
  );

  /// Lança [FormatException] se a expressão for inválida (formato, tipo de
  /// dado ou quantidade acima do limite).
  factory DiceExpression.parse(String text) {
    final m = _pattern.firstMatch(text);
    if (m == null) {
      throw FormatException('Expressão de dados inválida: "$text".');
    }
    final count = m.group(1)!.isEmpty ? 1 : int.parse(m.group(1)!);
    final sides = int.parse(m.group(2)!);
    final modifier = m.group(3) == null
        ? 0
        : (m.group(3) == '-' ? -1 : 1) * int.parse(m.group(4)!);
    if (!supportedDiceSides.contains(sides)) {
      throw FormatException('Dado não suportado: d$sides.');
    }
    if (count < 1 || count > maxDiceInExpression) {
      throw FormatException(
        'A expressão deve ter de 1 a $maxDiceInExpression dados.',
      );
    }
    return DiceExpression(count: count, sides: sides, modifier: modifier);
  }

  /// Mesma expressão com [count] dados (usada para dobrar o dano num crítico;
  /// o modificador não é alterado).
  DiceExpression withCount(int count) =>
      DiceExpression(count: count, sides: sides, modifier: modifier);

  @override
  String toString() {
    final mod = modifier == 0
        ? ''
        : (modifier > 0 ? '+$modifier' : '$modifier');
    return '${count}d$sides$mod';
  }
}

/// Resultado de uma rolagem, com cada dado registrado individualmente.
class DiceRoll {
  const DiceRoll({
    required this.expression,
    required this.dice,
    required this.modifier,
  });

  final DiceExpression expression;
  final List<int> dice;
  final int modifier;

  int get total => dice.fold<int>(0, (a, b) => a + b) + modifier;

  @override
  String toString() =>
      '$expression → $dice ${modifier == 0 ? '' : '(mod $modifier) '}= $total';
}

/// Rola dados. Todo número do jogo sai daqui (nunca do modelo de IA).
class DiceRoller {
  DiceRoller([Random? random]) : _random = random ?? Random.secure();

  final Random _random;

  int rollDie(int sides) => _random.nextInt(sides) + 1;

  DiceRoll roll(DiceExpression expression) {
    // Crítico pode dobrar além do limite de uma expressão digitada; só a
    // validação de [DiceExpression.parse] impõe o máximo.
    return DiceRoll(
      expression: expression,
      dice: [
        for (var i = 0; i < expression.count; i++) rollDie(expression.sides),
      ],
      modifier: expression.modifier,
    );
  }

  DiceRoll rollText(String text) => roll(DiceExpression.parse(text));
}
