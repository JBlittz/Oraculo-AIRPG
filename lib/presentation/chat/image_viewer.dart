import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../application/chat/chat_controller.dart';
import '../../application/images/image_service.dart';
import '../../domain/entities/campaign_image.dart';

/// Imagem da campanha lida do disco. Se o arquivo sumiu, mostra um aviso.
class CampaignImageView extends StatelessWidget {
  const CampaignImageView({
    super.key,
    required this.image,
    required this.service,
    this.fit = BoxFit.cover,
  });

  final CampaignImage image;
  final ImageService service;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.file(
      File(service.pathOf(image)),
      fit: fit,
      cacheWidth: 768,
      errorBuilder: (_, _, _) => const ColoredBox(
        color: AppColors.surface,
        child: Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Amplia a imagem (sem ocupar a tela toda) com o botão de excluir.
Future<void> showImageViewer(
  BuildContext context, {
  required CampaignImage image,
  required ImageService service,
  required ChatController chat,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.all(28),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: InteractiveViewer(
              maxScale: 4,
              child: CampaignImageView(
                image: image,
                service: service,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    image.kind.label,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                IconButton(
                  tooltip: 'Excluir imagem',
                  color: AppColors.danger,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: ctx,
                      builder: (c) => AlertDialog(
                        title: const Text('Excluir imagem?'),
                        content: const Text(
                          'O arquivo é apagado deste aparelho.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(c, false),
                            child: const Text('Cancelar'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(c, true),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.danger,
                            ),
                            child: const Text('Excluir'),
                          ),
                        ],
                      ),
                    );
                    if (ok != true) return;
                    await chat.deleteImage(image);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
