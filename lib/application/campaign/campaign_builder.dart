import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../engine/custom_class.dart';
import '../../engine/world.dart';
import '../chat/reply_protocol.dart';
import '../prompts/prompt_registry.dart';
import '../runtime/model_runtime_controller.dart';
import 'campaign_prompts.dart';
import 'campaign_request.dart';

/// Cria campanhas em três etapas: mundo, classe e ajustes ao jogador. Roda
/// fora da tela (continua se o jogador sair dela) e guarda o andamento na
/// própria campanha.
class CampaignBuilder extends ChangeNotifier {
  CampaignBuilder({required this._repository, required this._runtime});

  final ChatRepository _repository;
  final ModelRuntimeController _runtime;

  final Set<String> _running = {};

  /// Limites dos textos guardados (o documento do mundo vai ao prompt).
  static const int maxWorldDoc = 1500;
  static const int maxPlan = 1400;

  /// Cria a campanha e começa a montá-la. Devolve o id imediatamente.
  Future<String> start(CampaignRequest request) async {
    final world = worldById(request.worldId) ?? mundoLivre;
    final prompt = PromptRegistry.gameMasterRpgV2;
    final session = await _repository.createSession(
      title: world.id == mundoLivre.id ? _titleFromWorld(request) : world.name,
      modelId: _runtime.selectedModel?.id,
      promptId: prompt.id,
      promptVersion: prompt.version,
      worldId: world.id,
      setupStatus: SetupStatus.creating,
      setupStep: 0,
      setupInput: request.toJsonString(),
    );
    unawaited(_run(session.id, request));
    return session.id;
  }

  /// Refaz uma criação que falhou ou foi interrompida.
  Future<bool> retry(String sessionId) async {
    if (_running.contains(sessionId)) return false;
    final s = await _repository.getSession(sessionId);
    final request = CampaignRequest.fromJsonString(s?.setupInput);
    if (s == null || request == null) return false;
    await _repository.saveSetup(
      sessionId,
      status: SetupStatus.creating,
      step: 0,
    );
    unawaited(_run(sessionId, request));
    return true;
  }

  bool isRunning(String sessionId) => _running.contains(sessionId);

  /// No início do app: o que estava "criando" quando o processo morreu falhou.
  Future<void> recover() => _repository.failStaleSetups();

  static String _titleFromWorld(CampaignRequest r) {
    final first = r.customWorld.trim().split(RegExp(r'[\n.]')).first.trim();
    if (first.isEmpty) return 'Aventura livre';
    return first.length <= 40 ? first : '${first.substring(0, 39)}…';
  }

  Future<void> _step(String id, int step) async {
    await _repository.saveSetup(id, status: SetupStatus.creating, step: step);
    notifyListeners();
  }

  Future<void> _run(String id, CampaignRequest r) async {
    _running.add(id);
    notifyListeners();
    try {
      final world = worldById(r.worldId) ?? mundoLivre;
      final free = world.id == mundoLivre.id;
      if (_runtime.selectedModel == null) {
        throw const AiProviderException(
          AiErrorKind.notInstalled,
          'Nenhum modelo instalado.',
        );
      }
      if (!_runtime.state.isReady) await _runtime.ensureLoaded();

      // Etapa 1: mundo (só no mundo livre; os prontos vêm dos dados do app).
      await _step(id, 0);
      String? worldDoc;
      if (free) {
        worldDoc = await _worldDoc(id, r.customWorld);
        await _repository.saveWorldDoc(id, worldDoc);
      }
      final worldText = free ? (worldDoc ?? '') : world.promptSummary();

      // Etapa 2: classe.
      await _step(id, 1);
      final cls = world.hasClasses
          ? (world.classById(r.classId ?? '') ?? world.classes.first)
          : await _customClass(id, world, worldText, r.className);

      final hero = world.createCharacter(
        cls: cls,
        name: r.name,
        appearance: r.appearance,
        background: r.background,
      );
      await _repository.saveCharacter(id, hero);

      // Etapa 3: ajustes da história ao jogador (secreto).
      await _step(id, 2);
      final beats = world.beatsFor(cls.id);
      final adjust = await _adjust(id, worldText, cls.name, r);
      final plan = [
        if (beats.isNotEmpty)
          'Marcos para ${cls.name}:\n${beats.map((b) => '- $b').join('\n')}',
        if (adjust.isNotEmpty) 'Ajustes ao personagem:\n$adjust',
      ].join('\n');
      await _repository.saveStoryPlan(
        id,
        plan.isEmpty ? null : _cut(plan, maxPlan),
      );

      await _repository.saveSetup(id, status: SetupStatus.ready, step: 3);
    } on AiProviderException catch (e) {
      await _repository.saveSetup(
        id,
        status: SetupStatus.failed,
        step: 0,
        error: e.message,
      );
    } catch (e) {
      await _repository.saveSetup(
        id,
        status: SetupStatus.failed,
        step: 0,
        error: 'Não foi possível criar a campanha: $e',
      );
    } finally {
      _running.remove(id);
      _runtime.touch();
      notifyListeners();
    }
  }

