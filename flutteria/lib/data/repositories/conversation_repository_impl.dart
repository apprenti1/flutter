import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/conversation_repository.dart';
import '../datasources/collections.dart';
import '../dtos/conversation_dto.dart';

/// `watchConversations` est fourni par la fondation (pastille Messages).
/// TODO(zone E · Messages) : implémenter le reste.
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
  Stream<Conversation?> watchConversation(String conversationId) =>
      throw UnimplementedError('Zone E : ConversationRepository.watchConversation');

  @override
  Stream<List<Message>> watchMessages(String conversationId, {int limit = 30}) =>
      throw UnimplementedError('Zone E : ConversationRepository.watchMessages');

  @override
  Future<String> create(List<String> participantIds, {String? name}) =>
      throw UnimplementedError('Zone E : ConversationRepository.create');

  @override
  Future<String> send(String conversationId, MessageDraft draft) =>
      throw UnimplementedError('Zone E : ConversationRepository.send');

  @override
  Future<void> markRead(String conversationId) =>
      throw UnimplementedError('Zone E : ConversationRepository.markRead');

  @override
  Future<void> leave(String conversationId) =>
      throw UnimplementedError('Zone E : ConversationRepository.leave');
}
