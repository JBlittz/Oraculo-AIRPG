import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../core/project_links.dart';

/// Rodapé das configurações: aviso de copyright, licença e link para a
/// página do projeto no GitHub.
class AboutFooter extends StatelessWidget {
  const AboutFooter({super.key});

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var ok = false;
    try {
      ok = await launchUrl(
        Uri.parse(ProjectLinks.repository),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      ok = false;
    }
    if (ok) return;
    await Clipboard.setData(const ClipboardData(text: ProjectLinks.repository));
    messenger.showSnackBar(const SnackBar(content: Text('Link copiado')));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
      child: Column(
        children: [
          const Text(
            'Oráculo · ${ProjectLinks.copyright}\n'
            'Software livre sob a ${ProjectLinks.license}',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: () => _open(context),
            borderRadius: BorderRadius.circular(6),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                'Código-fonte e contribuições no GitHub',
                style: TextStyle(
                  color: AppColors.accent,
                  fontSize: 13,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.accent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
