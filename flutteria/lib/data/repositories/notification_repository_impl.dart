import '../../domain/entities/entities.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/collections.dart';
import '../dtos/notification_dto.dart';

/// Notifications `users/{uid}/notifications` : créées par l'API, lues ici ;
/// le propriétaire ne modifie que le champ `read` (SEC-24).
class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this.col);

  final Collections col;

  /// Rétention affichée : les 100 dernières (NOTIF-11).
  static const limit = 100;

  @override
  Stream<int> watchUnreadCount(String uid) => col
      .notifications(uid)
      .where('read', isEqualTo: false)
      .snapshots()
      .map((snap) => snap.size);

  @override
  Stream<List<AppNotification>> watch(String uid) => col
      .notifications(uid)
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      // Un type inconnu donne null : il est ignoré.
      .map((snap) => snap.docs.map(NotificationDto.fromFirestore).nonNulls.toList());

  @override
  Future<void> markRead(String uid, String notificationId) =>
      col.notifications(uid).doc(notificationId).update({'read': true});

  /// NOTIF-07 : toutes les non lues passent à `read = true` en un seul lot
  /// (un lot Firestore accepte 500 écritures, la liste en compte 100 au plus).
  @override
  Future<void> markAllRead(String uid) async {
    final unread = await col.notifications(uid).where('read', isEqualTo: false).get();
    if (unread.docs.isEmpty) return;
    final batch = col.db.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
  }
}
