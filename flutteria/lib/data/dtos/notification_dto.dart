import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/entities.dart';
import 'read_helpers.dart';

/// `users/{uid}/notifications/{id}`. Un type inconnu donne `null` (ignoré).
class NotificationDto {
  const NotificationDto._();

  static AppNotification? fromFirestore(DocumentSnapshot<Json> doc) {
    final d = doc.data() ?? const {};
    final type = NotificationType.fromWire(d['type'] as String?);
    if (type == null) return null;
    return AppNotification(
      id: doc.id,
      type: type,
      actorId: d['actorId'] as String?,
      postId: d['postId'] as String?,
      spotId: d['spotId'] as String?,
      text: d['text'] as String?,
      value: (d['value'] as num?)?.toInt(),
      read: d['read'] == true,
      createdAt: readDate(d['createdAt']),
    );
  }
}