  Future<String> _worldDoc(String id, String idea) async {
    final text = await _oneShot('mundo-$id', CampaignPrompts.world, idea);
    final doc = _cleanDoc(text);
    // Sem nada aproveitável: a ideia do jogador, resumida, vira o documento.
    return doc.length >= 40
        ? _cut(doc, maxWorldDoc)
        : _cut(idea.trim(), maxWorldDoc);
  }

  Future<CharacterClass> _customClass(
    String id,
    WorldDefinition world,
    String worldText,
    String className,
  ) async {
    final types = world.damageTypes;
    var raw = '';
    try {
      raw = await _oneShot(
        'classe-$id',
        CampaignPrompts.classSheet(types),
        'Mundo: ${_cut(worldText, 500)}\nClasse: ${_cut(className.trim(), 120)}',
      );
    } on AiProviderException {
      // A classe segura (abaixo) cobre uma falha desta etapa.
    }
    return parseCustomClass(
      className: className,
      raw: raw,
      damageTypes: types,
    ).cls;
  }

  Future<String> _adjust(
    String id,
    String worldText,
    String className,
    CampaignRequest r,
  ) async {
    if (r.appearance.trim().isEmpty && r.background.trim().isEmpty) return '';
    try {
      final raw = await _oneShot(
        'jogador-$id',
        CampaignPrompts.adjust,
        'Mundo: ${_cut(worldText, 700)}\nClasse: $className\n'
            'Personagem: ${r.name}\nAparência: ${_cut(r.appearance, 200)}\n'
            'História: ${_cut(r.background, 400)}',
      );
      final lines = _cleanDoc(raw)
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.startsWith('-') && l.length > 4)
          .map((l) => l.startsWith('- ') ? l : '- ${l.substring(1).trim()}')
          .take(5);
      return lines.join('\n');
    } on AiProviderException {
      return '';
    }
  }

  /// Uma chamada isolada ao modelo, fora de qualquer chat.
  Future<String> _oneShot(
    String conversationId,
    String system,
    String user,
  ) async {
    final buffer = StringBuffer();
    await for (final event in _runtime.activeProvider!.generate(
      GenerationRequest(
        conversationId: conversationId,
        systemPrompt: system,
        history: const [],
        userMessage: user,
        settings: _runtime.settings,
      ),
    )) {
      if (event is GenerationChunk) buffer.write(event.text);
    }
    return buffer.toString().trim();
  }

  /// Tira marcações `[[...]]` e espaços sobrando do que a IA escreveu.
  static String _cleanDoc(String raw) =>
      ReplyProtocol.strip(raw)
          .replaceAll(RegExp(r'[ \t]+'), ' ')
          .replaceAll(RegExp(r'\n{2,}'), '\n')
          .trim();

  static String _cut(String s, int max) =>
      s.length <= max ? s : '${s.substring(0, max - 1).trimRight()}…';
}
