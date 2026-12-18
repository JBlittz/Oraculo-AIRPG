import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/ids.dart';
import '../../domain/ai/image_generator.dart';
import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/background_spec.dart';
import '../../domain/entities/campaign_image.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/entities/memory_note.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../engine/skills.dart';
import '../../engine/world.dart';
import '../images/image_prompt.dart';
import '../images/image_service.dart';
import '../prompts/prompt_registry.dart';
import '../rpg/rpg_prompt.dart';
import '../rpg/tool_executor.dart';
import '../runtime/model_runtime_controller.dart';
import 'adventure_memory.dart';
import 'context_window_planner.dart';
import 'reply_protocol.dart';

enum ChatPhase { idle, loadingModel, generating, generatingImage }

/// Pergunta ao jogador se o Mestre pode gerar uma imagem. Só o tipo é
/// informado; a resposta vale apenas para este pedido.
typedef ImagePermission = Future<bool> Function(ImageKind kind);

/// Quanto do contexto está ocupado (estimativa por caracteres).
class ContextUsage {
  const ContextUsage(this.used, this.max);

  final int used;
  final int max;

  double get fraction => max <= 0 ? 0 : (used / max).clamp(0.0, 1.0);
}

/// Estado e casos de uso de uma conversa: carregar histórico, enviar mensagem,
/// receber a resposta em streaming, pedir imagens, mudar o fundo e, nas
/// campanhas com regras, executar as operações do motor.
class ChatController extends ChangeNotifier {
  ChatController({
    required this._repository,
    required this._runtime,
    this.images,
    ToolExecutor? tools,
    this.planner = const ContextWindowPlanner(),
    this._sessionId,
    this.pageSize = 60,
  }) : _tools = tools ?? ToolExecutor();

  final ChatRepository _repository;
  final ModelRuntimeController _runtime;
  final ImageService? images;
  final ToolExecutor _tools;
  final ContextWindowPlanner planner;
  final int pageSize;

  /// Definida pela tela: abre o pedido de permissão para gerar imagem.
  ImagePermission? askImagePermission;

  String? _sessionId;
  ChatSession? _session;
  final List<ChatMessage> _messages = [];
  final Map<String, CampaignImage> _imagesById = {};
  List<MemoryNote> _notes = [];

  /// Primeira mensagem ainda enviada ao modelo. Evita reavaliar (e recarregar
  /// o chat do runtime a cada mensagem) o que já saiu da janela de contexto.
  String? _windowStartId;

  /// Quantas mensagens recentes o planejador consulta no banco por envio.
  static const int planningFetchLimit = 600;

  /// Abaixo deste contexto o Mestre recebe o prompt curto (sem imagem/fundo).
  static const int compactBelowTokens = 4096;

  /// Gerações seguidas por mensagem do jogador (resposta + comentários dos
  /// resultados das operações).
  static const int maxSteps = 3;

  bool _hasOlder = false;
  bool _loadingHistory = false;
  ChatPhase _phase = ChatPhase.idle;
  ImageKind? _pendingImage;
  bool _backgroundLoading = false;
  bool _portraitLoading = false;
  String? _error;
  bool _disposed = false;
  ContextUsage _usage = const ContextUsage(0, 1);

  /// Texto parcial da resposta em andamento (atualizado a cada fragmento).
  final ValueNotifier<String> streamingText = ValueNotifier('');

