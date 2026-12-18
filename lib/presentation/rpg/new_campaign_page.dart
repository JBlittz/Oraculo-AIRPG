import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../app/theme.dart';
import '../../application/campaign/campaign_request.dart';
import '../../engine/world.dart';
import 'campaign_setup_page.dart';

/// Nova aventura: um mundo pronto (Cinzas de Velmora, Ecos de Neon) ou o
/// mundo livre, descrito pelo jogador. A ficha existe nos três e o sistema
/// de regras é sempre o do app; o mundo só dá contexto, tema e tom.
class NewCampaignPage extends StatefulWidget {
  const NewCampaignPage({super.key});

  @override
  State<NewCampaignPage> createState() => _NewCampaignPageState();
}

class _NewCampaignPageState extends State<NewCampaignPage> {
  WorldDefinition? _world;
  CharacterClass? _class;
  final _name = TextEditingController();
  final _customWorld = TextEditingController();
  final _className = TextEditingController();
  final _look = TextEditingController();
  final _story = TextEditingController();
  bool _starting = false;

  bool get _free => _world?.id == mundoLivre.id;

  @override
  void dispose() {
    _name.dispose();
    _customWorld.dispose();
    _className.dispose();
    _look.dispose();
    _story.dispose();
    super.dispose();
  }

  void _pick(WorldDefinition w) {
    setState(() {
      _world = w;
      _class = w.hasClasses ? w.classes.first : null;
    });
  }

  bool get _canStart {
    if (_world == null || _starting || _name.text.trim().isEmpty) return false;
    if (_world!.hasClasses) return true;
    if (_className.text.trim().isEmpty) return false;
    return !_free || _customWorld.text.trim().isNotEmpty;
  }

  Future<void> _start() async {
    final world = _world;
    if (world == null || !_canStart) return;
    setState(() => _starting = true);
    final deps = AppScope.of(context);
    final id = await deps.campaigns.start(
      CampaignRequest(
        worldId: world.id,
        name: _name.text.trim(),
        classId: _class?.id,
        className: _class?.name ?? _className.text.trim(),
        customWorld: _customWorld.text.trim(),
        appearance: _look.text.trim(),
        background: _story.text.trim(),
      ),
    );
    if (!mounted) return;
    unawaited(
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => CampaignSetupPage(sessionId: id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final world = _world;
    const muted = TextStyle(color: AppColors.textSecondary, height: 1.4);
    return Scaffold(
      appBar: AppBar(title: const Text('Nova aventura')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final w in [...builtInWorlds, mundoLivre]) ...[
            _ModeCard(
              icon: w.id == mundoLivre.id
                  ? Icons.edit_note_rounded
                  : Icons.casino_outlined,
              title: w.id == mundoLivre.id ? 'Aventura livre' : w.name,
              subtitle: w.id == mundoLivre.id
                  ? 'Você descreve o mundo e a classe.'
                  : w.tagline,
              selected: world?.id == w.id,
              onTap: () => _pick(w),
            ),
            const SizedBox(height: 10),
          ],
          if (world != null) ...[
            const SizedBox(height: 10),
            if (world.synopsis.isNotEmpty) Text(world.synopsis, style: muted),
            if (_free)
              const Text(
                'O mundo e a classe usam o mesmo sistema de regras das outras '
                'campanhas. O texto do mundo é só contexto, tema e tom.',
                style: muted,
              ),
            const SizedBox(height: 20),
            TextField(
              controller: _name,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nome'),
              onChanged: (_) => setState(() {}),
            ),
            if (_free) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _customWorld,
                maxLength: 600,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Mundo',
                  alignLabelWithHint: true,
                  helperText:
                      'Resumido, só o importante: época, lugar, tom, '
                      'facções, ameaças. Poucas repetições, como uma lista '
                      'de consulta.',
                  helperMaxLines: 3,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],
            const SizedBox(height: 8),
            if (world.hasClasses) ...[
              Text('Classe', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in world.classes)
                    ChoiceChip(
                      label: Text(c.name),
                      selected: c == _class,
                      onSelected: (_) => setState(() => _class = c),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(_class?.summary ?? '', style: muted),
            ] else ...[
              TextField(
                controller: _className,
                maxLength: 120,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Classe',
                  helperText:
                      'O app monta a ficha dentro das regras, do jeito '
                      'mais justo para a classe descrita.',
                  helperMaxLines: 2,
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (world.classSuggestions.isNotEmpty) ...[
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in world.classSuggestions)
                      ActionChip(
                        label: Text(c),
                        onPressed: () => setState(() => _className.text = c),
                      ),
                  ],
                ),
              ],
            ],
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
              onPressed: _canStart ? _start : null,
              child: const Text('Continuar'),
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
