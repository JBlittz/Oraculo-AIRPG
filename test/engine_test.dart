import 'dart:math';

import 'package:airpg/engine/checks.dart';
import 'package:airpg/engine/damage.dart';
import 'package:airpg/engine/dice.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gerador que devolve valores de dado pré-definidos (1..lados).
class _Scripted implements Random {
  _Scripted(this.values);

  final List<int> values;
  int _i = 0;

  @override
  int nextInt(int max) => values[_i++] - 1;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}

DiceRoller _roller(List<int> values) => DiceRoller(_Scripted(values));

void main() {
  group('expressões de dados', () {
    test('interpreta contagem, lados e modificador', () {
      final e = DiceExpression.parse('2d6+3');
      expect((e.count, e.sides, e.modifier), (2, 6, 3));
      expect(DiceExpression.parse('d20').count, 1);
      expect(DiceExpression.parse('1D8 - 2').modifier, -2);
      expect(DiceExpression.parse('1d100').sides, 100);
    });

    test('rejeita dado inexistente, formato ruim e mais de 20 dados', () {
      expect(() => DiceExpression.parse('1d7'), throwsFormatException);
      expect(() => DiceExpression.parse('abc'), throwsFormatException);
      expect(() => DiceExpression.parse('0d6'), throwsFormatException);
      expect(() => DiceExpression.parse('21d6'), throwsFormatException);
      expect(DiceExpression.parse('20d6').count, 20);
    });

    test('registra cada dado e soma o modificador', () {
      final r = _roller([3, 5]).rollText('2d6+1');
      expect(r.dice, [3, 5]);
      expect(r.total, 9);
    });

    test('rolagens reais ficam dentro do intervalo', () {
      final roller = DiceRoller(Random(7));
      for (var i = 0; i < 500; i++) {
        final v = roller.rollDie(20);
        expect(v, inInclusiveRange(1, 20));
      }
    });
  });

  group('teste de d20', () {
    test('soma modificador e compara com a CD', () {
      final t = rollD20Test(_roller([10]), modifier: 3, target: 13);
      expect(t.total, 13);
      expect(t.success, isTrue);
      expect(
        rollD20Test(_roller([9]), modifier: 3, target: 13).success,
        isFalse,
      );
    });

    test('1 natural falha sempre; 20 natural acerta sempre', () {
      expect(
        rollD20Test(_roller([1]), modifier: 50, target: 5).success,
        isFalse,
      );
      expect(
        rollD20Test(_roller([20]), modifier: -50, target: 30).success,
        isTrue,
      );
    });

    test('vantagem usa o maior de dois d20', () {
      final t = rollD20Test(
        _roller([4, 17]),
        modifier: 0,
        target: 15,
        advantage: true,
      );
      expect(t.rolls, [4, 17]);
      expect(t.natural, 17);
      expect(t.success, isTrue);
    });
  });

  group('ataque', () {
    final dmg = DiceExpression.parse('1d8+2');

    test('errar não rola dano', () {
      final a = rollAttack(
        _roller([5]),
        attackModifier: 2,
        armorClass: 15,
        damage: dmg,
      );
      expect(a.hit, isFalse);
      expect(a.damage, isNull);
    });

    test('acerto normal rola o dano uma vez', () {
      final a = rollAttack(
        _roller([15, 6]),
        attackModifier: 2,
        armorClass: 15,
        damage: dmg,
      );
      expect(a.hit, isTrue);
      expect(a.critical, isFalse);
      expect(a.damage!.dice, [6]);
      expect(a.damage!.total, 8);
    });

    test('crítico dobra os dados, não o modificador', () {
      final a = rollAttack(
        _roller([20, 4, 5]),
        attackModifier: 0,
        armorClass: 30,
        damage: dmg,
      );
      expect(a.critical, isTrue);
      expect(a.damage!.dice, [4, 5]);
      expect(a.damage!.total, 4 + 5 + 2);
    });
  });

  group('dano', () {
    test('RD reduz, mas o mínimo é 1', () {
      expect(damageAfterReduction(10, damageReduction: 3), 7);
      expect(damageAfterReduction(2, damageReduction: 5), 1);
    });

    test('imunidade zera o dano', () {
      expect(damageAfterReduction(10, immune: true), 0);
    });
  });
}