  String? get sessionId => _sessionId;
  ChatSession? get session => _session;
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  /// Imagem de uma mensagem do tipo imagem (nulo se já foi apagada).
  CampaignImage? imageOf(ChatMessage m) => _imagesById[m.content];
  List<CampaignImage> get gallery =>
      (_imagesById.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  /// Pontos importantes (memória fixa) desta aventura.
  List<MemoryNote> get notes => List.unmodifiable(_notes);
  bool get hasOlder => _hasOlder;
  bool get loadingHistory => _loadingHistory;
  ChatPhase get phase => _phase;
  bool get isBusy =>
      _phase != ChatPhase.idle || _backgroundLoading || _portraitLoading;

  /// Tipo da imagem em geração (para o marcador na conversa).
  ImageKind? get pendingImage => _pendingImage;
  bool get backgroundLoading => _backgroundLoading;
  bool get portraitLoading => _portraitLoading;
  String? get error => _error;
  ContextUsage get contextUsage =>
      ContextUsage(_usage.used, _runtime.settings.contextTokens);

  Future<void> load() async {
    final id = _sessionId;
    if (id == null) {
      await refreshContextUsage();
      return;
    }
    _loadingHistory = true;
    _notify();
    try {
      _session = await _repository.getSession(id);
      _notes = await _repository.memoryNotes(id);
      final recent = await _repository.recentMessages(id, limit: pageSize);
      _messages
        ..clear()
        ..addAll(recent);
      _hasOlder = recent.length >= pageSize;
      _imagesById
        ..clear()
        ..addEntries([
          for (final i in await _repository.images(id)) MapEntry(i.id, i),
        ]);
    } finally {
      _loadingHistory = false;
      _notify();
    }
    await refreshContextUsage();
  }

  Future<void> loadOlder() async {
    final id = _sessionId;
    if (id == null || !_hasOlder || _loadingHistory || _messages.isEmpty) {
      return;
    }
    _loadingHistory = true;
    _notify();
    try {
      final older = await _repository.messagesBefore(
        id,
        _messages.first.createdAt,
        limit: pageSize,
      );
      _messages.insertAll(0, older);
      _hasOlder = older.length >= pageSize;
    } finally {
      _loadingHistory = false;
      _notify();
    }
  }

  void clearError() {
    _error = null;
    _notify();
  }

  // ---- rascunho ----

  Future<String> loadDraft() => _repository.loadDraft(_sessionId);

  Future<void> saveDraft(String text) =>
      _repository.saveDraft(_sessionId, text);

  // ---- contexto ----

  /// Recalcula o uso estimado da janela de contexto.
  Future<void> refreshContextUsage() async {
    final settings = _runtime.settings;
    final prompt = _promptForSession();
    final system = _systemPrompt(prompt, '');
    var used = planner.estimateTokens(system);
    final id = _sessionId;
    if (id != null) {
      final all = await _repository.recentMessages(
        id,
        limit: planningFetchLimit,
      );
      final start = _windowStartId == null
          ? 0
          : all.indexWhere((m) => m.id == _windowStartId).clamp(0, 1 << 30);
      final plan = planner.planWindow(
        systemPrompt: system,
        previous: all.sublist(start),
        userMessage: '',
        settings: settings,
      );
      for (final t in plan.turns) {
        used += planner.estimateTokens(t.text);
      }
    }
    _usage = ContextUsage(used, settings.contextTokens);
    _notify();
  }

  // ---- envio ----

  /// Envia a mensagem do jogador e gera a resposta do Mestre.
  /// Retorna `false` se a mensagem não foi aceita (vazia ou geração em curso).
  Future<bool> send(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || isBusy) return false;
    if (!await _prepare() || !_fitsContext()) return false;
    final model = _runtime.selectedModel!;
    final hadSession = _sessionId != null;

    final prompt = _promptForSession();
    var sessionId = _sessionId;
    if (sessionId == null) {
      _windowStartId = null;
      final created = await _repository.createSession(
        title: _titleFrom(text),
        modelId: model.id,
        promptId: prompt.id,
        promptVersion: prompt.version,
      );
      sessionId = created.id;
      _sessionId = sessionId;
      _session = created;
    }
    await _dropPendingRolls();
    final userMessage = ChatMessage(
      id: newId(),
      sessionId: sessionId,
      role: MessageRole.user,
      content: text,
      createdAt: DateTime.now(),
    );
    await _repository.addMessage(userMessage);
    _messages.add(userMessage);
    if (!hadSession) await _repository.saveDraft(null, '');
    await _repository.saveDraft(sessionId, '');

    await _runTurn(sessionId, model.id);
    return true;
  }

  /// Abre uma campanha com regras: o Mestre apresenta a cena inicial.
  Future<void> begin() async {
    final id = _sessionId;
    final session = _session;
    if (id == null || session == null || isBusy || _messages.isNotEmpty) return;
    if (!await _prepare() || !_fitsContext()) return;
    final world = worldById(session.worldId);
    final opening = ChatMessage(
      id: newId(),
      sessionId: id,
      role: MessageRole.system,
      content:
          'A aventura começa agora. Apresente a cena inicial'
          '${world == null || world.startLocation.isEmpty ? '' : ' em ${world.startLocation}'}'
          ' (apresente antes o mundo em poucas frases) e convide o jogador a agir.',
      createdAt: DateTime.now(),
    );
    await _repository.addMessage(opening);
    _messages.add(opening);
    await _runTurn(id, _runtime.selectedModel!.id);
  }

