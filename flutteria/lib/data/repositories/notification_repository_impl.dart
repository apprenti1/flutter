import '../../domain/entities/entities.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/collections.dart';

/// `watchUnreadCount` est fourni par la fondation (pastille de la barre du haut).
/// TODO(zone D · Personnes) : implémenter le reste (NOTIF-07, NOTIF-09).
class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this.col);

  final Collections col;

  @override
  Stream<int> watchUnreadCount(String uid) => col
      .notifications(uid)
      .where('read', isEqualTo: false)
      .snapshots()
      .map((snap) => snap.size);

  @override
  Stream<List<AppNotification>> watch(String uid) =>
      throw UnimplementedError('Zone D : NotificationRepository.watch');

  @override
  Future<void> markRead(String uid, String notificationId) =>
      throw UnimplementedError('Zone D : NotificationRepository.markRead');

  @override
  Future<void> markAllRead(String uid) =>
      throw UnimplementedError('Zone D : NotificationRepository.markAllRead');
}
