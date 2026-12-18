import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/dependencies.dart';
import '../../app/theme.dart';
import '../../application/models/model_installation_controller.dart';
import '../../core/formatting.dart';
import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/ai_model.dart';
import '../../domain/entities/device_resources.dart';
import '../../domain/entities/model_installation.dart';
import '../../domain/services/model_file_services.dart';
import '../widgets/info_row.dart';
import '../widgets/model_status.dart';
import '../widgets/motion.dart';
import '../widgets/status_dot.dart';

class ModelDetailPage extends StatefulWidget {
  const ModelDetailPage({super.key, required this.model});

  final AIModel model;

  @override
  State<ModelDetailPage> createState() => _ModelDetailPageState();
}

class _ModelDetailPageState extends State<ModelDetailPage> {
  StorageInfo? _storage;
  MemoryInfo? _memory;
  bool _checkingUpdate = false;

  AIModel get model => widget.model;

  /// A RAM informada pelo sistema fica abaixo da anunciada (reservas do
  /// kernel); 85% da recomendação evita avisar à toa em um aparelho de 8 GB.
  bool get _belowRecommendedRam {
    final min = model.minRecommendedRamGb;
    final mem = _memory;
    if (min == null || mem == null) return false;
    return mem.totalPhysicalBytes < min * 0.85 * 1000 * 1000 * 1000;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(_refreshDevice());
  }