  /// O prompt do Mestre + a resposta precisam caber na janela de contexto.
  bool _fitsContext() {
    final s = _runtime.settings;
    final fixed =
        planner.estimateTokens(_systemPrompt(_promptForSession(), '')) +
        s.maxOutputTokens +
        planner.prefillReserveTokens;
    if (fixed < s.contextTokens) return true;
    _error =
        'O contexto (${s.contextTokens}) é pequeno para esta aventura. '
        'Aumente o contexto em Modelos.';
    _notify();
    return false;
  }

  /// Garante modelo selecionado e carregado.
  Future<bool> _prepare() async {
    _error = null;
    if (_runtime.selectedModel == null) {
      _error =
          'Nenhum modelo instalado. Baixe um modelo de texto para conversar '
          'com o Mestre.';
      _notify();
      return false;
    }
    if (!_runtime.state.isReady) {
      _phase = ChatPhase.loadingModel;
      _notify();
      try {
        await _runtime.ensureLoaded();
      } on AiProviderException catch (e) {
        _phase = ChatPhase.idle;
        _error = e.message;
        _notify();
        return false;
      } catch (e) {
        _phase = ChatPhase.idle;
        _error = 'Não foi possível carregar o modelo: $e';
        _notify();
        return false;
      }
    }
    return true;
  }

  Future<void> _runTurn(String sessionId, String modelId) async {
    final session = _session;
    final ch = session?.character;
    if (ch != null && _messages.isNotEmpty) {
      // O turno do jogador só avança quando ele age (não na abertura).
      if (_messages.last.role == MessageRole.user) {
        ch.startTurn();
        await _repository.saveCharacter(sessionId, ch);
      }
    }
    var note = '';
    var imageHandled = false;
    var step = 0;
    _phase = ChatPhase.generating;
    _setStreaming('');
    _notify();
    try {
      while (step < maxSteps) {
        final round = await _generate(
          sessionId,
          note,
          interruptForImage: !imageHandled && _imagesReady,
        );
        if (round.offer != null) {
          // O Mestre pediu uma imagem antes de narrar: pergunta, gera e
          // refaz esta mesma geração já sabendo o resultado.
          imageHandled = true;
          note = await _imageFlow(sessionId, round.offer!);
          await _runtime.activeProvider?.resetConversation();
          _phase = ChatPhase.generating;
          _setStreaming('');
          _notify();
          continue;
        }
        step++;
        final follow = await _finish(sessionId, modelId, round, note);
        if (round.cancelled || follow.error) break;
        if (follow.offer != null && !imageHandled && _imagesReady) {
          imageHandled = true;
          await _imageFlow(sessionId, follow.offer!, postHoc: true);
          _phase = ChatPhase.generating;
          _notify();
        }
        if (!follow.narrateAgain) break;
        note = '';
      }
    } finally {
      _setStreaming('');
      _phase = ChatPhase.idle;
      _pendingImage = null;
      _runtime.touch();
      _notify();
      unawaited(refreshContextUsage());
    }
  }

  bool get _imagesReady => images?.available ?? false;

