import '../entities/entities.dart';

/// Messagerie : lecture Firestore, écriture par l'API (§3.20, zone E).
abstract interface class ConversationRepository {
  /// Conversations de [uid], `lastMessage.createdAt` décroissant (MSG-06).
  Stream<List<Conversation>> watchConversations(String uid);

  Stream<Conversation?> watchConversation(String conversationId);

  /// Messages, du plus récent au plus ancien (MSG-11).
  Stream<List<Message>> watchMessages(String conversationId, {int limit = 30});

  /// `POST /conversations` → id (1-à-1 existant ou nouveau, groupe nommé).
  Future<String> create(List<String> participantIds, {String? name});

  /// `POST /conversations/{id}/messages` → id.
  Future<String> send(String conversationId, MessageDraft draft);

  /// `POST /conversations/{id}/read` (MSG-09).
  Future<void> markRead(String conversationId);

  /// `POST /conversations/{id}/leave` : quitter un groupe (décision 25).
  Future<void> leave(String conversationId);
}
