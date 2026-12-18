import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../app/theme.dart';
import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/inference_settings.dart';
import 'inference_settings_sheet.dart';

/// Modo Lento/Normal/Rápido, janela de contexto personalizável e acesso aos
/// parâmetros de inferência. Fica no topo da tela de modelos.
class PerformanceSettings extends StatelessWidget {
  const PerformanceSettings({super.key});

  static const _presets = [2048, 4096, 8192, 16384, 32768];

  @override
  Widget build(BuildContext context) {
    final runtime = AppScope.of(context).runtime;
    // `const PerformanceSettings()` não é reconstruído pelo pai; por isso
    // escuta o runtime diretamente (senão os botões só mudavam ao reabrir).
    return ListenableBuilder(
      listenable: runtime,
      builder: (context, _) => _buildBody(context, runtime.settings),
    );
  }

  Widget _buildBody(BuildContext context, InferenceSettings s) {
    final cap = s.contextCap;
    final custom = s.customContextTokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Limite de RAM / desempenho',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                tooltip: 'O que isso muda?',
                onPressed: () => _explain(context),
                icon: const Icon(Icons.help_outline_rounded),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<PerformanceMode>(
              showSelectedIcon: false,
              segments: [
                for (final m in PerformanceMode.values)
                  ButtonSegment(value: m, label: Text(m.label)),
              ],
              selected: {s.performanceMode},
              onSelectionChanged: (v) =>
                  _apply(context, s.copyWith(performanceMode: v.first)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Text(
            'Contexto ${s.performanceMode.contextTokens} · descarrega após '
            '${_fmt(s.performanceMode.idleTimeout)} parado ou '
            '${_fmt(s.performanceMode.backgroundTimeout)} em segundo plano.',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 18, 20, 6),
          child: Text(
            'Janela de contexto',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Padrão do modo'),
                selected: custom == null,
                onSelected: (_) => _apply(
                  context,
                  s.copyWith(customContextTokens: () => null),
                ),
              ),
              for (final p in _presets)
                ChoiceChip(
                  label: Text('$p'),
                  selected: custom == p,
                  onSelected: cap != null && p > cap
                      ? null
                      : (_) => _apply(
                          context,
                          s.copyWith(customContextTokens: () => p),
                        ),
                ),
              ActionChip(
                label: Text(
                  custom != null && !_presets.contains(custom)
                      ? 'Outro: $custom'
                      : 'Outro…',
                ),
                onPressed: () => _askCustom(context, s),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Text(
            'Em uso: ${s.contextTokens} tokens'
            '${cap != null ? ' (máx. do modelo: $cap)' : ''}.',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
        ListTile(
          contentPadding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
          leading: const Icon(Icons.tune_rounded),
          title: const Text('Parâmetros de inferência'),
          onTap: () => showInferenceSettingsSheet(context),
        ),
      ],
    );
  }

  static String _fmt(Duration d) =>
      d.inSeconds < 60 ? '${d.inSeconds} s' : '${d.inMinutes} min';

  Future<void> _apply(BuildContext context, InferenceSettings next) async {
    final runtime = AppScope.of(context).runtime;
    try {
      await runtime.updateSettings(next);
    } on AiProviderException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _askCustom(BuildContext context, InferenceSettings s) async {
    final cap = s.contextCap;
    final controller = TextEditingController(
      text: s.customContextTokens?.toString() ?? '',
    );
    final value = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Janela de contexto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Tokens'),
            ),
            const SizedBox(height: 8),
            Text(
              'Mínimo ${InferenceSettings.minContextTokens}'
              '${cap != null ? ', máximo $cap' : ''}.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final v = int.tryParse(controller.text);
              if (v == null) return;
              final max = cap ?? 1 << 20;
              Navigator.pop(
                ctx,
                v.clamp(InferenceSettings.minContextTokens, max),
              );
            },
            child: const Text('Usar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || !context.mounted) return;
    await _apply(context, s.copyWith(customContextTokens: () => value));
  }

  void _explain(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Lento, Normal ou Rápido'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Define o contexto padrão e quanto tempo o modelo fica na '
                'memória sem uso. Afeta CPU, RAM, temperatura e bateria.',
                style: TextStyle(height: 1.4),
              ),
              const SizedBox(height: 12),
              for (final m in PerformanceMode.values) ...[
                Text(
                  m.label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  _detail(m),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  static String _detail(PerformanceMode m) => switch (m) {
    PerformanceMode.slow =>
      'Contexto ${m.contextTokens}. Poupa RAM e bateria; o Mestre lembra '
          'menos conversa e o modelo recarrega mais.',
    PerformanceMode.normal =>
      'Contexto ${m.contextTokens}. O meio-termo, e o padrão.',
    PerformanceMode.fast =>
      'Contexto ${m.contextTokens}. Lembra mais e quase não recarrega, mas '
          'usa mais RAM e bateria e esquenta mais.',
  };
}
