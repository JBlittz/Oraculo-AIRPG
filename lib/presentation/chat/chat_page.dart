import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../app/theme.dart';
import '../../application/chat/chat_controller.dart';
import '../../application/images/image_service.dart';
import '../../application/runtime/model_runtime_controller.dart';
import '../../core/formatting.dart';
import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/campaign_image.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_session.dart';
import '../models/model_detail_page.dart';
import '../rpg/character_sheet_page.dart';
import '../settings/inference_settings_sheet.dart';
import 'campaign_background.dart';
import 'campaign_sheet.dart';
import 'context_ring.dart';
import 'image_viewer.dart';
import 'roll_card.dart';
import '../widgets/model_status.dart';
import '../widgets/motion.dart';
import '../widgets/status_dot.dart';
import '../widgets/typing_indicator.dart';
import '../../infrastructure/catalog/model_catalog.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, this.sessionId});

  /// Nulo para uma nova conversa (criada no primeiro envio).
  final String? sessionId;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with WidgetsBindingObserver {
  late final ChatController _chat;
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _focus = FocusNode();
  bool _showJump = false;

  /// Mensagens já exibidas (não animam de novo ao reconstruir).
  final Set<String> _seen = {};
  bool _initialLoadDone = false;

  /// Rascunho: salvo a cada segundo se mudou, e ao sair da tela ou do app.
  Timer? _draftTimer;
  String _savedDraft = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialLoadDone) return;
    final deps = AppScope.of(context);
    _chat = ChatController(
      repository: deps.chatRepository,
      runtime: deps.runtime,
      images: deps.images,
      sessionId: widget.sessionId,
    )..askImagePermission = _askImagePermission;
    _initialLoadDone = true;
    unawaited(_start());
    _scroll.addListener(_onScroll);
    _draftTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => unawaited(_saveDraft()),
    );
  }

  Future<void> _start() async {
    await _chat.load();
    _seen.addAll(_chat.messages.map((m) => m.id));
    final draft = await _chat.loadDraft();
    if (mounted && _input.text.isEmpty && draft.isNotEmpty) {
      _input.text = draft;
      _savedDraft = draft;
    }
    if (mounted && (_chat.session?.isRpg ?? false) && _chat.messages.isEmpty) {
      await _chat.begin();
    }
  }

  Future<void> _saveDraft() async {
    final text = _input.text;
    if (text == _savedDraft) return;
    _savedDraft = text;
    await _chat.saveDraft(text);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(_saveDraft());
  }

  Future<bool> _askImagePermission(ImageKind kind) async {
    if (!mounted) return false;
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Gerar imagem?'),
        content: Text('O Mestre quer mostrar: ${kind.label}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Agora não'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Gerar'),
          ),
        ],
      ),
    );
    return ok == true;
  }

  void _onScroll() {
    final pos = _scroll.position;
    final show = pos.pixels > 400;
    if (show != _showJump) setState(() => _showJump = show);
    if (pos.pixels >= pos.maxScrollExtent - 200) unawaited(_chat.loadOlder());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _draftTimer?.cancel();
    unawaited(_saveDraft());
    _chat.dispose();
    _input.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text;
    if (text.trim().isEmpty || _chat.isBusy) return;
    _input.clear();
    _jumpToBottom();
    final accepted = await _chat.send(text);
    if (!accepted && _input.text.isEmpty) _input.text = text;
    if (accepted) _savedDraft = '';
  }

  void _jumpToBottom() {
    if (!_scroll.hasClients) return;
    if (Motion.reduced(context)) {
      _scroll.jumpTo(0);
    } else {
      unawaited(
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([_chat, deps.runtime, deps.images]),
      builder: (context, _) {
        final runtime = deps.runtime;
        final hasModel = runtime.hasInstalledModel;
        final session = _chat.session;
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: PopupMenuButton<String>(
              tooltip: 'Opções da aventura',
              onSelected: _onMenu,
              itemBuilder: (_) => _menuItems(session),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(child: _titleBlock(session, runtime, hasModel)),
                    const Icon(Icons.arrow_drop_down_rounded),
                  ],
                ),
              ),
            ),
            actions: [
              if (session?.isRpg ?? false)
                IconButton(
                  tooltip: 'Ficha do personagem',
                  onPressed: _openSheet,
                  icon: const Icon(Icons.person_outline_rounded),
                ),
              ContextRing(
                usage: _chat.contextUsage,
                onPressed: () => showCampaignSheet(
                  context,
                  chat: _chat,
                  images: deps.images,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: CampaignBackground(
            spec: session?.background,
            child: Column(
              children: [
                if (!hasModel) const _NoModelBanner(),
                if (_chat.phase == ChatPhase.loadingModel ||
                    runtime.state.status == RuntimeStatus.loading)
                  const _InfoBanner(
                    icon: Icons.hourglass_top_rounded,
                    text: 'Carregando o modelo…',
                    progress: true,
                  ),
                if (_chat.backgroundLoading)
                  const _InfoBanner(
                    icon: Icons.palette_outlined,
                    text: 'Atualizando o fundo…',
                    progress: true,
                  ),
                if (_chat.error != null)
                  _InfoBanner(
                    icon: Icons.error_outline_rounded,
                    text: _chat.error!,
                    color: AppColors.danger,
                    onClose: _chat.clearError,
                  ),
                Expanded(
                  child: Stack(
                    children: [
                      _buildList(deps),
                      Positioned(
                        right: 16,
                        bottom: 12,
                        child: AnimatedScale(
                          scale: _showJump ? 1 : 0,
                          duration: Motion.short(context),
                          child: FloatingActionButton.small(
                            heroTag: null,
                            backgroundColor: AppColors.surface,
                            foregroundColor: AppColors.textPrimary,
                            onPressed: _jumpToBottom,
                            tooltip: 'Ir para o fim',
                            child: const Icon(Icons.arrow_downward_rounded),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _Composer(
                  controller: _input,
                  focusNode: _focus,
                  enabled: hasModel && _chat.phase != ChatPhase.loadingModel,
                  canSend: !_chat.isBusy,
                  generating:
                      _chat.phase == ChatPhase.generating ||
                      _chat.phase == ChatPhase.generatingImage,
                  onSend: _send,
                  onStop: _chat.stop,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _titleBlock(
    ChatSession? session,
    ModelRuntimeController runtime,
    bool hasModel,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          session?.title ?? 'Nova aventura',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        Row(
          children: [
            StatusDot(
              color: hasModel ? runtimeColor(runtime.state) : AppColors.danger,
              size: 7,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                hasModel
                    ? '${runtime.selectedModel!.displayName} · ${runtimeLabel(runtime.state)}'
                    : 'Nenhum modelo instalado',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<PopupMenuEntry<String>> _menuItems(ChatSession? session) {
    final saved = _chat.sessionId != null;
    final idle = !_chat.isBusy;
    return [
      if (session?.isRpg ?? false)
        const PopupMenuItem(value: 'sheet', child: Text('Ficha')),
      PopupMenuItem(
        value: 'rename',
        enabled: saved && idle,
        child: const Text('Renomear'),
      ),
      PopupMenuItem(
        value: 'color',
        enabled: saved && idle,
        child: const Text('Mudar cor'),
      ),
      PopupMenuItem(
        value: 'lock',
        enabled: saved,
        child: Text(
          (session?.backgroundLocked ?? false) ? 'Destravar cor' : 'Travar cor',
        ),
      ),
      PopupMenuItem(
        value: 'params',
        enabled: AppScope.of(context).runtime.hasInstalledModel,
        child: const Text('Parâmetros de inferência'),
      ),
      PopupMenuItem(
        value: 'delete',
        enabled: saved && idle,
        child: const Text('Excluir conversa'),
      ),
    ];
  }

  void _openSheet() {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CharacterSheetPage(chat: _chat),
        ),
      ),
    );
  }

  void _onMenu(String value) {
    switch (value) {
      case 'sheet':
        _openSheet();
      case 'rename':
        unawaited(_rename());
      case 'color':
        unawaited(_changeColor());
      case 'lock':
        unawaited(_chat.toggleBackgroundLock());
      case 'params':
        unawaited(showInferenceSettingsSheet(context, chat: _chat));
      case 'delete':
        unawaited(_delete());
    }
  }

  Widget _buildList(AppDependencies deps) {
    final messages = [
      for (final m in _chat.messages)
        if (m.role.visible) m,
    ];
    final generating = _chat.phase == ChatPhase.generating;
    final imaging = _chat.phase == ChatPhase.generatingImage;
    final extra = generating || imaging ? 1 : 0;
    if (messages.isEmpty && extra == 0) {
      if (_chat.loadingHistory) {
        return const Center(child: CircularProgressIndicator());
      }
      return const _EmptyChat();
    }
    final older = _chat.hasOlder ? 1 : 0;
    return ListView.builder(
      controller: _scroll,
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      itemCount: messages.length + extra + older,
      itemBuilder: (context, i) {
        if (generating && i == 0) {
          return ValueListenableBuilder<String>(
            valueListenable: _chat.streamingText,
            builder: (context, text, _) => _MessageBubble.streaming(text: text),
          );
        }
        if (imaging && i == 0) {
          return _ImagePlaceholder(
            kind: _chat.pendingImage,
            progress: deps.images.progress,
          );
        }
        final idx = messages.length - 1 - (i - extra);
        if (idx < 0) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        final m = messages[idx];
        final isNew = _seen.add(m.id);
        final Widget child = switch (m.role) {
          MessageRole.image => _ImageBubble(
            image: _chat.imageOf(m),
            service: deps.images,
            chat: _chat,
          ),
          MessageRole.event => _EventCard(text: m.content),
          MessageRole.roll => RollCard(
            key: ValueKey('roll-${m.id}'),
            operation: m.content,
            onRoll: () async {
              await _chat.rollPending(m.id);
            },
          ),
          _ => _MessageBubble(message: m),
        };
        return FadeSlideIn(key: ValueKey(m.id), animate: isNew, child: child);
      },
    );
  }

  Future<void> _rename() async {
    final controller = TextEditingController(text: _chat.session?.title);
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Renomear aventura'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 80,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (title != null) await _chat.rename(title);
  }

  Future<void> _changeColor() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mudar cor'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 120,
          decoration: const InputDecoration(
            hintText: 'Ex.: floresta sombria, noite de tempestade',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Mudar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.trim().isEmpty) return;
    await _chat.requestBackground(text);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir conversa?'),
        content: const Text(
          'Mensagens e imagens desta aventura serão apagadas do aparelho.',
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
    if (ok != true) return;
    await _chat.deleteSession();
    if (mounted) Navigator.of(context).pop();
  }
}

class _ImageBubble extends StatelessWidget {
  const _ImageBubble({
    required this.image,
    required this.service,
    required this.chat,
  });

  final CampaignImage? image;
  final ImageService service;
  final ChatController chat;

  @override
  Widget build(BuildContext context) {
    final img = image;
    final width = MediaQuery.sizeOf(context).width * 0.78;
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: SizedBox(
          width: width,
          height: width,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: img == null
                ? const ColoredBox(
                    color: AppColors.surface,
                    child: Center(
                      child: Icon(
                        Icons.hide_image_outlined,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                : InkWell(
                    onTap: () => showImageViewer(
                      context,
                      image: img,
                      service: service,
                      chat: chat,
                    ),
                    child: CampaignImageView(image: img, service: service),
                  ),
          ),
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.kind, required this.progress});

  final ImageKind? kind;
  final ValueListenable<double?> progress;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width * 0.78;
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Container(
          width: width,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.masterBubble,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Gerando imagem${kind == null ? '' : ': ${kind!.label}'}…'),
              const SizedBox(height: 10),
              ValueListenableBuilder<double?>(
                valueListenable: progress,
                builder: (_, v, _) => LinearProgressIndicator(value: v),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Resultado de rolagens e mudanças da ficha, calculado pelo motor.
class _EventCard extends StatelessWidget {
  const _EventCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.92,
          ),
          padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.casino_outlined,
                  size: 16,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  text,
                  style: const TextStyle(fontSize: 13, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required ChatMessage this.message})
    : streamingText = null;

  const _MessageBubble.streaming({required String text})
    : message = null,
      streamingText = text;

  final ChatMessage? message;
  final String? streamingText;

  bool get _isUser => message?.role == MessageRole.user;

  @override
  Widget build(BuildContext context) {
    final m = message;
    final text = m?.content ?? streamingText ?? '';
    final isUser = _isUser;
    final maxWidth = MediaQuery.sizeOf(context).width * (isUser ? 0.8 : 0.92);

    Widget content;
    if (m == null && text.isEmpty) {
      content = const Padding(
        padding: EdgeInsets.symmetric(vertical: 6),
        child: TypingIndicator(),
      );
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SelectableText(text, style: Theme.of(context).textTheme.bodyLarge),
          if (m == null) ...[
            const SizedBox(height: 6),
            const TypingIndicator(color: AppColors.accent),
          ],
          if (m?.status == MessageStatus.interrupted) ...[
            const SizedBox(height: 6),
            const Text(
              'Resposta interrompida',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      );
    }

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Material(
            color: isUser ? AppColors.playerBubble : AppColors.masterBubble,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isUser ? 18 : 4),
              bottomRight: Radius.circular(isUser ? 4 : 18),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onLongPress: m == null
                  ? null
                  : () => _showMessageSheet(context, m),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void _showMessageSheet(BuildContext context, ChatMessage m) {
    final metrics = m.metrics;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: const Text('Copiar texto'),
              onTap: () {
                Clipboard.setData(ClipboardData(text: m.content));
                Navigator.pop(ctx);
              },
            ),
            if (metrics != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Text(
                  [
                    if (metrics.timeToFirstChunk != null)
                      'Primeiro fragmento: ${formatDuration(metrics.timeToFirstChunk!)}',
                    'Duração total: ${formatDuration(metrics.totalDuration)}',
                    '${metrics.chunkCount} fragmentos · ${metrics.characterCount} caracteres',
                    if (metrics.chunksPerSecond != null)
                      '≈ ${metrics.chunksPerSecond!.toStringAsFixed(1).replaceAll('.', ',')} fragmentos/s (fragmento ≈ token, não garantido)',
                    if (metrics.backend != null)
                      'Backend: ${metrics.backend!.toUpperCase()}',
                  ].join('\n'),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.canSend,
    required this.generating,
    required this.onSend,
    required this.onStop,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final bool canSend;
  final bool generating;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 8, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                enabled: enabled,
                minLines: 1,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                  hintText: enabled
                      ? 'O que você faz?'
                      : 'Instale e carregue o modelo para jogar',
                ),
              ),
            ),
            const SizedBox(width: 6),
            AnimatedSwitcher(
              duration: Motion.short(context),
              child: generating
                  ? IconButton.filledTonal(
                      key: const ValueKey('stop'),
                      tooltip: 'Interromper',
                      onPressed: onStop,
                      icon: const Icon(Icons.stop_rounded),
                    )
                  : ListenableBuilder(
                      key: const ValueKey('send'),
                      listenable: controller,
                      builder: (context, _) => IconButton.filled(
                        tooltip: 'Enviar',
                        onPressed:
                            enabled &&
                                canSend &&
                                controller.text.trim().isNotEmpty
                            ? onSend
                            : null,
                        icon: const Icon(Icons.arrow_upward_rounded),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.auto_stories_outlined,
              size: 40,
              color: AppColors.accent,
            ),
            SizedBox(height: 14),
            Text(
              'O Mestre aguarda.',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text(
              'Descreva seu personagem ou a aventura que quer viver.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoModelBanner extends StatelessWidget {
  const _NoModelBanner();

  @override
  Widget build(BuildContext context) {
    return _InfoBanner(
      icon: Icons.download_for_offline_outlined,
      text: 'Instale um modelo para conversar com o Mestre.',
      color: AppColors.warning,
      action: TextButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                const ModelDetailPage(model: ModelCatalog.defaultModel),
          ),
        ),
        child: const Text('Instalar'),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({
    required this.icon,
    required this.text,
    this.color = AppColors.textSecondary,
    this.progress = false,
    this.onClose,
    this.action,
  });

  final IconData icon;
  final String text;
  final Color color;
  final bool progress;
  final VoidCallback? onClose;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.surface,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: color == AppColors.textSecondary
                          ? AppColors.textPrimary
                          : color,
                      fontSize: 13,
                    ),
                  ),
                ),
                ?action,
                if (onClose != null)
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: onClose,
                    tooltip: 'Fechar',
                  ),
              ],
            ),
          ),
          if (progress) const LinearProgressIndicator(minHeight: 2),
        ],
      ),
    );
  }
}
