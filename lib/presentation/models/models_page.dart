import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../app/theme.dart';
import '../../core/formatting.dart';
import '../widgets/model_status.dart';
import '../widgets/status_dot.dart';
import 'model_detail_page.dart';

/// Catálogo de modelos locais. Por enquanto, só o Gemma 4 E4B.
class ModelsPage extends StatelessWidget {
  const ModelsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Modelos de IA')),
      body: ListenableBuilder(
        listenable: deps.installations,
        builder: (context, _) {
          final models = deps.installations.catalog;
          return ListView.separated(
            itemCount: models.length + 1,
            separatorBuilder: (_, i) =>
                i == 0 ? const SizedBox.shrink() : const Divider(indent: 20),
            itemBuilder: (context, i) {
              if (i == 0) {
                return const Padding(
                  padding: EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: Text(
                    'Os modelos rodam no aparelho e ficam no armazenamento '
                    'privado do app. Remover um modelo não apaga suas '
                    'conversas.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                );
              }
              final m = models[i - 1];
              final inst = deps.installations.installationOf(m);
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 6,
                ),
                title: Row(
                  children: [
                    Flexible(
                      child: Text(
                        m.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (m.recommended) ...[
                      const SizedBox(width: 8),
                      const Text(
                        'Recomendado',
                        style: TextStyle(color: AppColors.accent, fontSize: 12),
                      ),
                    ],
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      StatusDot(color: installColor(inst.status)),
                      const SizedBox(width: 8),
                      Text(
                        '${inst.status.label} · ${m.vendor} · ${formatBytes(m.artifact.sizeBytes)}',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ModelDetailPage(model: m),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
