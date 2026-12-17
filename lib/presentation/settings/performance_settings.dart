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
    final s = runtime.settings;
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
            'Descarrega o modelo da memória após '
            '${_fmt(s.performanceMode.idleTimeout)} sem uso ou '
            '${_fmt(s.performanceMode.backgroundTimeout)} com o app em '
            'segundo plano. Contexto padrão do modo: '
            '${s.performanceMode.contextTokens} tokens.',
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
            '${cap != null ? ' (máximo do modelo selecionado: $cap)' : ''}. '
            'Janelas maiores deixam o Mestre lembrar de mais conversa, mas '
            'usam mais RAM e deixam o início da resposta mais lento '
            '[Inferência]. Não testei janelas acima de 2048 em aparelho.',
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
          subtitle: const Text(
            'Temperatura, Top-K, Top-P, tamanho da resposta e processador.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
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
              '${cap != null ? ', máximo $cap (limite do modelo selecionado)' : ''}.',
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
                'Este modo muda o contexto padrão (quanto da conversa o '
                'Mestre enxerga de uma vez) e por quanto tempo o modelo fica '
                'carregado na memória sem uso. Isso influencia o uso de CPU, '
                'RAM, temperatura e bateria do telefone. Você pode definir o '
                'contexto à parte, na janela de contexto.',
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
              const Text(
                '[Inferência] Os efeitos em CPU, RAM, temperatura e bateria '
                'são estimativas baseadas em como contexto e memória '
                'funcionam em geral. Não foram medidos em aparelho. O Qwen3 '
                '8B tem contexto máximo de 2048; os Gemma 4, 32768 (segundo '
                'as páginas dos modelos).',
                style: TextStyle(color: AppColors.warning, fontSize: 12),
              ),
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

  static String _detail(PerformanceMode m) {
    final base =
        'Contexto ${m.contextTokens}; descarrega após ${_fmt(m.idleTimeout)} '
        'parado / ${_fmt(m.backgroundTimeout)} em segundo plano.';
    return switch (m) {
      PerformanceMode.slow =>
        '$base Tende a usar menos RAM e a esquentar menos, e poupa bateria '
            'quando você fica um tempo parado; em compensação o Mestre '
            'enxerga menos conversa e o modelo recarrega com mais '
            'frequência.',
      PerformanceMode.normal => '$base Meio-termo, usado como padrão.',
      PerformanceMode.fast =>
        '$base O Mestre lembra de mais conversa e quase não precisa '
            'recarregar, mas ocupa mais RAM por mais tempo e tende a usar '
            'mais CPU/bateria e esquentar mais.',
    };
  }
}
