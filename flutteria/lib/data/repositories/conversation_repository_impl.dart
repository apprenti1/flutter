import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/conversation_repository.dart';
import '../datasources/collections.dart';
import '../dtos/conversation_dto.dart';

/// Messagerie : lectures en temps réel dans Firestore, écritures par l'API.
///
/// `watchConversations` vient de la fondation (pastille Messages) ; le reste
/// est la zone E.
class ConversationRepositoryImpl implements ConversationRepository {
  ConversationRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  @override
  Stream<List<Conversation>> watchConversations(String uid) => col.conversations
      .where('participants', arrayContains: uid)
      .snapshots()
      .map((snap) {
        final list = snap.docs.map(ConversationDto.fromFirestore).toList();
        // Tri côté app (MSG-06) : évite un index composite.
        DateTime at(Conversation c) => c.lastMessage?.createdAt ?? c.updatedAt ?? DateTime(0);
        list.sort((a, b) => at(b).compareTo(at(a)));
        return list;
      });

  @override
  Stream<Conversation?> watchConversation(String conversationId) => col.conversations
      .doc(conversationId)
      .snapshots()
      .map((doc) => doc.exists ? ConversationDto.fromFirestore(doc) : null);

  /// Les [limit] messages les plus récents, du plus récent au plus ancien
  /// (MSG-11). L'écran les affiche dans une liste inversée : le plus récent
  /// en bas, et « charger plus » augmente [limit] de 30.
  @override
  Stream<List<Message>> watchMessages(String conversationId, {int limit = 30}) => col
      .messages(conversationId)
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((snap) => snap.docs.map(ConversationDto.message).toList());

  /// `POST /conversations` : l'API ajoute l'utilisateur connecté elle-même.
  /// 1 personne → 1-à-1 `dm_…` (retrouvé s'il existe), 2 et plus → groupe.
  @override
  Future<String> create(List<String> participantIds, {String? name}) async {
    final json = await api.post('/conversations', body: {
      'participantIds': participantIds,
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
    });
    return (json as Map)['id'] as String;
  }

  @override
  Future<String> send(String conversationId, MessageDraft draft) async {
    final json = await api.post('/conversations/$conversationId/messages', body: draft.toJson());
    return (json as Map)['id'] as String;
  }

  @override
  Future<void> markRead(String conversationId) => api.post('/conversations/$conversationId/read');

  @override
  Future<void> leave(String conversationId) => api.post('/conversations/$conversationId/leave');
}