  Future<_Round> _generate(
    String sessionId,
    String note, {
    required bool interruptForImage,
  }) async {
    final settings = _runtime.settings;
    final prompt = _promptForSession();
    final systemPrompt = _systemPrompt(prompt, note);
    final all = await _repository.recentMessages(
      sessionId,
      limit: planningFetchLimit,
    );
    final lastIdx = all.lastIndexWhere((m) => m.role.inContext);
    final last = lastIdx < 0 ? null : all[lastIdx];
    final previous = lastIdx < 0 ? <ChatMessage>[] : all.sublist(0, lastIdx);
    final userText = last == null ? '' : contextText(last);
    final startIdx = _windowStartId == null
        ? 0
        : previous.indexWhere((m) => m.id == _windowStartId).clamp(0, 1 << 30);
    final plan = planner.planWindow(
      systemPrompt: systemPrompt,
      previous: previous.sublist(startIdx),
      userMessage: userText,
      settings: settings,
    );
    final firstSent = startIdx + plan.firstIndex;
    _windowStartId = firstSent < previous.length
        ? previous[firstSent].id
        : null;

    final provider = _runtime.activeProvider!;
    final buffer = StringBuffer();
    final watch = Stopwatch()..start();
    Duration? firstChunk;
    var chunks = 0;
    var stopReason = GenerationStopReason.completed;
    ImageOffer? offer;
    String? failure;
    try {
      final stream = provider.generate(
        GenerationRequest(
          conversationId: sessionId,
          systemPrompt: systemPrompt,
          history: plan.turns,
          userMessage: userText,
          settings: settings,
        ),
      );
      await for (final event in stream) {
        switch (event) {
          case GenerationChunk(:final text):
            firstChunk ??= watch.elapsed;
            chunks++;
            buffer.write(text);
            final soFar = buffer.toString();
            if (interruptForImage && offer == null && soFar.contains(']]')) {
              offer = ReplyProtocol.leadingImageOffer(soFar);
              if (offer != null) {
                unawaited(provider.cancelGeneration());
              }
            }
            if (offer == null) {
              _setStreaming(ReplyProtocol.strip(soFar, streaming: true));
            }
          case GenerationFinished(:final reason):
            stopReason = reason;
        }
      }
    } on AiProviderException catch (e) {
      failure = e.message;
      if (kDebugMode) debugPrint('Geração falhou: $e');
      stopReason = GenerationStopReason.cancelled;
    } catch (e) {
      failure = 'Erro inesperado durante a geração: $e';
      stopReason = GenerationStopReason.cancelled;
    }
    watch.stop();
    if (failure != null) _error = failure;
    return _Round(
      raw: buffer.toString(),
      cancelled: stopReason == GenerationStopReason.cancelled && offer == null,
      offer: offer,
      failed: failure != null,
      firstChunk: firstChunk,
      total: watch.elapsed,
      chunks: chunks,
    );
  }

  /// Persiste a resposta e aplica o que o Mestre pediu (memória, fundo,
  /// operações do motor). `error` indica que a rodada não deve continuar.
  Future<_Follow> _finish(
    String sessionId,
    String modelId,
    _Round round,
    String note,
  ) async {
    final parsed = ReplyProtocol.parse(round.raw);
    final reply = ReplyProtocol.strip(round.raw, streaming: true).trim();
    if (reply.isNotEmpty) {
      final master = ChatMessage(
        id: newId(),
        sessionId: sessionId,
        role: MessageRole.master,
        content: reply,
        createdAt: DateTime.now(),
        status: round.cancelled
            ? MessageStatus.interrupted
            : MessageStatus.complete,
        modelId: modelId,
        metrics: GenerationMetrics(
          timeToFirstChunk: round.firstChunk,
          totalDuration: round.total,
          chunkCount: round.chunks,
          characterCount: reply.length,
          backend: _runtime.state.activeBackend,
        ),
      );
      await _repository.addMessage(master);
      _messages.add(master);
    } else if (_error == null &&
        !round.cancelled &&
        parsed.tools.isEmpty &&
        parsed.image == null) {
      _error = 'O modelo terminou sem produzir texto. Tente reformular.';
    }
    if (round.cancelled) return const _Follow(error: true);

    // Memória fixa: pontos que o Mestre julgou importantes.
    final fresh = AdventureMemory.newOnly(
      AdventureMemory.extract(round.raw),
      _notes,
    );
    for (final point in fresh) {
      final n = MemoryNote(
        id: newId(),
        sessionId: sessionId,
        text: point,
        createdAt: DateTime.now(),
      );
      await _repository.addMemoryNote(n);
      _notes = [..._notes, n];
    }

    // Fundo: o Mestre pode mudar, a menos que o jogador tenha travado.
    final bg = parsed.background;
    if (bg != null && !(_session?.backgroundLocked ?? false)) {
      await _repository.saveBackground(sessionId, bg);
      _session = await _repository.getSession(sessionId);
    }

    // Operações do motor de regras. Testes, ataques e habilidades viram
    // cartões para o jogador rolar; o resto se aplica na hora.
    var narrateAgain = false;
    final session = _session;
    final character = session?.character;
    final world = worldById(session?.worldId);
    if (character != null && world != null && parsed.tools.isNotEmpty) {
      final immediate = [
        for (final c in parsed.tools)
          if (!ToolExecutor.rolled.contains(c.name)) c,
      ];
      final rolls = [
        for (final c in parsed.tools)
          if (ToolExecutor.rolled.contains(c.name)) c,
      ].take(maxPendingRolls).toList();
      final errors = <String>[];
      if (immediate.isNotEmpty) {
        final state = RpgState(
          world: world,
          character: character,
          combat: session!.combat,
        );
        final run = _tools.run(state, immediate);
        await _repository.saveCharacter(sessionId, character);
        await _repository.saveCombat(sessionId, state.combat);
        _session = await _repository.getSession(sessionId);
        if (run.cards.isNotEmpty) await _addEvent(sessionId, run.cards);
        errors.addAll(run.errors);
        narrateAgain = run.needsNarration;
      }
      var queued = 0;
      for (final call in rolls) {
        final problem = _checkRoll(call);
        if (problem != null) {
          errors.add(problem);
          continue;
        }
        await _addRoll(sessionId, call);
        queued++;
      }
      // Com rolagens na tela, a narração espera o jogador rolar.
      if (queued > 0) narrateAgain = false;
      if (errors.isNotEmpty) await _addSystemNote(sessionId, errors);
    }
    _notify();
    return _Follow(offer: parsed.image, narrateAgain: narrateAgain);
  }

