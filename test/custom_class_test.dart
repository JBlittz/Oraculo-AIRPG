import 'package:airpg/engine/character.dart';
import 'package:airpg/engine/custom_class.dart';
import 'package:airpg/engine/world.dart';
import 'package:flutter_test/flutter_test.dart';

const _types = ['fisico', 'eletrico'];

void main() {
  test('a base de perícias passa na regra do sistema', () {
    final r = fallbackClass('X');
    expect(validateStartingSkills(r.cls.startingSkills), isEmpty);
  });

  test('ficha bem formada é lida e aplicada', () {
    final r = parseCustomClass(
      className: 'Netrunner',
      raw: '''
PV: 10 | 2
PM: 8 | 2
PERICIAS: Investigação +3, Conhecimento +2, Furtividade +1, Luta -1, Vigor -1, Atletismo -2
HABILIDADE: Invasão Rápida | Abre sistemas com rapidez.
ARMA: Pistola de pulso | 1d6 | Mira | eletrico
ARMADURA: Jaqueta reforçada | 1
ITEM: Deck portátil''',
      damageTypes: _types,
    );
    expect(r.cls.hpStart, 10);
    expect(r.cls.mpStart, 8);
    expect(validateStartingSkills(r.cls.startingSkills), isEmpty);
    final c = ecosDeNeon.createCharacter(cls: r.cls, name: 'Kai');
    expect(c.skillValue('investigacao'), 3);
    expect(c.mainWeapon!.name, 'Pistola de pulso');
    expect(c.mainWeapon!.damageType, 'eletrico');
    expect(c.armorClass, 11);
    expect(c.inventory.any((i) => i.name == 'Deck portátil'), isTrue);
    expect(c.abilities.single.name, 'Invasão Rápida');
    expect(c.className, 'Netrunner');
  });

  test('valores fora da faixa são ajustados', () {
    final r = parseCustomClass(
      className: 'Brutamontes',
      raw: 'PV: 99 | 9\nPM: -4 | 7\nARMA: Marreta | 10d12 | Luta | fogo\nARMADURA: Placa | 9',
      damageTypes: _types,
    );
    expect(r.cls.hpStart, maxClassHp);
    expect(r.cls.hpPerLevel, maxHpPerLevel);
    expect(r.cls.mpStart, minClassMp);
    expect(r.cls.mpPerLevel, maxMpPerLevel);
    final c = ecosDeNeon.createCharacter(cls: r.cls, name: 'B');
    expect(c.mainWeapon!.damageDice, '1d6'); // acima do limite do nível 1
    expect(c.mainWeapon!.damageType, 'fisico'); // tipo que o mundo não tem
    expect(c.armorClass, 12); // armadura limitada a +2
  });

  test('perícias absurdas viram valores válidos', () {
    final r = parseCustomClass(
      className: 'Exagerado',
      raw: 'PERICIAS: Luta +9, Mira +9, Fé +9, Voar +3',
      damageTypes: _types,
    );
    expect(validateStartingSkills(r.cls.startingSkills), isEmpty);
    expect(r.problems, isNotEmpty);
  });

  test('texto sem formato nenhum usa a classe segura', () {
    final r = parseCustomClass(
      className: 'Qualquer',
      raw: 'Claro! Aqui está a ficha que você pediu, com muito carinho.',
      damageTypes: _types,
    );
    expect(r.cls.hpStart, 12);
    final c = ecosDeNeon.createCharacter(cls: r.cls, name: 'Q');
    expect(c.mainWeapon, isNotNull);
    expect(c.maxHp, greaterThan(0));
  });

  test('desbloqueios genéricos: perícia, habilidade, RD e CA', () {
    final r = fallbackClass('Livre');
    final c = mundoLivre.createCharacter(cls: r.cls, name: 'L');
    final skillBefore = c.skills.values
        .map((s) => s.value)
        .reduce((a, b) => a > b ? a : b);
    expect(mundoLivre.applyUnlocks(c, 2), isNotEmpty);
    expect(
      c.skills.values.map((s) => s.value).reduce((a, b) => a > b ? a : b),
      skillBefore + 1,
    );
    expect(mundoLivre.applyUnlocks(c, 3).single, startsWith('Nova habilidade'));
    expect(c.abilities.length, 2);
    mundoLivre.applyUnlocks(c, 6);
    expect(c.damageReductionFor('fisico'), 1);
    mundoLivre.applyUnlocks(c, 10);
    expect(c.levelAcBonus, 1);
    expect(mundoLivre.applyUnlocks(c, 4), isEmpty);
  });

  test('Velmora tem marcos por classe e Neon exige classe própria', () {
    for (final cls in cinzasDeVelmora.classes) {
      expect(cinzasDeVelmora.beatsFor(cls.id), hasLength(6), reason: cls.id);
    }
    expect(cinzasDeVelmora.synopsis, isNotEmpty);
    expect(ecosDeNeon.hasClasses, isFalse);
    expect(ecosDeNeon.promptSummary(), contains('Kitsune'));
    expect(Character, isNotNull);
  });
}
