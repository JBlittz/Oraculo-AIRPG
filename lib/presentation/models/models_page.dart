import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../app/theme.dart';
import '../../core/formatting.dart';
import '../../domain/entities/ai_model.dart';
import '../../domain/entities/device_resources.dart';
import '../../domain/entities/model_installation.dart';
import '../settings/performance_settings.dart';
import '../widgets/info_row.dart';
import '../widgets/model_status.dart';
import '../widgets/status_dot.dart';
import 'model_detail_page.dart';

/// Catálogo de modelos locais: 3 de texto (escolhe-se um) e 1 de imagens.
class ModelsPage extends StatefulWidget {
  const ModelsPage({super.key});

  @override
  State<ModelsPage> createState() => _ModelsPageState();
}

class _ModelsPageState extends State<ModelsPage> {
  MemoryInfo? _memory;
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    AppScope.of(context).installations.memoryInfo().then((m) {
      if (mounted) setState(() => _memory = m);
    });
  }

  /// Só avisa: nunca impede baixar ou usar um modelo.
  bool _lowRam(AIModel m) {
    final min = m.minRecommendedRamGb;
    final mem = _memory;
    if (min == null || mem == null) return false;
    return mem.totalPhysicalBytes < min * 0.85 * 1000 * 1000 * 1000;
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Modelos de IA')),
      body: ListenableBuilder(
        listenable: Listenable.merge([deps.installations, deps.runtime]),
        builder: (context, _) {
          final text = [
            for (final m in deps.installations.catalog)
              if (m.isText) m,
          ];
          final images = [
            for (final m in deps.installations.catalog)
              if (!m.isText) m,
          ];
          final selectedId = deps.runtime.selectedModel?.id;
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Text(
                  'Os modelos rodam no aparelho e ficam no armazenamento '
                  'privado do app. Remover um modelo não apaga suas '
                  'conversas.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ),
              const SectionLabel('Desempenho e contexto'),
              const PerformanceSettings(),
              const SectionLabel('Texto — escolha um para ser o Mestre'),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Text(
                  'Só um fica em uso por vez, mas os três podem estar no '
                  'aparelho (e cada um pode ser excluído).',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
              for (final m in text)
                _ModelTile(
                  model: m,
                  inst: deps.installations.installationOf(m),
                  inUse: m.id == selectedId,
                  lowRam: _lowRam(m),
                ),
              const SectionLabel('Imagens — opcional'),
              for (final m in images)
                _ModelTile(
                  model: m,
                  inst: deps.installations.installationOf(m),
                  inUse: false,
                  lowRam: _lowRam(m),
                ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Text(
                  'RAM mínima e velocidade são estimativas do projeto '
                  '[Inferência], não medições em aparelho.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ModelTile extends StatelessWidget {
  const _ModelTile({
    required this.model,
    required this.inst,
    required this.inUse,
    required this.lowRam,
  });

  final AIModel model;
  final ModelInstallation inst;
  final bool inUse;
  final bool lowRam;

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final canUse = model.isText && inst.isInstalled && !inUse;
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ModelDetailPage(model: model)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        model.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (model.recommended)
                        const Text(
                          'Recomendado',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontSize: 12,
                          ),
                        ),
                      if (inUse)
                        const Text(
                          'Em uso',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      StatusDot(color: installColor(inst.status)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${inst.status.label} · ${formatBytes(model.artifact.sizeBytes)}'
                          '${model.minRecommendedRamGb != null ? ' · RAM mín. ${model.minRecommendedRamGb} GB*' : ''}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (lowRam) ...[
                    const SizedBox(height: 6),
                    const Text(
                      'Aviso: este aparelho tem menos RAM que a recomendada. '
                      'Você pode instalar e tentar mesmo assim; o modelo pode '
                      'ficar lento ou não carregar.',
                      style: TextStyle(color: AppColors.warning, fontSize: 12),
                    ),
                  ],
                  if (model.comparison != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      model.comparison!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (canUse)
              TextButton(
                onPressed: () => deps.runtime.selectModel(model),
                child: const Text('Usar'),
              )
            else
              const Padding(
                padding: EdgeInsets.only(top: 4, left: 8, right: 8),
                child: Icon(Icons.chevron_right_rounded),
              ),
          ],
        ),
      ),
    );
  }
}