  // ---- rolagens do jogador ----

  /// Máximo de cartões de rolagem por resposta do Mestre.
  static const int maxPendingRolls = 3;

  /// Cartões de rolagem esperando o jogador.
  List<ChatMessage> get pendingRolls => [
    for (final m in _messages)
      if (m.role == MessageRole.roll) m,
  ];

  /// Verifica o que dá para saber antes de pôr o cartão na tela.
  String? _checkRoll(ToolCall c) {
    final session = _session;
    if (c.name == 'TESTE' && findSkill(c.arg(0)) == null) {
      return 'Não aplicado (TESTE): perícia inexistente "${c.arg(0)}".';
    }
    if (c.name != 'TESTE' && session?.combat == null) {
      return 'Não aplicado (${c.name}): não há combate em andamento.';
    }
    return null;
  }

  Future<void> _addRoll(String sessionId, ToolCall c) async {
    final m = ChatMessage(
      id: newId(),
      sessionId: sessionId,
      role: MessageRole.roll,
      content: [c.name, ...c.args].join('|'),
      createdAt: DateTime.now(),
    );
    await _repository.addMessage(m);
    _messages.add(m);
  }

  Future<void> _addEvent(String sessionId, List<String> cards) async {
    final event = ChatMessage(
      id: newId(),
      sessionId: sessionId,
      role: MessageRole.event,
      content: cards.join('\n'),
      createdAt: DateTime.now(),
    );
    await _repository.addMessage(event);
    _messages.add(event);
  }

  /// Aviso silencioso ao Mestre (não aparece na tela nem gera narração).
  Future<void> _addSystemNote(String sessionId, List<String> errors) async {
    final note = ChatMessage(
      id: newId(),
      sessionId: sessionId,
      role: MessageRole.system,
      content:
          '[Sistema] ${errors.join(' ')} Não repita estas operações e '
          'continue a narrar.',
      createdAt: DateTime.now(),
    );
    await _repository.addMessage(note);
    _messages.add(note);
  }

  /// Descarta cartões de rolagem que o jogador ignorou.
  Future<void> _dropPendingRolls() async {
    final stale = pendingRolls;
    if (stale.isEmpty) return;
    for (final m in stale) {
      await _repository.deleteMessage(m.id);
    }
    _messages.removeWhere((m) => m.role == MessageRole.roll);
  }

