import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../app/theme.dart';
import '../../application/chat/chat_controller.dart';
import '../../application/images/image_service.dart';
import '../../engine/character.dart';
import '../../engine/progression.dart';
import '../../engine/skills.dart';
import '../chat/image_viewer.dart';
import 'portrait.dart';

/// Ficha do personagem (somente leitura: quem altera a ficha é o motor).
class CharacterSheetPage extends StatelessWidget {
  const CharacterSheetPage({super.key, required this.chat});

  final ChatController chat;

  @override
  Widget build(BuildContext context) {
    final images = AppScope.of(context).images;
    return ListenableBuilder(
      listenable: Listenable.merge([chat, images]),
      builder: (context, _) {
        final c = chat.session?.character;
        if (c == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Ficha')),
            body: const Center(child: Text('Sem personagem.')),
          );
        }
        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Ficha'),
              bottom: const TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(text: 'Perícias'),
                  Tab(text: 'Itens'),
                  Tab(text: 'Habilidades'),
                  Tab(text: 'Identidade'),
                ],
              ),
            ),
            body: Column(
              children: [
                _Header(chat: chat, character: c, images: images),
                Expanded(
                  child: TabBarView(
                    children: [
                      _Skills(character: c),
                      _Items(character: c),
                      _Abilities(character: c),
                      _Identity(character: c),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.chat,
    required this.character,
    required this.images,
  });

  final ChatController chat;
  final Character character;
  final ImageService images;

  @override
  Widget build(BuildContext context) {
    final c = character;
    final busy = chat.portraitLoading;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  Portrait(character: c, chat: chat, images: images),
                  if (busy)
                    const Positioned.fill(
                      child: ColoredBox(
                        color: Color(0x99000000),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: PopupMenuButton<String>(
                      tooltip: 'Foto da ficha',
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      onSelected: (v) => _photo(context, v),
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'generate',
                          enabled: !chat.isBusy && images.available,
                          child: const Text('Gerar retrato'),
                        ),
                        PopupMenuItem(
                          value: 'gallery',
                          enabled: chat.gallery.isNotEmpty,
                          child: const Text('Escolher da galeria'),
                        ),
                        PopupMenuItem(
                          value: 'clear',
                          enabled: c.portraitImageId != null,
                          child: const Text('Remover foto'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name,
                      style: Theme.of(context).textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${c.className} · nível ${c.level} · ${c.status.label}',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      c.level >= 100
                          ? 'XP ${c.xp}'
                          : 'XP ${c.xp} · faltam ${c.xpToNextLevel}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Bar(
                  label: 'PV',
                  value: c.hp,
                  max: c.maxHp,
                  color: hpColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Bar(
                  label: 'PM',
                  value: c.mp,
                  max: c.maxMp,
                  color: mpColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _Stat('CA', '${c.armorClass}'),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  c.damageReductions.isEmpty
                      ? 'RD —'
                      : 'RD ${c.damageReductions.entries.map((e) => '${e.key} ${e.value}').join(', ')}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _photo(BuildContext context, String action) async {
    switch (action) {
      case 'generate':
        unawaited(chat.generatePortrait());
      case 'clear':
        unawaited(chat.setPortrait(null));
      case 'gallery':
        final picked = await showDialog<String>(
          context: context,
          builder: (ctx) => Dialog(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (final i in chat.gallery)
                    InkWell(
                      onTap: () => Navigator.pop(ctx, i.id),
                      child: CampaignImageView(image: i, service: images),
                    ),
                ],
              ),
            ),
          ),
        );
        if (picked != null) unawaited(chat.setPortrait(picked));
    }
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.value,
    required this.max,
    required this.color,
  });

  final String label;
  final int value;
  final int max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label $value/$max',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: max <= 0 ? 0 : (value / max).clamp(0.0, 1.0),
            minHeight: 8,
            color: color,
            backgroundColor: AppColors.divider,
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(width: 6),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}

String _signed(int v) => v > 0 ? '+$v' : '$v';

class _Skills extends StatelessWidget {
  const _Skills({required this.character});

  final Character character;

  @override
  Widget build(BuildContext context) {
    final groups = <SkillGroup, List<SkillDef>>{};
    for (final s in skillDefs) {
      (groups[s.group] ??= []).add(s);
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        for (final g in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(
              g.key.label,
              style: const TextStyle(
                color: AppColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          for (final s in g.value) _SkillRow(character: character, skill: s),
        ],
      ],
    );
  }
}

/// Uma perícia: bônus colorido (verde positivo, vermelho negativo), nível e
/// quantos usos faltam para subir. Nível 0 é o valor inicial; cada melhora
/// por treino soma 1.
class _SkillRow extends StatelessWidget {
  const _SkillRow({required this.character, required this.skill});

  final Character character;
  final SkillDef skill;

  @override
  Widget build(BuildContext context) {
    final value = character.skillValue(skill.id);
    final state = character.skills[skill.id];
    final level = state?.trainings ?? 0;
    final uses = state?.uses ?? 0;
    final needed = usesForNextImprovement(skill.id, level);
    final color = value > 0
        ? AppColors.success
        : value < 0
        ? AppColors.danger
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(skill.label, style: const TextStyle(fontSize: 14)),
                Text(
                  'Nível $level · $uses/$needed até o nível ${level + 1}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Text(
            _signed(value),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _Items extends StatelessWidget {
  const _Items({required this.character});

  final Character character;

  @override
  Widget build(BuildContext context) {
    final equipped = [
      for (final e in character.equipment.entries)
        '${e.key.label}: ${e.value.name}',
      for (final a in character.accessories) 'Acessório: ${a.name}',
    ];
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const _Section('Equipado'),
        if (equipped.isEmpty)
          const _Empty()
        else
          for (final t in equipped)
            ListTile(
              dense: true,
              visualDensity: const VisualDensity(vertical: -3),
              title: Text(t),
            ),
        const _Section('Inventário'),
        if (character.inventory.isEmpty)
          const _Empty()
        else
          for (final i in character.inventory)
            ListTile(
              dense: true,
              visualDensity: const VisualDensity(vertical: -3),
              title: Text(i.quantity > 1 ? '${i.quantity}× ${i.name}' : i.name),
              subtitle: i.isWeapon
                  ? Text('${i.damageDice} ${i.damageType}')
                  : null,
            ),
      ],
    );
  }
}

class _Abilities extends StatelessWidget {
  const _Abilities({required this.character});

  final Character character;

  @override
  Widget build(BuildContext context) {
    if (character.abilities.isEmpty) return const _Empty();
    return ListView(
      children: [
        for (final a in character.abilities)
          ListTile(
            title: Text(a.name),
            subtitle: Text(
              [
                if (a.pmCost > 0) '${a.pmCost} PM',
                if (a.cooldown > 0) 'recarga ${a.cooldown}',
                if (a.cooldownLeft > 0) 'faltam ${a.cooldownLeft}',
                if (a.effect.isNotEmpty) a.effect,
              ].join(' · '),
            ),
          ),
      ],
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({required this.character});

  final Character character;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _Label('Aparência'),
        Text(character.appearance.isEmpty ? '—' : character.appearance),
        const SizedBox(height: 16),
        const _Label('História'),
        Text(character.background.isEmpty ? '—' : character.background),
        if (character.history.isNotEmpty) ...[
          const SizedBox(height: 16),
          const _Label('Marcos'),
          for (final h in character.history) Text('• $h'),
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.accent,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(text, style: const TextStyle(color: AppColors.textSecondary)),
  );
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(16),
    child: Text('Nada.', style: TextStyle(color: AppColors.textSecondary)),
  );
}
