import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/notification_groups.dart';

/// Mes notifications, de la plus récente à la plus ancienne.
final notificationsProvider = StreamProvider.autoDispose<List<AppNotification>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(notificationRepositoryProvider).watch(uid);
});

/// Range les notifications (déjà triées) dans les groupes Aujourd'hui /
/// Cette semaine / Plus tôt (NOTIF-08). Les groupes vides sont absents ;
/// l'ordre des groupes et des notifications est conservé.
Map<NotificationGroup, List<AppNotification>> groupNotifications(
  List<AppNotification> notifications,
  DateTime now,
) {
  final groups = <NotificationGroup, List<AppNotification>>{
    for (final g in NotificationGroup.values) g: [],
  };
  for (final n in notifications) {
    groups[notificationGroup(n.createdAt ?? now, now)]!.add(n);
  }
  groups.removeWhere((_, list) => list.isEmpty);
  return groups;
}

/// Notifications groupées pour l'écran (l'heure « maintenant » est lue à chaque mise à jour).
final groupedNotificationsProvider =
    Provider.autoDispose<AsyncValue<Map<NotificationGroup, List<AppNotification>>>>((ref) {
  return ref.watch(notificationsProvider).whenData((list) => groupNotifications(list, DateTime.now()));
});

/// Posts visibles indexés par id (vignette et cible d'une notification).
final visiblePostsByIdProvider = Provider.autoDispose<Map<String, Post>>((ref) {
  final posts = ref.watch(postsFeedProvider).value ?? const <Post>[];
  return {for (final p in posts) p.id: p};
});

/// Où mène une notification (NOTIF-09).
sealed class NotificationTarget {
  const NotificationTarget();
}

class PostTarget extends NotificationTarget {
  const PostTarget(this.postId);
  final String postId;
}

class SpotTarget extends NotificationTarget {
  const SpotTarget(this.spotId);
  final String spotId;
}

class ProfileTarget extends NotificationTarget {
  const ProfileTarget(this.uid);
  final String uid;
}

/// Cible supprimée ou masquée : « Contenu indisponible » (NOTIF-10).
class UnavailableTarget extends NotificationTarget {
  const UnavailableTarget();
}

/// Règle NOTIF-09 : J'aime, commentaire, mention → post ; abonnement →
/// profil ; note et propositions → spot ; signalement traité → la cible si
/// elle est encore visible. [postExists] et [spotExists] disent si la cible
/// est encore là.
NotificationTarget notificationTarget(
  AppNotification n, {
  required bool Function(String postId) postExists,
  required bool Function(String spotId) spotExists,
}) {
  final postId = n.postId;
  final spotId = n.spotId;
  switch (n.type) {
    case NotificationType.like || NotificationType.comment || NotificationType.mention:
      return postId != null && postExists(postId) ? PostTarget(postId) : const UnavailableTarget();
    case NotificationType.follow:
      return n.actorId != null ? ProfileTarget(n.actorId!) : const UnavailableTarget();
    case NotificationType.rating || NotificationType.editApproved || NotificationType.editRejected:
      return spotId != null && spotExists(spotId) ? SpotTarget(spotId) : const UnavailableTarget();
    case NotificationType.reportResolved:
      if (postId != null && postExists(postId)) return PostTarget(postId);
      if (spotId != null && spotExists(spotId)) return SpotTarget(spotId);
      return const UnavailableTarget();
  }
}
