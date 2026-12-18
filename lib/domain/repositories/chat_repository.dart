import '../../engine/character.dart';
import '../../engine/combat.dart';
import '../entities/background_spec.dart';
import '../entities/campaign_image.dart';
import '../entities/chat_message.dart';
import '../entities/chat_session.dart';
import '../entities/memory_note.dart';

abstract interface class ChatRepository {
  Stream<List<ChatSession>> watchSessions({int limit = 50});
  Future<ChatSession?> getSession(String id);
  Future<ChatSession> createSession({
    required String title,
    String? modelId,
    String? promptId,
    int? promptVersion,
    String? worldId,
    Character? character,
    String? worldDoc,
    String? storyPlan,
    SetupStatus setupStatus = SetupStatus.ready,
    int setupStep = 0,
    String? setupInput,
  });
  Future<void> renameSession(String id, String title);
  Future<void> deleteSession(String id);

  /// Mensagens mais recentes, em ordem cronológica. [limit] evita carregar o
  /// histórico inteiro de conversas longas.
  Future<List<ChatMessage>> recentMessages(String sessionId, {int limit = 100});

  /// Mensagens anteriores a [before], em ordem cronológica.
  Future<List<ChatMessage>> messagesBefore(
    String sessionId,
    DateTime before, {
    int limit = 100,
  });

  Future<int> countMessages(String sessionId);

  /// Persiste a mensagem e atualiza `updatedAt` (e o modelo) da sessão.
  Future<void> addMessage(ChatMessage message);

  /// Remove uma mensagem (por exemplo, uma rolagem pendente já resolvida).
  Future<void> deleteMessage(String messageId);

  /// Pontos importantes da aventura, do mais antigo ao mais novo.
  Future<List<MemoryNote>> memoryNotes(String sessionId);
  Future<void> addMemoryNote(MemoryNote note);
  Future<void> updateMemoryNote(String id, String text);
  Future<void> deleteMemoryNote(String id);

  // Estado da campanha.
  Future<void> saveWorldDoc(String sessionId, String? doc);
  Future<void> saveStoryPlan(String sessionId, String? plan);
  Future<void> setDirectMode(String sessionId, bool value);

  /// Campanhas que ficaram "criando" quando o app foi encerrado passam a
  /// "falhou" (podem ser refeitas).
  Future<void> failStaleSetups();

  /// Etapa e situação da criação da campanha.
  Future<void> saveSetup(
    String sessionId, {
    required SetupStatus status,
    required int step,
    String? error,
  });
  Future<void> saveBackground(String sessionId, BackgroundSpec? spec);
  Future<void> setBackgroundLocked(String sessionId, bool locked);
  Future<void> saveImageStyle(String sessionId, String? style);
  Future<void> saveCharacter(String sessionId, Character character);
  Future<void> saveCombat(String sessionId, Combat? combat);

  // Imagens da campanha (os arquivos ficam no `ImageStorage`).
  /// Da mais recente para a mais antiga.
  Future<List<CampaignImage>> images(String sessionId);
  Future<void> addImage(CampaignImage image);

  /// Remove o registro e a mensagem de imagem do chat.
  Future<void> deleteImage(String imageId);

  // Rascunho da barra de escrita. `sessionId` nulo = campanha ainda não criada.
  Future<String> loadDraft(String? sessionId);
  Future<void> saveDraft(String? sessionId, String text);
}
