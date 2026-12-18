import '../../domain/entities/background_spec.dart';
import '../../domain/entities/campaign_image.dart';

/// Pedido de imagem do Mestre: só o tipo é mostrado ao jogador.
class ImageOffer {
  const ImageOffer({required this.kind, required this.description, this.style});

  final ImageKind kind;

  /// Descrição visual (em inglês, curta) que vai para o gerador.
  final String description;

  /// Estilo visual escolhido pelo Mestre para combinar com a campanha.
  final String? style;
}

/// Chamada de operação do motor de regras escrita pelo Mestre.
class ToolCall {
  const ToolCall(this.name, this.args);

  /// Nome normalizado (maiúsculas, sem acento): TESTE, ATAQUE…
  final String name;
  final List<String> args;

  String arg(int i) => i < args.length ? args[i] : '';
}

class ParsedReply {
  const ParsedReply({
    required this.text,
    this.memory = const [],
    this.image,
    this.background,
    this.tools = const [],
  });

  /// Texto da narração, sem nenhuma marcação `[[...]]`.
  final String text;
  final List<String> memory;
  final ImageOffer? image;
  final BackgroundSpec? background;
  final List<ToolCall> tools;
}

/// Marcações `[[NOME: ...]]` que o Mestre escreve na resposta. O app as lê,
/// age e as tira do texto exibido e do histórico.
abstract final class ReplyProtocol {
  static final RegExp _marker = RegExp(
    r'\[\[\s*([A-Za-zÀ-ÿ_]{2,16})\s*(?::(.*?))?\]\]',
    dotAll: true,
  );

  static const int maxImageDescription = 200;
  static const int maxImageStyle = 80;

  static String _name(String raw) {
    const from = 'ÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ';
    const to = 'AAAAAEEEEIIIIOOOOOUUUUC';
    final b = StringBuffer();
    for (final r in raw.toUpperCase().runes) {
      final c = String.fromCharCode(r);
      final i = from.indexOf(c);
      b.write(i >= 0 ? to[i] : c);
    }
    return b.toString();
  }

  /// Texto sem marcações. Com [streaming], também esconde uma marcação ainda
  /// incompleta no fim, para ela não "piscar" na tela.
  static String strip(String text, {bool streaming = false}) {
    var out = text.replaceAll(RegExp(r'\[\[.*?\]\]', dotAll: true), '');
    if (streaming) {
      final open = out.lastIndexOf('[[');
      if (open >= 0) {
        out = out.substring(0, open);
      } else if (out.endsWith('[')) {
        out = out.substring(0, out.length - 1);
      }
    }
    out = out.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return streaming ? out.trimLeft() : out.trim();
  }

  static String _clean(String s, int max) {
    final one = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    return one.length <= max ? one : one.substring(0, max).trimRight();
  }

  /// Lê todas as marcações de [raw].
  static ParsedReply parse(String raw) {
    final memory = <String>[];
    final tools = <ToolCall>[];
    ImageOffer? image;
    BackgroundSpec? background;
    for (final m in _marker.allMatches(raw)) {
      final name = _name(m.group(1)!);
      final body = (m.group(2) ?? '').trim();
      switch (name) {
        case 'MEMORIA':
          if (body.isNotEmpty) memory.add(body);
        case 'IMAGEM':
          image ??= _image(body);
        case 'FUNDO':
          background ??= BackgroundSpec.parse(body);
        default:
          if (_toolNames.contains(name)) {
            tools.add(
              ToolCall(name, [
                for (final a in body.split('|')) a.trim(),
              ]..removeWhere((a) => a.isEmpty && body.isEmpty)),
            );
          }
      }
    }
    return ParsedReply(
      text: strip(raw),
      memory: memory,
      image: image,
      background: background,
      tools: tools,
    );
  }

  static ImageOffer? _image(String body) {
    final parts = body.split('|').map((s) => s.trim()).toList();
    if (parts.length < 2) return null;
    final kind = ImageKind.fromText(parts[0]);
    final description = _clean(parts[1], maxImageDescription);
    if (kind == null || description.length < 3) return null;
    final style = parts.length > 2 ? _clean(parts[2], maxImageStyle) : '';
    return ImageOffer(
      kind: kind,
      description: description,
      style: style.isEmpty ? null : style,
    );
  }

  /// Há uma marcação IMAGEM completa e nenhum texto narrado antes dela?
  /// (Só nesse caso o app interrompe a geração para pedir permissão.)
  static ImageOffer? leadingImageOffer(String raw) {
    final m = _marker.firstMatch(raw);
    if (m == null || _name(m.group(1)!) != 'IMAGEM') return null;
    final before = strip(raw.substring(0, m.start));
    if (before.isNotEmpty) return null;
    return _image((m.group(2) ?? '').trim());
  }

  static const Set<String> _toolNames = {
    'TESTE',
    'ATAQUE',
    'INIMIGO',
    'DANO',
    'CURA',
    'XP',
    'ITEM',
    'REMOVER',
    'DESCANSO',
    'HABILIDADE',
    'FIMCOMBATE',
    'ESTADO',
    'CAIDO',
    'PERICIA',
    'EQUIPAR',
  };
}
