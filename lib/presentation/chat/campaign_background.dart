import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/entities/background_spec.dart';

/// Desenho (ícone vetorial) de cada motivo permitido ao Mestre.
const Map<String, IconData> motifIcons = {
  'chama': Icons.local_fire_department_rounded,
  'estrela': Icons.star_rounded,
  'lua': Icons.nightlight_round,
  'sol': Icons.wb_sunny_rounded,
  'nuvem': Icons.cloud_rounded,
  'chuva': Icons.water_drop_rounded,
  'neve': Icons.ac_unit_rounded,
  'folha': Icons.eco_rounded,
  'arvore': Icons.park_rounded,
  'montanha': Icons.terrain_rounded,
  'onda': Icons.waves_rounded,
  'escudo': Icons.shield_rounded,
  'coroa': Icons.emoji_events_rounded,
  'coracao': Icons.favorite_rounded,
  'raio': Icons.bolt_rounded,
  'olho': Icons.visibility_rounded,
  'chave': Icons.vpn_key_rounded,
  'livro': Icons.menu_book_rounded,
  'caveira': Icons.dangerous_rounded,
  'pegada': Icons.pets_rounded,
  'navio': Icons.sailing_rounded,
  'castelo': Icons.castle_rounded,
  'tocha': Icons.flashlight_on_rounded,
  'pocao': Icons.science_rounded,
  'vento': Icons.air_rounded,
  'cinza': Icons.grain_rounded,
  'casa': Icons.home_rounded,
  'cidade': Icons.location_city_rounded,
};

/// Fundo da campanha: cor escura com motivos vetoriais espalhados, bem
/// discretos. Sem imagens.
class CampaignBackground extends StatelessWidget {
  const CampaignBackground({super.key, required this.spec, required this.child});

  final BackgroundSpec? spec;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = spec;
    if (s == null) {
      return ColoredBox(color: AppColors.background, child: child);
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      color: Color(s.base),
      child: CustomPaint(
        painter: _MotifPainter(s),
        child: child,
      ),
    );
  }
}

class _MotifPainter extends CustomPainter {
  _MotifPainter(this.spec);

  final BackgroundSpec spec;

  @override
  void paint(Canvas canvas, Size size) {
    final icons = [
      for (final m in spec.motifs)
        if (motifIcons[m] != null) motifIcons[m]!,
    ];
    if (icons.isEmpty) return;
    // Posições fixas para a mesma campanha: o fundo não "pula" ao reconstruir.
    final rnd = math.Random(spec.motifs.join().hashCode ^ spec.accent);
    const cell = 96.0;
    final cols = (size.width / cell).ceil() + 1;
    final rows = (size.height / cell).ceil() + 1;
    final color = Color(spec.accent).withValues(alpha: 0.10);
    var n = 0;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final icon = icons[(n++ + rnd.nextInt(icons.length)) % icons.length];
        final fontSize = 26.0 + rnd.nextInt(22);
        final painter = TextPainter(
          text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
              fontSize: fontSize,
              fontFamily: icon.fontFamily,
              package: icon.fontPackage,
              color: color,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final dx = c * cell + rnd.nextDouble() * (cell - fontSize);
        final dy = r * cell + rnd.nextDouble() * (cell - fontSize);
        canvas.save();
        canvas.translate(dx + painter.width / 2, dy + painter.height / 2);
        canvas.rotate((rnd.nextDouble() - 0.5) * 0.9);
        painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_MotifPainter old) =>
      old.spec.base != spec.base ||
      old.spec.accent != spec.accent ||
      old.spec.motifs.join() != spec.motifs.join();
}