  Future<void> _refreshDevice() async {
    final c = AppScope.of(context).installations;
    final s = await c.storageInfo();
    final m = await c.memoryInfo();
    if (!mounted) return;
    setState(() {
      _storage = s;
      _memory = m;
    });
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(model.displayName)),
      body: ListenableBuilder(
        listenable: deps.runtime,
        builder: (context, _) {
          final inst = deps.installations.installationOf(model);
          return ListView(
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: Text(
                  model.description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ),
              _StatusBlock(
                model: model,
                inst: inst,
                deps: deps,
                onAction: _refreshDevice,
              ),
              if (model.minRecommendedRamGb != null ||
                  model.comparison != null) ...[
                const SectionLabel('Sobre este modelo'),
                if (model.minRecommendedRamGb != null)
                  InfoRow(
                    label: 'RAM recomendada',
                    value: '${model.minRecommendedRamGb} GB',
                    valueColor: _belowRecommendedRam ? AppColors.warning : null,
                  ),
                if (_belowRecommendedRam)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text(
                      'RAM abaixo da recomendada: pode ficar lento ou não carregar.',
                      style: TextStyle(color: AppColors.warning, fontSize: 12),
                    ),
                  ),
                if (model.speedEstimate != null)
                  InfoRow(label: 'Velocidade', value: model.speedEstimate!),
                if (model.comparison != null)
                  InfoRow(label: 'Em comparação', value: model.comparison!),
                if (model.caveat != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                    child: Text(
                      model.caveat!,
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
              ],
              const SectionLabel('Informações'),
              InfoRow(label: 'Fabricante', value: model.vendor),
              InfoRow(
                label: 'Tamanho',
                value:
                    '${formatBytes(model.artifact.sizeBytes)} (${model.format})',
              ),
              InfoRow(
                label: 'Licença',
                value: model.license,
                onTap: () => _open(model.licenseUrl),
              ),
              InfoRow(
                label: 'Origem',
                value: model.artifact.repository,
                onTap: () => _open(model.sourcePageUrl),
              ),
              InfoRow(
                label: 'SHA-256',
                value: '${model.artifact.sha256.substring(0, 16)}…',
                onTap: () => _copy(model.artifact.sha256, 'SHA-256 copiado'),
              ),
              const SectionLabel('Este aparelho'),
              InfoRow(
                label: 'Espaço livre',
                value: _storage == null
                    ? 'Indisponível'
                    : '${formatBytes(_storage!.freeBytes)} (precisa de ≈ ${formatBytes(model.estimatedRequiredBytes)})',
                valueColor:
                    _storage != null &&
                        _storage!.freeBytes < model.estimatedRequiredBytes &&
                        !inst.isInstalled
                    ? AppColors.warning
                    : null,
              ),
              InfoRow(
                label: 'RAM física',
                value: _memory == null
                    ? 'Indisponível'
                    : formatBytes(_memory!.totalPhysicalBytes),
              ),
              if (inst.isInstalled) ...[
                const SectionLabel('Manutenção'),
                ListTile(
                  leading: const Icon(Icons.update_rounded),
                  title: const Text('Verificar atualização'),
                  subtitle: Text(
                    inst.updateAvailable
                        ? 'A origem publica um arquivo diferente.'
                        : 'Compara com o arquivo publicado na origem.',
                    style: TextStyle(
                      color: inst.updateAvailable
                          ? AppColors.warning
                          : AppColors.textSecondary,
                    ),
                  ),
                  trailing: _checkingUpdate
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                  onTap: _checkingUpdate
                      ? null
                      : () => _checkUpdate(deps.installations),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.danger,
                  ),
                  title: const Text(
                    'Remover modelo',
                    style: TextStyle(color: AppColors.danger),
                  ),
                  subtitle: const Text(
                    'Libera espaço. As conversas são mantidas.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  onTap: () => _confirmRemove(deps),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _checkUpdate(ModelInstallationController c) async {
    setState(() => _checkingUpdate = true);
    final r = await c.checkForUpdate(model);
    if (!mounted) return;
    setState(() => _checkingUpdate = false);
    final msg = switch (r) {
      UpdateCheckResult.upToDate =>
        'O modelo instalado é o mesmo publicado na origem.',
      UpdateCheckResult.updateAvailable =>
        'A origem publica um arquivo diferente do instalado.',
      UpdateCheckResult.unknown => 'Não foi possível verificar agora (sem internet ou origem indisponível).',
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _confirmRemove(AppDependencies deps) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remover ${model.displayName}?'),
        content: Text(
          'O arquivo de ${formatBytes(model.artifact.sizeBytes)} será apagado. '
          'Suas conversas continuam salvas, mas você precisará baixar o modelo '
          'de novo para usá-lo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await deps.installations.remove(model);
      await _refreshDevice();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Não foi possível remover: $e')));
    }
  }

  Future<void> _open(String url) async {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) await _copy(url, 'Link copiado');
  }

  Future<void> _copy(String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Estado atual + ações disponíveis para esse estado.
class _StatusBlock extends StatelessWidget {
  const _StatusBlock({
    required this.model,
    required this.inst,
    required this.deps,
    required this.onAction,
  });

  final AIModel model;
  final ModelInstallation inst;
  final AppDependencies deps;
  final Future<void> Function() onAction;

  @override
  Widget build(BuildContext context) {
    final c = deps.installations;
    final speed = c.downloadSpeedOf(model);
    final s = inst.status;
    final runtime = deps.runtime;
    final selected = runtime.selectedModel?.id == model.id;

    final children = <Widget>[
      Row(
        children: [
          StatusDot(color: installColor(s), size: 10),
          const SizedBox(width: 10),
          Text(s.label, style: const TextStyle(fontWeight: FontWeight.w600)),
          if (inst.isInstalled && selected) ...[
            const Text(
              '  ·  ',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            Flexible(
              child: Text(
                runtimeLabel(runtime.state),
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
        ],
      ),
    ];

    if (s == InstallStatus.downloading ||
        s == InstallStatus.queued ||
        s == InstallStatus.paused ||
        (s == InstallStatus.error && inst.downloadedBytes > 0)) {
      final fraction = inst.downloadFraction;
      final remaining = inst.totalBytes - inst.downloadedBytes;
      final eta = speed != null && speed > 0
          ? Duration(seconds: (remaining / speed).round())
          : null;
      children.addAll([
        const SizedBox(height: 12),
        _AnimatedBar(value: s == InstallStatus.queued ? null : fraction),
        const SizedBox(height: 8),
        Text(
          [
            '${formatBytes(inst.downloadedBytes)} de ${formatBytes(inst.totalBytes)}',
            if (fraction != null)
              '${(fraction * 100).toStringAsFixed(1).replaceAll('.', ',')}%',
            if (s == InstallStatus.downloading && speed != null)
              '${formatBytes(speed.round())}/s',
            if (s == InstallStatus.downloading && eta != null)
              'faltam ${formatDuration(eta)}',
          ].join(' · '),
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      ]);
    }
    if (s == InstallStatus.verifying) {
      children.addAll([
        const SizedBox(height: 12),
        _AnimatedBar(value: inst.verifyProgress),
        const SizedBox(height: 8),
        const Text(
          'Conferindo o SHA-256 do arquivo. Isso pode levar alguns minutos.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      ]);
    }
    if (s == InstallStatus.installing) {
      children.addAll(const [SizedBox(height: 12), _AnimatedBar(value: null)]);
    }
    if (inst.errorMessage != null) {
      children.addAll([
        const SizedBox(height: 10),
        Text(
          inst.errorMessage!,
          style: const TextStyle(color: AppColors.danger),
        ),
      ]);
    }

    // Ações
    final actions = <Widget>[];
    switch (s) {
      case InstallStatus.notInstalled:
      case InstallStatus.error when inst.downloadedBytes == 0:
        actions.add(
          FilledButton.icon(
            onPressed: () => _confirmDownload(context),
            icon: const Icon(Icons.download_rounded),
            label: Text(
              s == InstallStatus.error ? 'Tentar novamente' : 'Baixar modelo',
            ),
          ),
        );
      case InstallStatus.paused:
      case InstallStatus.error:
        actions.addAll([
          FilledButton.icon(
            onPressed: () => _confirmDownload(context),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Retomar'),
          ),
          OutlinedButton(
            onPressed: () => _discard(context),
            child: const Text('Descartar'),
          ),
        ]);
      case InstallStatus.queued:
      case InstallStatus.downloading:
        actions.addAll([
          FilledButton.icon(
            onPressed: () => c.pause(model),
            icon: const Icon(Icons.pause_rounded),
            label: const Text('Pausar'),
          ),
          OutlinedButton(
            onPressed: () => _discard(context),
            child: const Text('Cancelar'),
          ),
        ]);
      case InstallStatus.verifying:
      case InstallStatus.installing:
        break;
      case InstallStatus.installed:
        if (!model.isText) {
          final images = AppScope.of(context).images;
          children.addAll([
            const SizedBox(height: 8),
            ListenableBuilder(
              listenable: images,
              builder: (context, _) => SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Gerar imagens'),
                subtitle: const Text('Desligar não apaga o modelo.'),
                value: images.enabled,
                onChanged: images.setEnabled,
              ),
            ),
          ]);
        } else if (!selected) {
          actions.add(
            FilledButton(
              onPressed: () => runtime.selectModel(model),
              child: const Text('Usar este modelo'),
            ),
          );
        } else {
          final st = runtime.state.status;
          final busy =
              st == RuntimeStatus.loading ||
              st == RuntimeStatus.unloading ||
              st == RuntimeStatus.generating;
          actions.add(
            FilledButton.icon(
              onPressed: busy
                  ? null
                  : () async {
                      try {
                        runtime.state.isReady
                            ? await runtime.unload()
                            : await runtime.ensureLoaded();
                      } on AiProviderException catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(e.message)));
                        }
                      }
                    },
              icon: Icon(
                runtime.state.isReady
                    ? Icons.eject_rounded
                    : Icons.bolt_rounded,
              ),
              label: Text(
                runtime.state.isReady
                    ? 'Descarregar da memória'
                    : 'Carregar na memória',
              ),
            ),
          );
          if (runtime.state.loadDuration != null && runtime.state.isReady) {
            children.addAll([
              const SizedBox(height: 8),
              Text(
                'Carregado em ${formatDuration(runtime.state.loadDuration!)}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ]);
          }
          if (runtime.state.status == RuntimeStatus.error &&
              runtime.state.errorMessage != null) {
            children.addAll([
              const SizedBox(height: 8),
              Text(
                runtime.state.errorMessage!,
                style: const TextStyle(color: AppColors.danger),
              ),
            ]);
          }
        }
    }
    if (actions.isNotEmpty) {
      children.addAll([
        const SizedBox(height: 16),
        Wrap(spacing: 12, runSpacing: 8, children: actions),
      ]);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Future<void> _confirmDownload(BuildContext context) async {
    final c = deps.installations;
    final pre = await c.preflight(model);
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => _DownloadConfirmDialog(pre: pre),
    );
    if (ok != true) return;
    unawaited(c.startInstall(model).then((_) => onAction()));
  }

  Future<void> _discard(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Descartar download?'),
        content: const Text('O que já foi baixado será apagado.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Voltar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await deps.installations.cancelAndDiscard(model);
      await onAction();
    }
  }
}

class _DownloadConfirmDialog extends StatelessWidget {
  const _DownloadConfirmDialog({required this.pre});

  final DownloadPreflight pre;

  @override
  Widget build(BuildContext context) {
    final m = pre.model;
    final resuming = pre.remainingBytes < m.artifact.sizeBytes;
    final minRam = m.minRecommendedRamGb;
    final lowRam =
        minRam != null &&
        pre.memory != null &&
        pre.memory!.totalPhysicalBytes < minRam * 0.85 * 1000 * 1000 * 1000;
    return AlertDialog(
      title: Text(resuming ? 'Retomar download?' : 'Baixar ${m.displayName}?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              resuming
                  ? 'Faltam ${formatBytes(pre.remainingBytes)} de ${formatBytes(m.artifact.sizeBytes)}.'
                  : 'Serão baixados ${formatBytes(m.artifact.sizeBytes)} de:',
            ),
            if (!resuming) ...[
              const SizedBox(height: 6),
              Text(
                m.sourcePageUrl,
                style: const TextStyle(color: AppColors.accent, fontSize: 13),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              pre.storageKnown
                  ? 'Espaço livre: ${formatBytes(pre.storage!.freeBytes)} · necessário: ≈ ${formatBytes(pre.requiredFreeBytes)}'
                  : 'Não foi possível consultar o espaço livre do aparelho.',
              style: TextStyle(
                color: pre.hasEnoughStorage
                    ? AppColors.textSecondary
                    : AppColors.danger,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Prefira Wi-Fi. O download continua em segundo plano.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            if (lowRam) ...[
              const SizedBox(height: 8),
              Text(
                'RAM do aparelho: ${formatBytes(pre.memory!.totalPhysicalBytes)}; recomendada: $minRam GB. Pode ficar lento.',
                style: const TextStyle(color: AppColors.warning, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: pre.hasEnoughStorage
              ? () => Navigator.pop(context, true)
              : null,
          child: Text(resuming ? 'Retomar' : 'Baixar'),
        ),
      ],
    );
  }
}

class _AnimatedBar extends StatelessWidget {
  const _AnimatedBar({required this.value});

  final double? value;

  @override
  Widget build(BuildContext context) {
    ClipRRect bar(double? v) => ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(value: v, minHeight: 6),
    );
    if (value == null) return bar(null);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: Motion.short(context),
      builder: (context, v, _) => bar(v),
    );
  }
}
