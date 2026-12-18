import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../application/chat/adventure_memory.dart';
import '../../application/chat/chat_controller.dart';
import '../../application/images/image_service.dart';
import '../../domain/entities/memory_note.dart';
import 'context_ring.dart';
import 'image_viewer.dart';

/// Aberta pelo anel de contexto: uso do contexto, memória fixa e galeria.
Future<void> showCampaignSheet(
  BuildContext context, {
  required ChatController chat,
  required ImageService images,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CampaignSheet(chat: chat, images: images),
  );
}

class _CampaignSheet extends StatelessWidget {
  const _CampaignSheet({required this.chat, required this.images});

  final ChatController chat;
  final ImageService images;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListenableBuilder(
        listenable: chat,
        builder: (context, _) => DefaultTabController(
          length: 2,
          child: Column(
            children: [
              _UsageHeader(usage: chat.contextUsage),
              TabBar(
                tabs: [
                  Tab(text: 'Memória (${chat.notes.length})'),
                  Tab(text: 'Imagens (${chat.gallery.length})'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _MemoryTab(chat: chat, scroll: scroll),
                    _GalleryTab(chat: chat, images: images),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UsageHeader extends StatelessWidget {
  const _UsageHeader({required this.usage});

  final ContextUsage usage;

  @override
  Widget build(BuildContext context) {
    final pct = (usage.fraction * 100).round();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Contexto', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              Text(
                '$pct%',
                style: TextStyle(
                  color: contextColor(usage.fraction),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: usage.fraction,
              minHeight: 6,
              color: contextColor(usage.fraction),
              backgroundColor: AppColors.divider,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '≈ ${usage.used} de ${usage.max} tokens (estimativa)',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _MemoryTab extends StatelessWidget {
  const _MemoryTab({required this.chat, required this.scroll});

  final ChatController chat;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final notes = chat.notes;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Pontos que o Mestre lembra em toda mensagem.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Adicionar ponto',
                onPressed: chat.sessionId == null
                    ? null
                    : () => _edit(context, null),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
        Expanded(
          child: notes.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhum ponto ainda.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.builder(
                  controller: scroll,
                  itemCount: notes.length,
                  itemBuilder: (context, i) {
                    final n = notes[i];
                    return ListTile(
                      title: Text(n.text),
                      subtitle: Text(
                        n.source == MemoryNoteSource.ai
                            ? 'Mestre'
                            : 'Você',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      onTap: () => _edit(context, n),
                      trailing: IconButton(
                        tooltip: 'Apagar',
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () => chat.deleteNote(n),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _edit(BuildContext context, MemoryNote? note) async {
    final text = TextEditingController(text: note?.text ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(note == null ? 'Novo ponto' : 'Editar ponto'),
        content: TextField(
          controller: text,
          autofocus: true,
          maxLines: 4,
          maxLength: AdventureMemory.maxNoteChars,
          decoration: const InputDecoration(
            hintText: 'Ex.: Prometeu salvar a filha do ferreiro.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    final value = text.text;
    text.dispose();
    if (ok != true) return;
    if (note == null) {
      await chat.addNote(value);
    } else {
      await chat.editNote(note, value);
    }
  }
}

class _GalleryTab extends StatelessWidget {
  const _GalleryTab({required this.chat, required this.images});

  final ChatController chat;
  final ImageService images;

  @override
  Widget build(BuildContext context) {
    final gallery = chat.gallery;
    if (gallery.isEmpty) {
      return const Center(
        child: Text(
          'Nenhuma imagem nesta campanha.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: gallery.length,
      itemBuilder: (context, i) {
        final image = gallery[i];
        return InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => showImageViewer(
            context,
            image: image,
            service: images,
            chat: chat,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CampaignImageView(image: image, service: images),
          ),
        );
      },
    );
  }
}
