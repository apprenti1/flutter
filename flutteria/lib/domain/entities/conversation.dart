import 'value_equality.dart';

/// Aperçu du dernier message d'une conversation.
class LastMessage with ValueEquality {
  const LastMessage({required this.preview, required this.from, this.createdAt});

  final String preview;
  final String from;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [preview, from, createdAt];
}

/// Conversation 1-à-1 ou de groupe `conversations/{id}` (§2.6).
class Conversation with ValueEquality {
  const Conversation({
    required this.id,
    required this.participants,
    this.isGroup = false,
    this.name,
    this.lastReadAt = const {},
    this.lastMessage,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final List<String> participants;
  final bool isGroup;
  final String? name;

  /// Dernier passage de chaque participant (uid → date).
  final Map<String, DateTime> lastReadAt;
  final LastMessage? lastMessage;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Non lue pour [uid] si le dernier message vient d'un autre et date
  /// d'après son dernier passage (MSG-07, appliqué au dernier message).
  bool isUnreadFor(String uid) {
    final last = lastMessage;
    if (last == null || last.from == uid) return false;
    final readAt = lastReadAt[uid];
    final sentAt = last.createdAt;
    if (readAt == null) return true;
    if (sentAt == null) return false;
    return sentAt.isAfter(readAt);
  }

  /// « Vu » (1-à-1) : l'autre participant a lu après [sentAt] (borne incluse, MSG-08).
  bool isSeenBy(String otherUid, DateTime sentAt) {
    final readAt = lastReadAt[otherUid];
    return readAt != null && !readAt.isBefore(sentAt);
  }

  /// L'autre participant d'un 1-à-1.
  String? otherParticipant(String uid) =>
      participants.firstWhere((p) => p != uid, orElse: () => uid);

  Conversation copyWith({
    List<String>? participants,
    String? name,
    Map<String, DateTime>? lastReadAt,
    LastMessage? lastMessage,
  }) => Conversation(
    id: id,
    participants: participants ?? this.participants,
    isGroup: isGroup,
    name: name ?? this.name,
    lastReadAt: lastReadAt ?? this.lastReadAt,
    lastMessage: lastMessage ?? this.lastMessage,
    createdBy: createdBy,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  @override
  List<Object?> get props =>
      [id, participants, isGroup, name, lastReadAt, lastMessage, createdBy, createdAt, updatedAt];
}

enum MessageKind { text, spot, post }

/// Message `conversations/{id}/messages/{mid}` : texte, spot ou post partagé.
class Message with ValueEquality {
  const Message({
    required this.id,
    required this.from,
    this.text,
    this.spotId,
    this.postId,
    this.createdAt,
  });

  final String id;
  final String from;
  final String? text;
  final String? spotId;
  final String? postId;
  final DateTime? createdAt;

  MessageKind get kind => spotId != null
      ? MessageKind.spot
      : postId != null
      ? MessageKind.post
      : MessageKind.text;

  Message copyWith({String? text}) => Message(
    id: id,
    from: from,
    text: text ?? this.text,
    spotId: spotId,
    postId: postId,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [id, from, text, spotId, postId, createdAt];
}

/// Contenu d'un message à envoyer : exactement un des trois champs (MSG-03).
class MessageDraft with ValueEquality {
  const MessageDraft.text(String this.text) : spotId = null, postId = null;
  const MessageDraft.spot(String this.spotId) : text = null, postId = null;
  const MessageDraft.post(String this.postId) : text = null, spotId = null;

  final String? text;
  final String? spotId;
  final String? postId;

  Map<String, dynamic> toJson() => {
    if (text != null) 'text': text,
    if (spotId != null) 'spotId': spotId,
    if (postId != null) 'postId': postId,
  };

  @override
  List<Object?> get props => [text, spotId, postId];
}
