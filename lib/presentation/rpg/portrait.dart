import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../application/chat/chat_controller.dart';
import '../../application/images/image_service.dart';
import '../../engine/character.dart';
import '../chat/image_viewer.dart';

/// Foto da ficha: a imagem escolhida ou gerada; na falta dela, um ícone SVG
/// simples cuja cor vem da classe.
class Portrait extends StatelessWidget {
  const Portrait({
    super.key,
    required this.character,
    required this.chat,
    required this.images,
    this.size = 84,
  });

  final Character character;
  final ChatController chat;
  final ImageService images;
  final double size;

  @override
  Widget build(BuildContext context) {
    final id = character.portraitImageId;
    final image = id == null
        ? null
        : chat.gallery.where((i) => i.id == id).firstOrNull;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 4),
      child: SizedBox(
        width: size,
        height: size,
        child: image != null
            ? CampaignImageView(image: image, service: images)
            : SvgPicture.string(portraitSvg(character)),
      ),
    );
  }
}

/// Ícone vetorial simples (busto sobre fundo colorido). Determinístico: a
/// mesma classe e nome dão sempre o mesmo desenho.
String portraitSvg(Character c) {
  final hue = (c.classId.hashCode & 0x7fffffff) % 360;
  final bg = _hsl(hue.toDouble(), 0.35, 0.22);
  final fg = _hsl(hue.toDouble(), 0.30, 0.62);
  final initial = c.name.trim().isEmpty ? '?' : c.name.trim()[0].toUpperCase();
  return '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">
  <rect width="100" height="100" fill="$bg"/>
  <circle cx="50" cy="38" r="17" fill="$fg"/>
  <path d="M16 100c0-22 15-36 34-36s34 14 34 36z" fill="$fg"/>
  <text x="50" y="45" font-size="20" text-anchor="middle" fill="$bg" font-family="sans-serif" font-weight="bold">$initial</text>
</svg>''';
}

String _hsl(double h, double s, double l) {
  final c = (1 - (2 * l - 1).abs()) * s;
  final x = c * (1 - ((h / 60) % 2 - 1).abs());
  final m = l - c / 2;
  final (r, g, b) = switch (h ~/ 60) {
    0 => (c, x, 0.0),
    1 => (x, c, 0.0),
    2 => (0.0, c, x),
    3 => (0.0, x, c),
    4 => (x, 0.0, c),
    _ => (c, 0.0, x),
  };
  String hex(double v) =>
      ((v + m) * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  return '#${hex(r)}${hex(g)}${hex(b)}';
}

/// Cor usada nas barras da ficha.
const Color hpColor = AppColors.danger;
const Color mpColor = Color(0xFF6FA8DC);
