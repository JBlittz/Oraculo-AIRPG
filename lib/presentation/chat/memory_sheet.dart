import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../application/chat/adventure_memory.dart';
import '../../application/chat/chat_controller.dart';
import '../../domain/entities/memory_note.dart';

Future<void> showMemorySheet(BuildContext context, ChatController chat) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _MemorySheet(chat: chat),
  );
}

/// Lista, edita e acrescenta os pontos da memória fixa da aventura.
class _MemorySheet extends StatelessWidget {
  const _MemorySheet({required this.chat});

  final ChatController chat;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: chat,
      builder: (context, _) {
        final notes = chat.notes;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          maxChildSize: 0.95,
          builder: (context, controller) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Memória da aventura',
                        style: Theme.of(context).textTheme.titleLarge,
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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  'Quando algo importante acontece, o Mestre acrescenta um '
                  'ponto aqui. Estes pontos são enviados em toda mensagem. '
                  'Quando o contexto enche, o app deixa de enviar as '
                  'mensagens mais antigas ao Mestre, mas elas e estes pontos '
                  'continuam salvos no aparelho. A IA decide o que é '
                  'importante e pode errar: edite ou apague o que quiser.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
              Expanded(
                child: notes.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Nenhum ponto ainda.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: controller,
                        itemCount: notes.length,
                        itemBuilder: (context, i) {
                          final n = notes[i];
                          return ListTile(
                            title: Text(n.text),
                            subtitle: Text(
                              n.source == MemoryNoteSource.ai
                                  ? 'Escolhido pelo Mestre'
                                  : 'Escrito por você',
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
          ),
        );
      },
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
            hintText: 'Ex.: O jogador prometeu salvar a filha do ferreiro.',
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
