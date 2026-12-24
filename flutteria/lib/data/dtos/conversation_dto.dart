import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/entities.dart';
import 'read_helpers.dart';

/// `conversations/{id}` et `conversations/{id}/messages/{mid}`.
class ConversationDto {
  const ConversationDto._();

  static Conversation fromFirestore(DocumentSnapshot<Json> doc) {
    final d = doc.data() ?? const {};
    final last = d['lastMessage'];
    return Conversation(
      id: doc.id,
      participants: readStringList(d['participants']),
      isGroup: d['isGroup'] == true,
      name: d['name'] as String?,
      lastReadAt: {
        for (final e in readMap(d['lastReadAt']).entries)
          if (readDate(e.value) != null) e.key: readDate(e.value)!,
      },
      lastMessage: last is Map
          ? LastMessage(
              preview: readString(last['preview']),
              from: readString(last['from']),
              createdAt: readDate(last['createdAt']),
            )
          : null,
      createdBy: d['createdBy'] as String?,
      createdAt: readDate(d['createdAt']),
      updatedAt: readDate(d['updatedAt']),
    );
  }

  static Message message(DocumentSnapshot<Json> doc) {
    final d = doc.data() ?? const {};
    return Message(
      id: doc.id,
      from: readString(d['from']),
      text: d['text'] as String?,
      spotId: d['spotId'] as String?,
      postId: d['postId'] as String?,
      createdAt: readDate(d['createdAt']),
    );
  }
}