  /// O jogador tocou em "Rolar": o motor executa a operação. Quando era a
  /// última rolagem pendente, o Mestre narra o desfecho.
  Future<bool> rollPending(String messageId) async {
    final id = _sessionId;
    final session = _session;
    final character = session?.character;
    final world = worldById(session?.worldId);
    if (id == null || character == null || world == null || isBusy) {
      return false;
    }
    final index = _messages.indexWhere(
      (m) => m.id == messageId && m.role == MessageRole.roll,
    );
    if (index < 0) return false;
    final roll = _messages[index];
    final parts = roll.content.split('|');
    final call = ToolCall(parts.first, parts.sublist(1));

    final model = _runtime.selectedModel;
    if (model == null) return false;
    await _repository.deleteMessage(roll.id);
    _messages.removeAt(index);

    final state = RpgState(
      world: world,
      character: character,
      combat: session!.combat,
    );
    final run = _tools.run(state, [call]);
    await _repository.saveCharacter(id, character);
    await _repository.saveCombat(id, state.combat);
    _session = await _repository.getSession(id);
    if (run.cards.isNotEmpty) await _addEvent(id, run.cards);
    if (run.errors.isNotEmpty) await _addSystemNote(id, run.errors);
    _notify();

    final more = pendingRolls.isNotEmpty;
    if (more || !run.needsNarration) return true;
    if (!await _prepare()) return true;
    await _runTurn(id, model.id);
    return true;
  }

  /// Liga ou desliga o modo direto desta mesa.
  Future<void> setDirectMode(bool value) async {
    final id = _sessionId;
    if (id == null) return;
    await _repository.setDirectMode(id, value);
    _session = await _repository.getSession(id);
    _notify();
  }

  // ---- imagens ----

  /// Pergunta, gera e registra a imagem. Devolve a nota para o Mestre sobre o
  /// que aconteceu.
  Future<String> _imageFlow(
    String sessionId,
    ImageOffer offer, {
    bool postHoc = false,
  }) async {
    final service = images;
    if (service == null || !service.available) return _noteUnavailable;
    final ask = askImagePermission;
    final allowed = ask == null ? false : await ask(offer.kind);
    if (!allowed) return _noteDeclined;

    _phase = ChatPhase.generatingImage;
    _pendingImage = offer.kind;
    _setStreaming('');
    _notify();
    try {
      if (offer.style != null && (_session?.imageStyle ?? '').isEmpty) {
        await _repository.saveImageStyle(sessionId, offer.style);
        _session = await _repository.getSession(sessionId);
      }
      final prompt = ImagePrompt.compose(
        kind: offer.kind,
        description: offer.description,
        style: _session?.imageStyle ?? offer.style,
      );
      final image = await service.generate(
        sessionId: sessionId,
        kind: offer.kind,
        prompt: prompt,
      );
      final message = ChatMessage(
        id: newId(),
        sessionId: sessionId,
        role: MessageRole.image,
        content: image.id,
        createdAt: DateTime.now(),
      );
      await _repository.addMessage(message);
      _imagesById[image.id] = image;
      _messages.add(message);
      return _noteShown;
    } on ImageGenerationFailure catch (e) {
      _error = e.message;
      return _noteFailed;
    } catch (e) {
      _error = 'Não foi possível gerar a imagem: $e';
      return _noteFailed;
    } finally {
      _pendingImage = null;
      _notify();
    }
  }

  static const String _noteShown =
      'O app já mostrou ao jogador a imagem que você pediu. Continue a '
      'narração a partir dela e não escreva [[IMAGEM]] nesta resposta.';
  static const String _noteDeclined =
      'O jogador não quis a imagem. Narre normalmente e não escreva '
      '[[IMAGEM]] nesta resposta.';
  static const String _noteFailed =
      'A imagem não pôde ser gerada. Narre normalmente e não escreva '
      '[[IMAGEM]] nesta resposta.';
  static const String _noteUnavailable =
      'Imagens não estão disponíveis. Narre normalmente e não escreva '
      '[[IMAGEM]].';

  Future<void> deleteImage(CampaignImage image) async {
    await images?.remove(image);
    _imagesById.remove(image.id);
    final ch = _session?.character;
    if (ch != null && ch.portraitImageId == image.id && _sessionId != null) {
      ch.portraitImageId = null;
      await _repository.saveCharacter(_sessionId!, ch);
    }
    _messages.removeWhere(
      (m) => m.role == MessageRole.image && m.content == image.id,
    );
    _notify();
  }

