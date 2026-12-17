import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../app/theme.dart';
import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/inference_settings.dart';
import '../widgets/info_row.dart';
import 'inference_settings_sheet.dart';

/// Configurações gerais do app.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final runtime = AppScope.of(context).runtime;
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListenableBuilder(
        listenable: runtime,
        builder: (context, _) {
          final mode = runtime.settings.performanceMode;
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              const SectionLabel('Uso de recursos do aparelho'),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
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
                    selected: {mode},
                    onSelectionChanged: (v) => _change(context, v.first),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                child: Text(
                  _summary(mode),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
              const SectionLabel('Mestre'),
              ListTile(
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
        },
      ),
    );
  }

  static String _summary(PerformanceMode m) =>
      'Contexto de ${m.contextTokens} tokens; o modelo é descarregado da '
      'memória após ${_fmt(m.idleTimeout)} sem uso ou ${_fmt(m.backgroundTimeout)} '
      'com o app em segundo plano.';

  static String _fmt(Duration d) =>
      d.inSeconds < 60 ? '${d.inSeconds} s' : '${d.inMinutes} min';

  Future<void> _change(BuildContext context, PerformanceMode next) async {
    final runtime = AppScope.of(context).runtime;
    try {
      await runtime.updateSettings(
        runtime.settings.copyWith(performanceMode: next),
      );
    } on AiProviderException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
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
                'Este modo muda duas coisas no app: o tamanho da janela de '
                'contexto (quanto da conversa o Mestre enxerga de uma vez) e '
                'por quanto tempo o modelo fica carregado na memória sem uso. '
                'Isso influencia o uso de CPU, RAM, temperatura e bateria do '
                'telefone.',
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
                'são estimativas baseadas em como o contexto e a memória '
                'funcionam em geral. Não foram medidos em aparelho. O modelo '
                'Qwen3 8B tem contexto máximo de 2048 e ignora valores '
                'maiores.',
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

  static String _detail(PerformanceMode m) => switch (m) {
    PerformanceMode.slow =>
      '${_summary(m)} Tende a usar menos RAM e a esquentar menos, e '
          'poupa bateria quando você fica um tempo parado; em compensação a '
          'memória do Mestre é menor e o modelo precisa recarregar com mais '
          'frequência.',
    PerformanceMode.normal => '${_summary(m)} Meio-termo, usado como padrão.',
    PerformanceMode.fast =>
      '${_summary(m)} O Mestre lembra de mais conversa e quase não '
          'precisa recarregar, mas ocupa mais RAM por mais tempo e '
          'tende a usar mais CPU/bateria e esquentar mais. 8192 ainda não '
          'foi testado no aparelho de referência.',
  };
}
