import 'dart:math';

import 'package:airpg/application/chat/reply_protocol.dart';
import 'package:airpg/application/rpg/rpg_prompt.dart';
import 'package:airpg/application/rpg/tool_executor.dart';
import 'package:airpg/engine/character.dart';
import 'package:airpg/engine/dice.dart';
import 'package:airpg/engine/world.dart';
import 'package:flutter_test/flutter_test.dart';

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

ToolExecutor _exec(List<int> dice) =>
    ToolExecutor(roller: DiceRoller(_Scripted(dice)));

RpgState _state() => RpgState(
  world: cinzasDeVelmora,
  character: cinzasDeVelmora.createCharacter(cls: juramentado, name: 'Ana'),
);

List<ToolCall> _calls(String raw) => ReplyProtocol.parse(raw).tools;

void main() {
  test('teste de perícia rola no motor e pede narração', () {
    final s = _state();
    final run = _exec([15]).run(s, _calls('[[TESTE: Percepção | 12]]'));
    expect(run.cards.single, contains('Percepção'));
    expect(run.needsNarration, isTrue);
  });

  test('CD fora de 5 a 30 e perícia inexistente não são aplicadas', () {
    final run = _exec([10, 10])
        .run(_state(), _calls('[[TESTE: Luta | 99]][[TESTE: Voar | 10]]'));
    expect(run.cards, isEmpty);
    expect(run.errors, hasLength(2));
    expect(run.errors.every((c) => c.startsWith('Não aplicado')), isTrue);
    // Erro não pede nova narração: só o aviso silencioso ao Mestre.
    expect(run.needsNarration, isFalse);
  });

  test('inimigo, ataque do jogador e reação do inimigo', () {
    final s = _state();
    // iniciativa jogador, iniciativa lobo, ataque (d20), dano, ataque do lobo, dano do lobo
    final run = _exec([10, 5, 18, 4, 12, 3, 2, 2, 2, 2]).run(
      s,
      _calls(
        '[[INIMIGO: Lobo | 20 | 10 | 3 | 1d6+1 | fisico]]'
        '[[ATAQUE: Lobo]]',
      ),
    );
    expect(s.combat, isNotNull);
    expect(run.cards.length, greaterThanOrEqualTo(2));
    expect(run.needsNarration, isTrue);
    expect(s.combat!.enemies.single.hp, lessThan(20));
  });

  test('números com texto em volta ("PV 100") são lidos', () {
    final s = _state();
    final run = _exec([10, 5]).run(
      s,
      _calls('[[INIMIGO: Lobo | PV 100 | CA 12 | +3 | 1d6+1 | fisico]]'),
    );
    expect(run.errors, isEmpty);
    expect(s.combat, isNotNull);
  });

  test('limites do inimigo são respeitados', () {
    final s = _state();
    final run = _exec([10])
        .run(s, _calls('[[INIMIGO: Titã | 5000 | 10 | 3 | 1d6 | fisico]]'));
    expect(run.errors.single, startsWith('Não aplicado'));
    expect(s.combat, isNull);
  });

  test('ataque sem combate é recusado', () {
    final run = _exec([10]).run(_state(), _calls('[[ATAQUE: Lobo]]'));
    expect(run.errors.single, contains('combate'));
  });

  test(
    'dano do cenário usa RD e pode derrubar; caído não toma golpe comum',
    () {
      final s = _state();
      final hp = s.character.hp;
      final run = _exec([6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 3])
          .run(s, _calls('[[DANO: 10d6 | fisico]][[DANO: 1d4 | fisico]]'));
      expect(s.character.status, CharacterStatus.downed);
      expect(s.character.hp, 0);
      expect(hp, greaterThan(0));
      expect(run.cards.last, contains('caído'));
    },
  );

  test('item, descanso e XP', () {
    final s = _state();
    final run = _exec([1]).run(
      s,
      _calls('[[ITEM: Corda | 2]][[XP: 5 | Venceu o lobo]][[DESCANSO: curto]]'),
    );
    expect(
      s.character.inventory.any((i) => i.name == 'Corda' && i.quantity == 2),
      isTrue,
    );
    expect(s.character.xp, 5);
    expect(run.cards.length, 4);
  });

  test('descanso em combate é recusado e fim de combate limpa o estado', () {
    final s = _state();
    _exec([10, 5])
        .run(s, _calls('[[INIMIGO: Rato | 3 | 5 | 0 | 1d4 | fisico]]'));
    expect(s.combat, isNotNull);
    final r = _exec([1]).run(s, _calls('[[DESCANSO: longo]]'));
    expect(r.errors.single, startsWith('Não aplicado'));
    _exec([1]).run(s, _calls('[[FIMCOMBATE: fugiu]]'));
    expect(s.combat, isNull);
  });

  test('morto não recebe operações', () {
    final s = _state()..character.status = CharacterStatus.dead;
    final run = _exec([1]).run(s, _calls('[[XP: 5 | x]]'));
    expect(run.errors.single, startsWith('Não aplicado'));
  });

  test('prompt do RPG traz mundo, ficha e combate sem passar do razoável', () {
    final s = _state();
    _exec([10, 5])
        .run(s, _calls('[[INIMIGO: Rato | 3 | 5 | 0 | 1d4 | fisico]]'));
    final text = RpgPrompt.compose(
      base: 'BASE',
      worldText: s.world.promptSummary(),
      character: s.character,
      combat: s.combat,
    );
    expect(text, startsWith('BASE'));
    expect(text, contains('Ana'));
    expect(text, contains('COMBATE'));
    expect(text, contains('Rato'));
    expect(text.length, lessThan(5000));
  });
}
