import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/message_rules.dart';

// ============================================================================
// Providers de la messagerie (zone E). Lectures Firestore en temps réel,
// écritures par le repository (API).
// ============================================================================

/// Index uid → profil, pour les noms et avatars des participants.
final usersByIdProvider = Provider<Map<String, AppUser>>((ref) {
  final users = ref.watch(allUsersProvider).value ?? const <AppUser>[];
  return {for (final u in users) u.uid: u};
});

/// Une conversation, en temps réel (`null` si elle n'existe pas ou plus).
final conversationProvider = StreamProvider.autoDispose.family<Conversation?, String>(
  (ref, id) => ref.watch(conversationRepositoryProvider).watchConversation(id),
);

/// Nombre de messages chargés par conversation (MSG-11 : pages de 30).
class MessagesLimit extends Notifier<int> {
  MessagesLimit(this.conversationId);

  final String conversationId;

  @override
  int build() => messagesPageSize;

  /// Charge la page suivante (messages plus anciens).
  void loadMore() => state += messagesPageSize;
}

final messagesLimitProvider = NotifierProvider.autoDispose.family<MessagesLimit, int, String>(
  MessagesLimit.new,
);

/// Messages d'une conversation, du plus récent au plus ancien.
final messagesProvider = StreamProvider.autoDispose.family<List<Message>, String>((ref, id) {
  final limit = ref.watch(messagesLimitProvider(id));
  return ref.watch(conversationRepositoryProvider).watchMessages(id, limit: limit);
});

/// Texte du champ de recherche de la liste des conversations.
class ConversationQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final conversationQueryProvider = NotifierProvider<ConversationQuery, String>(ConversationQuery.new);

/// Liste filtrée par la recherche (MSG-06). Reste un `AsyncValue` pour
/// garder les états chargement / erreur de Firestore.
final filteredConversationsProvider = Provider<AsyncValue<List<Conversation>>>((ref) {
  final uid = ref.watch(currentUidProvider) ?? '';
  final query = ref.watch(conversationQueryProvider);
  final users = ref.watch(usersByIdProvider);
  return ref
      .watch(myConversationsProvider)
      .whenData((list) => list.where((c) => conversationMatches(c, query, users, uid)).toList());
});

/// Marque la conversation comme lue (MSG-09) dès qu'elle est ouverte et à
/// chaque nouveau message d'un autre, tant que l'écran l'écoute.
///
/// On ne renvoie pas la même demande deux fois : [_requestedFor] retient la
/// date du dernier message pour lequel on a déjà appelé l'API.
final autoMarkReadProvider = Provider.autoDispose.family<void, String>((ref, id) {
  DateTime? requestedFor;
  ref.listen<AsyncValue<Conversation?>>(conversationProvider(id), (_, next) {
    final conversation = next.value;
    final uid = ref.read(currentUidProvider);
    if (conversation == null || uid == null || !conversation.isUnreadFor(uid)) return;
    final at = conversation.lastMessage?.createdAt;
    if (at != null && at == requestedFor) return;
    requestedFor = at;
    // Échec (hors ligne…) : sans gravité, on réessaiera au prochain message.
    unawaited(ref.read(conversationRepositoryProvider).markRead(id).catchError((_) {}));
  }, fireImmediately: true);
});

/// Envoi des messages d'une conversation (texte, emoji). L'état est
/// l'issue du dernier envoi : `AsyncData` (ok), `AsyncLoading`, `AsyncError`.
/// En cas d'échec (hors ligne, MSG-15), [lastFailed] permet de réessayer.
class ChatSender extends Notifier<AsyncValue<void>> {
  ChatSender(this.conversationId);

  final String conversationId;

  /// Dernier message qui n'a pas pu partir (bouton Réessayer).
  MessageDraft? lastFailed;

  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Retourne `true` si le message est parti.
  Future<bool> send(MessageDraft draft) async {
    state = const AsyncLoading();
    try {
      await ref.read(conversationRepositoryProvider).send(conversationId, draft);
      lastFailed = null;
      state = const AsyncData(null);
      return true;
    } catch (error, stack) {
      lastFailed = draft;
      state = AsyncError(error, stack);
      return false;
    }
  }

  Future<bool> retry() async {
    final draft = lastFailed;
    return draft == null ? true : send(draft);
  }

  void dismissError() => state = const AsyncData(null);
}

final chatSenderProvider = NotifierProvider.autoDispose.family<ChatSender, AsyncValue<void>, String>(
  ChatSender.new,
);

/// Quitter un groupe (décision 25).
final leaveConversationProvider = Provider<Future<void> Function(String)>(
  (ref) => (id) => ref.read(conversationRepositoryProvider).leave(id),
);
