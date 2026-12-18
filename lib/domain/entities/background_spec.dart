import 'dart:math' as math;

/// Motivos vetoriais que o Mestre pode usar no fundo do chat (sem imagens).
/// Cada nome tem um desenho correspondente na camada de apresentação.
const List<String> backgroundMotifs = [
  'chama', 'estrela', 'lua', 'sol', 'nuvem', 'chuva', 'neve', 'folha',
  'arvore', 'montanha', 'onda', 'escudo', 'coroa', 'coracao', 'raio', 'olho',
  'chave', 'livro', 'caveira', 'pegada', 'navio', 'castelo', 'tocha',
  'pocao', 'vento', 'cinza', 'casa', 'cidade',
];

/// Fundo do chat de uma campanha: duas cores e alguns motivos repetidos em
/// padrão. É definido pelo Mestre (cena e clima) ou pelo jogador.
class BackgroundSpec {
  const BackgroundSpec({
    required this.base,
    required this.accent,
    required this.motifs,
  });

  /// Cores em ARGB (0xFFRRGGBB).
  final int base;
  final int accent;
  final List<String> motifs;

  /// Padrão do app: sem motivos, cor do tema.
  static const int maxMotifs = 6;

  Map<String, Object?> toJson() => {
    'base': base,
    'accent': accent,
    'motifs': motifs,
  };

  static BackgroundSpec? fromJson(Map<String, Object?>? j) {
    if (j == null) return null;
    final base = (j['base'] as num?)?.toInt();
    final accent = (j['accent'] as num?)?.toInt();
    if (base == null || accent == null) return null;
    return BackgroundSpec(
      base: base,
      accent: accent,
      motifs: [
        for (final m in (j['motifs'] as List?) ?? const [])
          if (backgroundMotifs.contains(m)) m as String,
      ],
    );
  }

  /// Lê o conteúdo de `[[FUNDO: corFundo | corDestaque | motivos]]`.
  /// Devolve nulo se as cores forem inválidas. Motivos desconhecidos são
  /// ignorados; sem nenhum válido, usa "estrela".
  static BackgroundSpec? parse(String body) {
    final parts = body.split('|').map((s) => s.trim()).toList();
    if (parts.length < 2) return null;
    final base = parseHexColor(parts[0]);
    final accent = parseHexColor(parts[1]);
    if (base == null || accent == null) return null;
    final motifs = <String>[];
    if (parts.length > 2) {
      for (final raw in parts[2].split(RegExp(r'[,;/]'))) {
        final key = _plain(raw);
        if (backgroundMotifs.contains(key) && !motifs.contains(key)) {
          motifs.add(key);
        }
        if (motifs.length >= maxMotifs) break;
      }
    }
    return BackgroundSpec(
      base: darkenForReading(base),
      accent: accent | 0xFF000000,
      motifs: motifs.isEmpty ? const ['estrela'] : motifs,
    );
  }

  static String _plain(String s) {
    const from = 'áàâãéêíóôõúç';
    const to = 'aaaaeeiooouc';
    final b = StringBuffer();
    for (final r in s.toLowerCase().trim().runes) {
      final c = String.fromCharCode(r);
      final i = from.indexOf(c);
      b.write(i >= 0 ? to[i] : c);
    }
    return b.toString();
  }
}

/// `#RGB` ou `#RRGGBB` (com ou sem `#`) para ARGB opaco; nulo se inválido.
int? parseHexColor(String text) {
  var t = text.trim();
  if (t.startsWith('#')) t = t.substring(1);
  if (t.length == 3) t = t.split('').map((c) => '$c$c').join();
  if (t.length != 6 || !RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(t)) return null;
  return 0xFF000000 | int.parse(t, radix: 16);
}

/// O app tem tema escuro: fundos claros demais escurecem para o texto
/// continuar legível (luminância máxima ≈ 0,18).
int darkenForReading(int argb) {
  final r = (argb >> 16) & 0xFF;
  final g = (argb >> 8) & 0xFF;
  final b = argb & 0xFF;
  double lin(int v) {
    final c = v / 255;
    return c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  final lum = 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
  const maxLum = 0.18;
  if (lum <= maxLum) return argb | 0xFF000000;
  final k = math.sqrt(maxLum / lum);
  int s(int v) => (v * k).round().clamp(0, 255);
  return 0xFF000000 | (s(r) << 16) | (s(g) << 8) | s(b);
}
