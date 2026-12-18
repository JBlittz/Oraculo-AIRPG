import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../app/theme.dart';
import '../../application/chat/chat_controller.dart';
import '../../core/formatting.dart';
import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/chat_message.dart';
import '../models/model_detail_page.dart';
import '../settings/inference_settings_sheet.dart';
import 'memory_sheet.dart';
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

class _ChatPageState extends State<ChatPage> {
  late final ChatController _chat;
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _focus = FocusNode();
  bool _showJump = false;

  /// Mensagens já exibidas (não animam de novo ao reconstruir).
  final Set<String> _seen = {};
  bool _initialLoadDone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialLoadDone) return;
    final deps = AppScope.of(context);
    _chat = ChatController(
      repository: deps.chatRepository,
      runtime: deps.runtime,
      sessionId: widget.sessionId,
    );
    _initialLoadDone = true;
    unawaited(
      _chat.load().then((_) {
        _seen.addAll(_chat.messages.map((m) => m.id));
      }),
    );
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    final pos = _scroll.position;
    final show = pos.pixels > 400;
    if (show != _showJump) setState(() => _showJump = show);
    if (pos.pixels >= pos.maxScrollExtent - 200) unawaited(_chat.loadOlder());
  }

  @override
  void dispose() {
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
      listenable: Listenable.merge([_chat, deps.runtime]),
      builder: (context, _) {
        final runtime = deps.runtime;
        final hasModel = runtime.hasInstalledModel;
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _chat.session?.title ?? 'Nova aventura',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Row(
                  children: [
                    StatusDot(
                      color: hasModel
                          ? runtimeColor(runtime.state)
                          : AppColors.danger,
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
            ),
            actions: [
              IconButton(
                tooltip: 'Memória da aventura',
                icon: Badge(
                  isLabelVisible: _chat.notes.isNotEmpty,
                  label: Text('${_chat.notes.length}'),
                  child: const Icon(Icons.bookmark_border_rounded),
                ),
                onPressed: () => showMemorySheet(context, _chat),
              ),
              IconButton(
                tooltip: 'Configurações de inferência',
                icon: const Icon(Icons.tune_rounded),
                onPressed: hasModel
                    ? () => showInferenceSettingsSheet(context)
                    : null,
              ),
              PopupMenuButton<String>(
                onSelected: (v) => v == 'rename' ? _rename() : _delete(),
                enabled: _chat.sessionId != null && !_chat.isBusy,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'rename', child: Text('Renomear')),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Excluir conversa'),
                  ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              if (!hasModel) const _NoModelBanner(),
              if (_chat.phase == ChatPhase.loadingModel ||
                  runtime.state.status == RuntimeStatus.loading)
                const _InfoBanner(
                  icon: Icons.hourglass_top_rounded,
                  text: 'Carregando o modelo na memória. Na primeira vez isso pode levar um pouco mais.',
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
                    _buildList(),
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
                generating: _chat.phase == ChatPhase.generating,
                onSend: _send,
                onStop: _chat.stop,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildList() {
    final messages = _chat.messages;
    final generating = _chat.phase == ChatPhase.generating;
    if (messages.isEmpty && !generating) {
      if (_chat.loadingHistory) {
        return const Center(child: CircularProgressIndicator());
      }
      return const _EmptyChat();
    }
    final extra = generating ? 1 : 0;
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
        return FadeSlideIn(
          key: ValueKey(m.id),
          animate: isNew,
          child: _MessageBubble(message: m),
        );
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

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir conversa?'),
        content: const Text(
          'Todas as mensagens desta aventura serão apagadas deste aparelho.',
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
    required this.generating,
    required this.onSend,
    required this.onStop,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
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
                        onPressed: enabled && controller.text.trim().isNotEmpty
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
              'Diga quem é o seu personagem, onde ele está ou que tipo de aventura você quer viver.',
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
      text: 'É necessário baixar o modelo de IA para conversar com o Mestre. O histórico continua disponível para leitura.',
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
