import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../app/theme.dart';
import '../../core/formatting.dart';
import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/ai_model.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/entities/model_installation.dart';
import '../../infrastructure/catalog/model_catalog.dart';
import '../chat/chat_page.dart';
import '../models/model_detail_page.dart';
import '../models/models_page.dart';
import '../settings/settings_page.dart';
import '../widgets/model_status.dart';
import '../widgets/status_dot.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: deps.runtime,
          builder: (context, _) {
            final hasModel = deps.runtime.hasInstalledModel;
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _Header(
                    onModels: () => _openModels(context),
                    onSettings: () => _openSettings(context),
                  ),
                ),
                SliverToBoxAdapter(child: _ModelSection(deps: deps)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                    child: FilledButton.icon(
                      onPressed: hasModel
                          ? () => _openChat(context, null)
                          : null,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Nova aventura'),
                    ),
                  ),
                ),
                if (!hasModel)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        'Instale o modelo para começar uma aventura.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                _RecentSessions(deps: deps),
              ],
            );
          },
        ),
      ),
    );
  }

  static void _openSettings(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const SettingsPage()));

  static void _openModels(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const ModelsPage()));

  static void _openChat(BuildContext context, String? sessionId) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ChatPage(sessionId: sessionId)),
      );
}

class _Header extends StatelessWidget {
  const _Header({required this.onModels, required this.onSettings});

  final VoidCallback onModels;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 8, 8),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.playerBubble,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Oráculo',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Text(
                  'RPG solo com IA no seu aparelho',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Modelos de IA',
            onPressed: onModels,
            icon: const Icon(Icons.memory_rounded),
          ),
          IconButton(
            tooltip: 'Configurações',
            onPressed: onSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
    );
  }
}

/// Estado do modelo: vazio explicativo, download em andamento ou instalado.
class _ModelSection extends StatelessWidget {
  const _ModelSection({required this.deps});

  final AppDependencies deps;

  @override
  Widget build(BuildContext context) {
    final model = deps.runtime.selectedModel;
    if (model != null) return _InstalledModel(deps: deps, model: model);

    // Sem modelo instalado: mostra um download em curso, se houver.
    const recommended = ModelCatalog.gemma4E4b;
    final inst = deps.installations.installationOf(recommended);
    if (inst.status != InstallStatus.notInstalled) {
      return _InstallInProgress(model: recommended, inst: inst);
    }
    return const _EmptyModelState(model: recommended);
  }
}

class _EmptyModelState extends StatelessWidget {
  const _EmptyModelState({required this.model});

  final AIModel model;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.download_for_offline_outlined,
            size: 36,
            color: AppColors.accent,
          ),
          const SizedBox(height: 12),
          Text(
            'O Mestre precisa de um modelo de IA',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            'O ${model.displayName} roda inteiramente no seu aparelho: depois de '
            'instalado, as aventuras funcionam sem internet. O download tem '
            'cerca de ${formatBytes(model.artifact.sizeBytes)} e só começa '
            'quando você confirmar.',
            style: const TextStyle(
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ModelDetailPage(model: model),
              ),
            ),
            icon: const Icon(Icons.memory_rounded),
            label: const Text('Ver e instalar o modelo'),
          ),
        ],
      ),
    );
  }
}

class _InstallInProgress extends StatelessWidget {
  const _InstallInProgress({required this.model, required this.inst});

  final AIModel model;
  final ModelInstallation inst;

  @override
  Widget build(BuildContext context) {
    final fraction = inst.status == InstallStatus.verifying
        ? inst.verifyProgress
        : inst.downloadFraction;
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ModelDetailPage(model: model)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusDot(color: installColor(inst.status)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    model.displayName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  inst.status.label,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: inst.status == InstallStatus.installing
                    ? null
                    : fraction,
                minHeight: 4,
              ),
            ),
            if (inst.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                inst.errorMessage!,
                style: const TextStyle(color: AppColors.danger, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InstalledModel extends StatefulWidget {
  const _InstalledModel({required this.deps, required this.model});

  final AppDependencies deps;
  final AIModel model;

  @override
  State<_InstalledModel> createState() => _InstalledModelState();
}

class _InstalledModelState extends State<_InstalledModel> {
  int? _usedBytes;
  int? _freeBytes;

  @override
  void initState() {
    super.initState();
    unawaited(_loadStorage());
  }

  Future<void> _loadStorage() async {
    final used = await widget.deps.installations.usedBytesOf(widget.model);
    final storage = await widget.deps.installations.storageInfo();
    if (!mounted) return;
    setState(() {
      _usedBytes = used;
      _freeBytes = storage?.freeBytes;
    });
  }

  Future<void> _toggleLoad() async {
    final runtime = widget.deps.runtime;
    try {
      if (runtime.state.isReady) {
        await runtime.unload();
      } else {
        await runtime.ensureLoaded();
      }
    } on AiProviderException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.deps.runtime.state;
    final busy =
        state.status == RuntimeStatus.loading ||
        state.status == RuntimeStatus.unloading ||
        state.status == RuntimeStatus.generating;
    final storage = [
      if (_usedBytes != null) '${formatBytes(_usedBytes!)} em uso',
      if (_freeBytes != null) '${formatBytes(_freeBytes!)} livres',
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ModelDetailPage(model: widget.model),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  StatusDot(color: runtimeColor(state), size: 10),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.model.displayName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Instalado · ${runtimeLabel(state)}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        if (storage.isNotEmpty)
                          Text(
                            storage,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: busy ? null : _toggleLoad,
                    child: Text(state.isReady ? 'Descarregar' : 'Carregar'),
                  ),
                ],
              ),
            ),
          ),
          if (state.status == RuntimeStatus.loading)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: LinearProgressIndicator(minHeight: 2),
            ),
          if (state.status == RuntimeStatus.error && state.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                state.errorMessage!,
                style: const TextStyle(color: AppColors.danger, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecentSessions extends StatefulWidget {
  const _RecentSessions({required this.deps});

  final AppDependencies deps;

  @override
  State<_RecentSessions> createState() => _RecentSessionsState();
}

class _RecentSessionsState extends State<_RecentSessions> {
  late final Stream<List<ChatSession>> _sessions = widget.deps.chatRepository
      .watchSessions();

  AppDependencies get deps => widget.deps;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ChatSession>>(
      stream: _sessions,
      builder: (context, snap) {
        final sessions = snap.data ?? const <ChatSession>[];
        if (sessions.isEmpty) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 32, 20, 24),
              child: Text(
                'Suas aventuras aparecerão aqui.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          );
        }
        return SliverList.separated(
          itemCount: sessions.length + 1,
          separatorBuilder: (_, i) => i == 0
              ? const SizedBox.shrink()
              : const Divider(indent: 20, endIndent: 20),
          itemBuilder: (context, i) {
            if (i == 0) {
              return const Padding(
                padding: EdgeInsets.fromLTRB(20, 28, 20, 4),
                child: Text(
                  'AVENTURAS RECENTES',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }
            final s = sessions[i - 1];
            return ListTile(
              title: Text(
                s.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                s.lastMessagePreview?.replaceAll('\n', ' ') ?? 'Sem mensagens',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              trailing: Text(
                formatRelativeDate(s.updatedAt),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              onTap: () => HomePage._openChat(context, s.id),
              onLongPress: () => _confirmDelete(context, s),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, ChatSession s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir aventura?'),
        content: Text(
          '“${s.title}” e todas as mensagens serão apagadas deste aparelho.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (ok == true) await deps.chatRepository.deleteSession(s.id);
  }
}
