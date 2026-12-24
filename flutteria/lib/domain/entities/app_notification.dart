import 'value_equality.dart';

/// Les 8 types de notification (NOTIF-01). [wire] = valeur Firestore.
enum NotificationType {
  like('like'),
  comment('comment'),
  follow('follow'),
  rating('rating'),
  mention('mention'),
  editApproved('edit_approved'),
  editRejected('edit_rejected'),
  reportResolved('report_resolved');

  const NotificationType(this.wire);
  final String wire;

  static NotificationType? fromWire(String? value) {
    for (final t in values) {
      if (t.wire == value) return t;
    }
    return null;
  }
}

/// Notification `users/{uid}/notifications/{id}` (§2.6).
class AppNotification with ValueEquality {
  const AppNotification({
    required this.id,
    required this.type,
    this.actorId,
    this.postId,
    this.spotId,
    this.text,
    this.value,
    this.read = false,
    this.createdAt,
  });

  final String id;
  final NotificationType type;
  final String? actorId;
  final String? postId;
  final String? spotId;

  /// Extrait du commentaire, de la mention ou motif de refus.
  final String? text;

  /// Note donnée (type `rating`).
  final int? value;
  final bool read;
  final DateTime? createdAt;

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    type: type,
    actorId: actorId,
    postId: postId,
    spotId: spotId,
    text: text,
    value: value,
    read: read ?? this.read,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [id, type, actorId, postId, spotId, text, value, read, createdAt];
}
