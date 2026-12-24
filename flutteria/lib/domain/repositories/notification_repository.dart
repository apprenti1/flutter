import '../entities/entities.dart';

/// Notifications `users/{uid}/notifications` (zone D).
abstract interface class NotificationRepository {
  /// `createdAt` décroissant.
  Stream<List<AppNotification>> watch(String uid);

  /// Nombre de notifications non lues (pastille NOTIF-06).
  Stream<int> watchUnreadCount(String uid);

  /// Écriture directe du champ `read` (SEC-24).
  Future<void> markRead(String uid, String notificationId);

  /// « Tout marquer comme lu » (NOTIF-07).
  Future<void> markAllRead(String uid);
}
