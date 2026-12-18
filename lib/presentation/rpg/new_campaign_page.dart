import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../app/theme.dart';
import '../../application/prompts/prompt_registry.dart';
import '../../engine/world.dart';
import '../chat/chat_page.dart';

/// Escolha do tipo de aventura: livre (só conversa) ou com regras (mundo,
/// ficha, dados e combate).
class NewCampaignPage extends StatefulWidget {
  const NewCampaignPage({super.key});

  @override
  State<NewCampaignPage> createState() => _NewCampaignPageState();
}

class _NewCampaignPageState extends State<NewCampaignPage> {
  final WorldDefinition _world = cinzasDeVelmora;
  bool _rules = false;
  late CharacterClass _class = _world.classes.first;
  final _name = TextEditingController();
  final _look = TextEditingController();
  final _story = TextEditingController();
  bool _starting = false;

  @override
  void dispose() {
    _name.dispose();
    _look.dispose();
    _story.dispose();
    super.dispose();
  }

  void _openFree() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const ChatPage()),
    );
  }

  Future<void> _startRules() async {
    final name = _name.text.trim();
    if (name.isEmpty || _starting) return;
    setState(() => _starting = true);
    final deps = AppScope.of(context);
    final hero = _world.createCharacter(
      cls: _class,
      name: name,
      appearance: _look.text.trim(),
      background: _story.text.trim(),
    );
    final prompt = PromptRegistry.gameMasterRpgV1;
    final session = await deps.chatRepository.createSession(
      title: _world.name,
      modelId: deps.runtime.selectedModel?.id,
      promptId: prompt.id,
      promptVersion: prompt.version,
      worldId: _world.id,
      character: hero,
    );
    if (!mounted) return;
    unawaited(
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ChatPage(sessionId: session.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova aventura')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ModeCard(
            icon: Icons.forum_outlined,
            title: 'Aventura livre',
            subtitle: 'Só conversa, sem ficha.',
            selected: false,
            onTap: _openFree,
          ),
          const SizedBox(height: 10),
          _ModeCard(
            icon: Icons.casino_outlined,
            title: _world.name,
            subtitle: 'Mundo pronto, ficha, dados e combate.',
            selected: _rules,
            onTap: () => setState(() => _rules = true),
          ),
          if (_rules) ...[
            const SizedBox(height: 20),
            TextField(
              controller: _name,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nome'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Text('Classe', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in _world.classes)
                  ChoiceChip(
                    label: Text(c.name),
                    selected: c == _class,
                    onSelected: (_) => setState(() => _class = c),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _class.summary,
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _look,
              maxLength: 200,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Aparência (opcional)',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _story,
              maxLength: 400,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'História (opcional)',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _name.text.trim().isEmpty || _starting
                  ? null
                  : _startRules,
              child: const Text('Começar'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.divider,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.accent),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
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
