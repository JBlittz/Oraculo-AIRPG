import 'package:airpg/application/chat/adventure_memory.dart';
import 'package:airpg/domain/entities/memory_note.dart';
import 'package:flutter_test/flutter_test.dart';

MemoryNote _n(String text, int i) => MemoryNote(
  id: '$i',
  sessionId: 's',
  text: text,
  createdAt: DateTime(2026, 1, 1, 0, 0, i),
);

void main() {
  group('marcação [[MEMÓRIA: ...]]', () {
    test('extrai pontos e remove a marcação do texto', () {
      const raw =
          'A porta se fecha atrás de você.\n[[MEMÓRIA: O jogador jurou vingar Mira.]]';
      expect(AdventureMemory.extract(raw), ['O jogador jurou vingar Mira.']);
      expect(
        AdventureMemory.visibleText(raw),
        'A porta se fecha atrás de você.',
      );
    });

    test('aceita variações de caixa, acento e espaços', () {
      expect(AdventureMemory.extract('x [[ memoria :  Achou a chave ]]'), [
        'Achou a chave',
      ]);
    });

    test('durante o streaming esconde marcação incompleta', () {
      expect(
        AdventureMemory.visibleText('Texto. [[MEMÓR', streaming: true),
        'Texto. ',
      );
      expect(AdventureMemory.visibleText('Texto [', streaming: true), 'Texto ');
      expect(
        AdventureMemory.visibleText(
          'Texto [[MEMÓRIA: a]] fim',
          streaming: true,
        ),
        'Texto  fim',
      );
    });

    test('ponto vazio é ignorado e ponto longo é cortado', () {
      expect(AdventureMemory.extract('[[MEMÓRIA:   ]]'), isEmpty);
      final long = AdventureMemory.extract('[[MEMÓRIA: ${'a' * 500}]]').single;
      expect(long.length, AdventureMemory.maxNoteChars);
    });

    test('não repete pontos que já existem', () {
      final fresh = AdventureMemory.newOnly(
        ['O rei morreu.', 'O jogador achou a espada.'],
        [_n('o rei morreu', 1)],
      );
      expect(fresh, ['O jogador achou a espada.']);
    });
  });

  group('prompt com memória fixa', () {
    test('sem pontos, o prompt não muda', () {
      expect(
        AdventureMemory.compose(base: 'base', notes: [], contextTokens: 4096),
        'base',
      );
    });

    test('inclui os pontos em ordem cronológica', () {
      final out = AdventureMemory.compose(
        base: 'base',
        notes: [_n('Primeiro.', 1), _n('Segundo.', 2)],
        contextTokens: 8192,
      );
      expect(out, startsWith('base'));
      expect(out.indexOf('Primeiro.'), lessThan(out.indexOf('Segundo.')));
    });

    test('respeita o orçamento: os mais novos ficam e avisa dos omitidos', () {
      final notes = [
        for (var i = 0; i < 50; i++) _n('Ponto numero $i ${'x' * 150}', i),
      ];
      final out = AdventureMemory.compose(
        base: 'base',
        notes: notes,
        contextTokens: 2048,
      );
      expect(out, contains('Ponto numero 49'));
      expect(out, isNot(contains('Ponto numero 0 ')));
      expect(out, contains('mais antigos não cabem'));
    });
  });
}
