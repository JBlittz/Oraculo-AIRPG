import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../app/theme.dart';
import '../../application/chat/chat_controller.dart';
import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/inference_settings.dart';

/// Com `chat`, a folha também mostra as opções desta mesa (modo direto).
Future<void> showInferenceSettingsSheet(
  BuildContext context, {
  ChatController? chat,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _InferenceSettingsSheet(chat: chat),
  );
}

/// Exibe apenas os parâmetros que o runtime ativo declara suportar.
class _InferenceSettingsSheet extends StatefulWidget {
  const _InferenceSettingsSheet({this.chat});

  final ChatController? chat;

  @override
  State<_InferenceSettingsSheet> createState() =>
      _InferenceSettingsSheetState();
}

class _InferenceSettingsSheetState extends State<_InferenceSettingsSheet> {
  late InferenceSettings _s;
  bool _saving = false;
  bool _init = false;

  static const _outputOptions = [256, 512, 768, 1024, 2048];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _s = AppScope.of(context).runtime.settings;
    _init = true;
  }

  @override
  Widget build(BuildContext context) {
    final runtime = AppScope.of(context).runtime;
    final caps = runtime.capabilities;
    if (caps == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Nenhum modelo instalado.'),
      );
    }
    final needsReload =
        runtime.state.isReady && _s.requiresReloadComparedTo(runtime.settings);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Configurações de inferência',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (widget.chat != null && widget.chat!.sessionId != null)
              ListenableBuilder(
                listenable: widget.chat!,
                builder: (context, _) => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Modo direto'),
                  subtitle: const Text(
                    'Só nesta mesa. Ligado: o Mestre escreve menos por '
                    'parágrafo e devolve a vez a você com mais frequência. '
                    'Desligado: narração normal.',
                  ),
                  value: widget.chat!.session?.directMode ?? false,
                  onChanged: widget.chat!.isBusy
                      ? null
                      : (v) => widget.chat!.setDirectMode(v),
                ),
              ),
            const SizedBox(height: 4),
            const Text(
              'Valores "padrão" usam a configuração que acompanha o arquivo do modelo.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            if (caps.temperature)
              _OptionalSlider(
                label: 'Temperatura',
                hint: 'Mais alta = narrativa mais criativa e menos previsível.',
                value: _s.temperature,
                fallback: 0.9,
                min: 0,
                max: 1.5,
                divisions: 30,
                format: (v) => v.toStringAsFixed(2),
                onChanged: (v) =>
                    setState(() => _s = _s.copyWith(temperature: () => v)),
              ),
            if (caps.topK)
              _OptionalSlider(
                label: 'Top-K',
                value: _s.topK?.toDouble(),
                fallback: 40,
                min: 1,
                max: 100,
                divisions: 99,
                format: (v) => v.round().toString(),
                onChanged: (v) =>
                    setState(() => _s = _s.copyWith(topK: () => v?.round())),
              ),
            if (caps.topP)
              _OptionalSlider(
                label: 'Top-P',
                value: _s.topP,
                fallback: 0.95,
                min: 0.1,
                max: 1,
                divisions: 18,
                format: (v) => v.toStringAsFixed(2),
                onChanged: (v) =>
                    setState(() => _s = _s.copyWith(topP: () => v)),
              ),
            if (caps.maxOutputTokens) ...[
              const _Label('Limite de tokens por resposta'),
              _Choice<int>(
                options: _outputOptions,
                value: _s.maxOutputTokens,
                label: (v) => '$v',
                onChanged: (v) =>
                    setState(() => _s = _s.copyWith(maxOutputTokens: v)),
              ),
            ],
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                'A janela de contexto fica em Modelos de IA → Desempenho e contexto.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
            if (caps.backends.length > 1) ...[
              const _Label('Processador'),
              _Choice<BackendPreference>(
                options: caps.backends,
                value: _s.backend,
                label: (v) => v.label,
                onChanged: (v) => setState(() => _s = _s.copyWith(backend: v)),
              ),
            ],
            if (runtime.state.isReady) ...[
              const SizedBox(height: 16),
              Text(
                'Em uso agora: ${runtime.state.activeBackend?.toUpperCase() ?? 'desconhecido'}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
            if (needsReload)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Salvar vai recarregar o modelo.',
                  style: TextStyle(color: AppColors.warning, fontSize: 13),
                ),
              ),
            const SizedBox(height: 20),
            Row(
              children: [
                TextButton(
                  onPressed: _saving
                      ? null
                      : () => setState(
                          () => _s = InferenceSettings(
                            performanceMode: _s.performanceMode,
                            contextCap: _s.contextCap,
                          ),
                        ),
                  child: const Text('Restaurar padrões'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed:
                      _saving ||
                          runtime.state.status == RuntimeStatus.generating
                      ? null
                      : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Salvar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final runtime = AppScope.of(context).runtime;
    try {
      await runtime.updateSettings(_s);
      if (mounted) Navigator.pop(context);
    } on AiProviderException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
  );
}

class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.options,
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final List<T> options;
  final T value;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final o in options)
        ChoiceChip(
          label: Text(label(o)),
          selected: o == value,
          onSelected: (_) => onChanged(o),
        ),
    ],
  );
}

/// Controle deslizante com opção "padrão do modelo" (valor nulo).
class _OptionalSlider extends StatelessWidget {
  const _OptionalSlider({
    required this.label,
    required this.value,
    required this.fallback,
    required this.min,
    required this.max,
    required this.divisions,
    required this.format,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final String? hint;
  final double? value;
  final double fallback;
  final double min;
  final double max;
  final int divisions;
  final String Function(double) format;
  final ValueChanged<double?> onChanged;

  @override
  Widget build(BuildContext context) {
    final custom = value != null;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                custom ? format(value!) : 'padrão',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(width: 8),
              Switch(
                value: custom,
                onChanged: (on) => onChanged(on ? fallback : null),
              ),
            ],
          ),
          if (hint != null)
            Text(
              hint!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          if (custom)
            Slider(
              value: value!.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              label: format(value!),
              onChanged: onChanged,
            ),
        ],
      ),
    );
  }
}
