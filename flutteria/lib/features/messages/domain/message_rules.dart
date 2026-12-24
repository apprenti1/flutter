import '../../../domain/entities/entities.dart';
import '../../../domain/usecases/usecases.dart';

/// Règles de la messagerie, en fonctions pures (testées sans Flutter ni Firebase).

/// Groupe si marqué comme tel ou à plus de 2 participants.
bool isGroupConversation(Conversation c) => c.isGroup || c.participants.length > 2;

/// Nombre de messages non lus pour [uid] parmi [messages] (MSG-07) :
/// un message est non lu s'il vient d'un autre et date d'après
/// `lastReadAt[uid]` (absent = jamais lu).
int unreadMessageCount(Conversation c, List<Message> messages, String uid) {
  final readAt = c.lastReadAt[uid];
  return messages.where((m) {
    if (m.from == uid) return false;
    final at = m.createdAt;
    if (readAt == null) return true;
    return at != null && at.isAfter(readAt);
  }).length;
}

/// Ce qu'on affiche sous mon dernier message (MSG-08).
sealed class SeenStatus {
  const SeenStatus();
}

/// Personne ne l'a encore lu (affiché seulement s'il est le tout dernier message).
final class SeenNobody extends SeenStatus {
  const SeenNobody();
}

/// 1-à-1 : l'autre l'a lu (« Vu »).
final class SeenByOther extends SeenStatus {
  const SeenByOther();
}

/// Groupe : lu par [count] membres (« Vu par n »).
final class SeenByMany extends SeenStatus {
  const SeenByMany(this.count);
  final int count;
}

/// Le dernier message envoyé par [uid] dans [messages] (dans n'importe quel ordre).
Message? myLastMessage(List<Message> messages, String uid) {
  Message? last;
  for (final m in messages) {
    if (m.from != uid || m.createdAt == null) continue;
    if (last == null || m.createdAt!.isAfter(last.createdAt!)) last = m;
  }
  return last;
}

/// Statut « Vu » de mon dernier message : un autre l'a lu si
/// `lastReadAt[autre] >= createdAt` (borne incluse, MSG-08).
SeenStatus seenStatus(Conversation c, Message myLast, String uid) {
  final sentAt = myLast.createdAt;
  if (sentAt == null) return const SeenNobody();
  final readers = c.participants.where((p) => p != uid && c.isSeenBy(p, sentAt)).length;
  if (readers == 0) return const SeenNobody();
  return isGroupConversation(c) ? SeenByMany(readers) : const SeenByOther();
}

/// Nom affiché d'une conversation : nom du groupe, sinon prénoms des autres
/// (groupe sans nom) ou nom de l'autre personne (1-à-1).
String conversationTitle(Conversation c, Map<String, AppUser> users, String uid) {
  final name = c.name?.trim();
  if (name != null && name.isNotEmpty) return name;
  final others = c.participants.where((p) => p != uid).toList();
  if (others.isEmpty) return users[uid]?.displayName ?? '';
  if (!isGroupConversation(c)) return users[others.first]?.displayName ?? others.first;
  return others.map((p) => firstName(users[p]?.displayName ?? p)).join(', ');
}

String firstName(String displayName) => displayName.trim().split(' ').first;

/// Recherche dans la liste (MSG-06) : nom de la conversation ou pseudo / nom
/// d'un participant, sans accents ni majuscules.
bool conversationMatches(Conversation c, String query, Map<String, AppUser> users, String uid) {
  final q = normalizeForSearch(query.trim());
  if (q.isEmpty) return true;
  if (normalizeForSearch(conversationTitle(c, users, uid)).contains(q)) return true;
  return c.participants.any((p) {
    final u = users[p];
    return u != null &&
        (normalizeForSearch(u.handle).contains(q) || normalizeForSearch(u.displayName).contains(q));
  });
}

/// Regroupement des bulles : l'avatar et le nom de l'expéditeur ne sont
/// affichés qu'en tête d'une série de messages du même auteur.
/// [previous] est le message affiché juste au-dessus (plus ancien).
bool startsRun(Message message, Message? previous) =>
    previous == null || previous.from != message.from || startsNewTimeBlock(message, previous);

/// Séparateur de date quand plus de 30 min séparent deux messages (maquette desktop).
bool startsNewTimeBlock(Message message, Message? previous) {
  final a = previous?.createdAt;
  final b = message.createdAt;
  if (previous == null) return true;
  if (a == null || b == null) return false;
  return b.difference(a).inMinutes > 30;
}

/// Un message fait seulement d'1 à 3 emoji s'affiche en grand, sans bulle.
bool isEmojiOnly(String text) {
  final t = text.trim();
  if (t.isEmpty || t.runes.length > 8) return false;
  // Aucun caractère « texte » : lettres, chiffres, ponctuation ASCII.
  return !RegExp(r'[\p{L}\p{N}\p{P}]', unicode: true).hasMatch(t);
}

/// Emoji rapides de la conversation (MSG-13).
const quickEmojis = ['❤️', '😂', '🔥', '👍', '😍', '🙏'];

/// Longueur maximale d'un message texte (MSG-03).
const maxMessageLength = 1000;

/// Taille d'une page de messages (MSG-11).
const messagesPageSize = 30;

/// Groupe : 3 à 20 participants, moi compris (MSG-02).
const maxGroupOthers = 19;

/// Longueur maximale du nom de groupe (MSG-02).
const maxGroupNameLength = 50;

/// Erreur de saisie du formulaire « Nouvelle conversation ».
enum NewConversationError { noneSelected, tooMany, nameRequired, nameTooLong }

/// Valide le choix des personnes et le nom (MSG-01, MSG-02) ; `null` = valide.
NewConversationError? validateNewConversation(Set<String> selected, String name) {
  if (selected.isEmpty) return NewConversationError.noneSelected;
  if (selected.length > maxGroupOthers) return NewConversationError.tooMany;
  if (selected.length >= 2) {
    final n = name.trim();
    if (n.isEmpty) return NewConversationError.nameRequired;
    if (n.length > maxGroupNameLength) return NewConversationError.nameTooLong;
  }
  return null;
}
