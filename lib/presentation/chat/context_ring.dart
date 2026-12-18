import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../application/chat/chat_controller.dart';

/// Cor do anel: normal até a metade, amarelo depois, vermelho a partir de 85%.
Color contextColor(double fraction) {
  if (fraction >= 0.85) return AppColors.danger;
  if (fraction >= 0.5) return AppColors.warning;
  return AppColors.accent;
}

/// Anel que enche conforme o contexto da conversa enche.
class ContextRing extends StatelessWidget {
  const ContextRing({super.key, required this.usage, required this.onPressed});

  final ContextUsage usage;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final f = usage.fraction;
    return IconButton(
      tooltip: 'Memória, contexto e imagens',
      onPressed: onPressed,
      icon: SizedBox(
        width: 26,
        height: 26,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: f),
          duration: const Duration(milliseconds: 400),
          builder: (context, value, _) => CustomPaint(
            painter: _RingPainter(value, contextColor(value)),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.fraction, this.color);

  final double fraction;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 3.5;
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.divider;
    canvas.drawOval(arc, track);
    if (fraction <= 0) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(arc, -math.pi / 2, 2 * math.pi * fraction, false, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.color != color;
}