  /// Gera o retrato do personagem (a pedido do jogador, sem pergunta) e o
  /// usa como foto da ficha. Fica na galeria da campanha.
  Future<bool> generatePortrait() async {
    final id = _sessionId;
    final character = _session?.character;
    final service = images;
    if (id == null || character == null || service == null || isBusy) {
      return false;
    }
    if (!service.available) {
      _error = 'O gerador de imagens está desligado ou não está instalado.';
      _notify();
      return false;
    }
    if (!await _prepare()) return false;
    _portraitLoading = true;
    _notify();
    try {
      var description = await _oneShot(
        'retrato-$id',
        'Descreva em inglês, em uma frase de até 25 palavras, a aparência '
            'visual de um personagem de RPG para um gerador de imagens. '
            'Responda só com a frase.',
        '${character.className}. ${character.appearance}',
      );
      description = ReplyProtocol.strip(description).replaceAll('\n', ' ');
      if (description.length < 8) {
        description = '${character.className} ${character.appearance}'.trim();
      }
      if (description.length > ReplyProtocol.maxImageDescription) {
        description = description.substring(
          0,
          ReplyProtocol.maxImageDescription,
        );
      }
      final image = await service.generate(
        sessionId: id,
        kind: ImageKind.figure,
        prompt: ImagePrompt.compose(
          kind: ImageKind.figure,
          description: description,
          style: _session?.imageStyle ?? 'dark fantasy illustration',
        ),
      );
      _imagesById[image.id] = image;
      character.portraitImageId = image.id;
      await _repository.saveCharacter(id, character);
      _session = await _repository.getSession(id);
      return true;
    } on ImageGenerationFailure catch (e) {
      _error = e.message;
      return false;
    } on AiProviderException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _portraitLoading = false;
      _runtime.touch();
      _notify();
    }
  }

  /// Usa uma imagem da galeria como foto da ficha (nulo remove).
  Future<void> setPortrait(String? imageId) async {
    final id = _sessionId;
    final character = _session?.character;
    if (id == null || character == null) return;
    character.portraitImageId = imageId;
    await _repository.saveCharacter(id, character);
    _session = await _repository.getSession(id);
    _notify();
  }

  /// Uma chamada isolada ao modelo, fora do chat da campanha.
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

  // ---- fundo ----

  /// Pede ao modelo um fundo para a descrição do jogador. Não passa pelo chat.
  Future<bool> requestBackground(String description) async {
    final id = _sessionId;
    final text = description.trim();
    if (id == null || text.isEmpty || isBusy) return false;
    if (!await _prepare()) return false;
    _backgroundLoading = true;
    _notify();
    try {
      final spec = ReplyProtocol.parse(
        await _oneShot('fundo-$id', _backgroundOnlyPrompt, text),
      ).background;
      if (spec == null) {
        _error = 'Não foi possível criar um fundo com essa descrição.';
        return false;
      }
      await _repository.saveBackground(id, spec);
      _session = await _repository.getSession(id);
      return true;
    } on AiProviderException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _backgroundLoading = false;
      _runtime.touch();
      _notify();
    }
  }

  static final String _backgroundOnlyPrompt =
      'Você escolhe o fundo visual de um chat de RPG. Responda SOMENTE com '
      'uma linha neste formato: [[FUNDO: #corDeFundoEscura | #corDeDestaque | '
      'motivo1, motivo2, motivo3]]. A cor de fundo deve ser escura. Motivos '
      'permitidos: ${backgroundMotifs.join(', ')}.';

  Future<void> toggleBackgroundLock() async {
    final id = _sessionId;
    final s = _session;
    if (id == null || s == null) return;
    await _repository.setBackgroundLocked(id, !s.backgroundLocked);
    _session = await _repository.getSession(id);
    _notify();
  }

  // ---- demais ações ----

  Future<void> stop() async {
    if (_phase == ChatPhase.generating) {
      await _runtime.activeProvider?.cancelGeneration();
    } else if (_phase == ChatPhase.generatingImage) {
      await images?.cancel();
    }
  }

  Future<void> addNote(String text) async {
    final id = _sessionId;
    final t = text.trim();
    if (id == null || t.isEmpty) return;
    final note = MemoryNote(
      id: newId(),
      sessionId: id,
      text: t.length <= AdventureMemory.maxNoteChars
          ? t
          : t.substring(0, AdventureMemory.maxNoteChars),
      createdAt: DateTime.now(),
      source: MemoryNoteSource.user,
    );
    await _repository.addMemoryNote(note);
    _notes = [..._notes, note];
    _notify();
    unawaited(refreshContextUsage());
  }

  Future<void> editNote(MemoryNote note, String text) async {
    final t = text.trim();
    if (t.isEmpty) return;
    await _repository.updateMemoryNote(note.id, t);
    _notes = [
      for (final n in _notes) n.id == note.id ? n.copyWith(text: t) : n,
    ];
    _notify();
    unawaited(refreshContextUsage());
  }

  Future<void> deleteNote(MemoryNote note) async {
    await _repository.deleteMemoryNote(note.id);
    _notes = [
      for (final n in _notes)
        if (n.id != note.id) n,
    ];
    _notify();
    unawaited(refreshContextUsage());
  }

  Future<void> rename(String title) async {
    final id = _sessionId;
    final t = title.trim();
    if (id == null || t.isEmpty) return;
    await _repository.renameSession(id, t);
    _session = await _repository.getSession(id);
    _notify();
  }

  Future<void> deleteSession() async {
    final id = _sessionId;
    if (id == null) return;
    await _runtime.activeProvider?.resetConversation();
    await _repository.deleteSession(id);
    await images?.deleteCampaignFiles(id);
  }

  PromptTemplate _promptForSession() {
    final s = _session;
    return PromptRegistry.find(s?.promptId, s?.promptVersion) ??
        (s?.isRpg ?? false
            ? PromptRegistry.gameMasterRpgV2
            : PromptRegistry.current);
  }

  /// Prompt de sistema completo: texto fixo, mundo e ficha (campanhas com
  /// regras), estilo das imagens, memória fixa e a nota desta geração.
  String _systemPrompt(PromptTemplate prompt, String note) {
    final s = _session;
    final compact = _runtime.settings.contextTokens < compactBelowTokens;
    var base = compact ? (prompt.compactText ?? prompt.text) : prompt.text;
    final world = worldById(s?.worldId);
    final character = s?.character;
    if (world != null && character != null) {
      base = RpgPrompt.compose(
        base: base,
        worldText: s!.worldDoc ?? world.promptSummary(),
        character: character,
        plan: s.storyPlan,
        combat: s.combat,
      );
    }
    if (s?.directMode ?? false) base += '\n\n${RpgPrompt.directModeText}';
    final style = s?.imageStyle;
    if (style != null && style.isNotEmpty) {
      base +=
          '\n\nEstilo visual das imagens desta campanha: $style. '
          'Use o mesmo estilo ao pedir novas imagens.';
    }
    final withMemory = AdventureMemory.compose(
      base: base,
      notes: _notes,
      contextTokens: _runtime.settings.contextTokens,
      planner: planner,
    );
    return note.isEmpty ? withMemory : '$withMemory\n\n$note';
  }

  static String _titleFrom(String text) {
    final line = text.split('\n').first.trim();
    return line.length <= 48 ? line : '${line.substring(0, 47)}…';
  }

  void _setStreaming(String text) {
    if (!_disposed) streamingText.value = text;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    // Sair da tela interrompe a resposta; o trecho já gerado é salvo.
    if (_phase == ChatPhase.generating) {
      unawaited(_runtime.activeProvider?.cancelGeneration());
    } else if (_phase == ChatPhase.generatingImage) {
      unawaited(images?.cancel() ?? Future.value());
    }
    streamingText.dispose();
    super.dispose();
  }
}

class _Round {
  const _Round({
    required this.raw,
    required this.cancelled,
    required this.offer,
    required this.failed,
    required this.firstChunk,
    required this.total,
    required this.chunks,
  });

  final String raw;
  final bool cancelled;
  final ImageOffer? offer;
  final bool failed;
  final Duration? firstChunk;
  final Duration total;
  final int chunks;
}

class _Follow {
  const _Follow({this.error = false, this.offer, this.narrateAgain = false});

  final bool error;
  final ImageOffer? offer;
  final bool narrateAgain;
}
