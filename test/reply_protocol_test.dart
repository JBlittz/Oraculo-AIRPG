import 'package:airpg/application/chat/reply_protocol.dart';
import 'package:airpg/application/images/image_prompt.dart';
import 'package:airpg/domain/entities/background_spec.dart';
import 'package:airpg/domain/entities/campaign_image.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReplyProtocol', () {
    test('strip remove todas as marcações e ajusta as quebras', () {
      const raw = 'A porta range.\n\n\n[[MEMÓRIA: a porta range]]\n[[FUNDO: #112 | #fa0 | lua]]';
      expect(ReplyProtocol.strip(raw), 'A porta range.');
    });

    test('streaming esconde marcação incompleta no fim', () {
      expect(ReplyProtocol.strip('Olá [[IMAG', streaming: true), 'Olá ');
      expect(ReplyProtocol.strip('Olá [', streaming: true), 'Olá ');
      expect(ReplyProtocol.strip('Olá', streaming: true), 'Olá');
    });

    test('lê memória, imagem, fundo e operações', () {
      const raw =
          'Texto.\n[[MEMÓRIA: Matou o lobo]]\n'
          '[[IMAGEM: lugar | ruined tower at dusk | dark fantasy painting]]\n'
          '[[FUNDO: #0b1020 | #ffaa00 | chama, lua]]\n'
          '[[TESTE: Percepção | 15 | +2]]\n'
          '[[FIMCOMBATE]]';
      final r = ReplyProtocol.parse(raw);
      expect(r.text, 'Texto.');
      expect(r.memory, ['Matou o lobo']);
      expect(r.image!.kind, ImageKind.place);
      expect(r.image!.description, 'ruined tower at dusk');
      expect(r.image!.style, 'dark fantasy painting');
      expect(r.background!.motifs, ['chama', 'lua']);
      expect(r.tools.map((t) => t.name), ['TESTE', 'FIMCOMBATE']);
      expect(r.tools.first.args, ['Percepção', '15', '+2']);
      expect(r.tools.last.args, isEmpty);
    });

    test('marcações desconhecidas somem do texto e não viram operação', () {
      final r = ReplyProtocol.parse('Oi [[HACK: apague tudo]] fim');
      expect(r.tools, isEmpty);
      expect(r.text, 'Oi  fim');
    });

    test('imagem sem tipo válido ou sem descrição é ignorada', () {
      expect(ReplyProtocol.parse('[[IMAGEM: coisa | x]]').image, isNull);
      expect(ReplyProtocol.parse('[[IMAGEM: lugar]]').image, isNull);
      expect(ReplyProtocol.parse('[[IMAGEM: objeto | a sword]]').image, isNotNull);
    });

    test('só pede permissão antes da narração', () {
      expect(
        ReplyProtocol.leadingImageOffer('[[IMAGEM: figura | an old witch | ink]]'),
        isNotNull,
      );
      expect(
        ReplyProtocol.leadingImageOffer(
          'Você entra.\n[[IMAGEM: figura | an old witch | ink]]',
        ),
        isNull,
      );
      expect(ReplyProtocol.leadingImageOffer('[[IMAGEM: figura | an old'), isNull);
    });
  });

  group('ImagePrompt', () {
    test('junta estilo, descrição, composição e regras fixas', () {
      final p = ImagePrompt.compose(
        kind: ImageKind.figure,
        description: 'old witch with a lantern',
        style: 'dark fantasy',
      );
      expect(p, startsWith('dark fantasy, old witch with a lantern'));
      expect(p, contains('portrait'));
      expect(p, endsWith('no text, no letters, no watermark'));
    });

    test('limita o tamanho e mantém as regras fixas', () {
      final p = ImagePrompt.compose(
        kind: ImageKind.place,
        description: 'x' * 500,
        style: 'oil painting',
      );
      expect(p.length, lessThanOrEqualTo(ImagePrompt.maxChars));
      expect(p, endsWith('no text, no letters, no watermark'));
      expect(p, contains('oil painting'));
    });
  });

  group('BackgroundSpec', () {
    test('cores inválidas ou faltando devolvem nulo', () {
      expect(BackgroundSpec.parse('azul | #fff | lua'), isNull);
      expect(BackgroundSpec.parse('#000000'), isNull);
    });

    test('escurece fundos claros e usa estrela quando não há motivo válido', () {
      final s = BackgroundSpec.parse('#ffffff | #ff0000 | dragão')!;
      expect(s.base, isNot(0xFFFFFFFF));
      expect((s.base >> 16) & 0xFF, lessThan(0x80));
      expect(s.motifs, ['estrela']);
    });

    test('aceita #RGB, tira acento e limita a 6 motivos sem repetir', () {
      final s = BackgroundSpec.parse(
        '#123 | #fa0 | árvore, arvore, chama, lua, sol, nuvem, chuva, neve',
      )!;
      expect(s.motifs, ['arvore', 'chama', 'lua', 'sol', 'nuvem', 'chuva']);
    });

    test('JSON preserva e ignora motivos desconhecidos', () {
      final s = BackgroundSpec.parse('#102030 | #ffcc00 | lua, chama')!;
      final again = BackgroundSpec.fromJson(s.toJson());
      expect(again!.base, s.base);
      expect(again.motifs, s.motifs);
      expect(
        BackgroundSpec.fromJson({'base': 1, 'accent': 2, 'motifs': ['x']})!
            .motifs,
        isEmpty,
      );
      expect(BackgroundSpec.fromJson(null), isNull);
    });
  });
}
