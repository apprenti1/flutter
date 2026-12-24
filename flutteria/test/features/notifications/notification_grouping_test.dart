import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/usecases/notification_groups.dart';
import 'package:flutteria/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:flutteria/features/notifications/presentation/widgets/notification_tile.dart';
import 'package:material_ui/material_ui.dart';

AppNotification _n(String id, DateTime createdAt, {NotificationType type = NotificationType.like, String? postId, String? spotId, String? actorId = 'lea'}) =>
    AppNotification(id: id, type: type, createdAt: createdAt, postId: postId, spotId: spotId, actorId: actorId);

void main() {
  // Vecteurs NOTIF-08 : « maintenant » = jeudi 10/12/2026 12:00 (heure locale).
  final now = DateTime(2026, 12, 10, 12);
  final list = [
    _n('n1', DateTime(2026, 12, 10, 10)),
    _n('n2', DateTime(2026, 12, 10, 9, 58)),
    _n('n3', DateTime(2026, 12, 10, 8)),
    _n('n4', DateTime(2026, 12, 9, 18)),
    _n('n5', DateTime(2026, 12, 9, 11)),
    _n('n6', DateTime(2026, 12, 8, 12)),
    _n('n7', DateTime(2026, 12, 7, 10)),
    _n('n8', DateTime(2026, 12, 6, 12)),
  ];

  test('groupes Aujourd\'hui / Cette semaine / Plus tôt (NOTIF-08)', () {
    final groups = groupNotifications(list, now);
    expect(groups.keys, [NotificationGroup.today, NotificationGroup.thisWeek, NotificationGroup.earlier]);
    expect(groups[NotificationGroup.today]!.map((n) => n.id), ['n1', 'n2', 'n3']);
    expect(groups[NotificationGroup.thisWeek]!.map((n) => n.id), ['n4', 'n5', 'n6', 'n7']);
    expect(groups[NotificationGroup.earlier]!.map((n) => n.id), ['n8']);
  });

  test('groupes vides absents', () {
    final groups = groupNotifications([list.first], now);
    expect(groups.keys, [NotificationGroup.today]);
    expect(groupNotifications(const [], now), isEmpty);
  });

  group('cible d\'une notification (NOTIF-09, NOTIF-10)', () {
    NotificationTarget target(AppNotification n) =>
        notificationTarget(n, postExists: (id) => id == 'p1', spotExists: (id) => id == 's1');

    test('J\'aime, commentaire, mention → post', () {
      expect(target(_n('a', now, postId: 'p1')), isA<PostTarget>());
      expect(target(_n('b', now, type: NotificationType.mention, postId: 'p1')), isA<PostTarget>());
    });

    test('post supprimé ou masqué → indisponible', () {
      expect(target(_n('c', now, type: NotificationType.comment, postId: 'p9')), isA<UnavailableTarget>());
    });

    test('abonnement → profil de l\'acteur', () {
      final t = target(_n('d', now, type: NotificationType.follow));
      expect((t as ProfileTarget).uid, 'lea');
    });

    test('note et propositions → spot', () {
      expect(target(_n('e', now, type: NotificationType.rating, spotId: 's1')), isA<SpotTarget>());
      expect(target(_n('f', now, type: NotificationType.editRejected, spotId: 's1')), isA<SpotTarget>());
    });

    test('signalement traité → post, sinon spot, sinon indisponible', () {
      final type = NotificationType.reportResolved;
      expect(target(_n('g', now, type: type, postId: 'p1', actorId: null)), isA<PostTarget>());
      expect(target(_n('h', now, type: type, postId: 'p9', spotId: 's1', actorId: null)), isA<SpotTarget>());
      expect(target(_n('i', now, type: type, actorId: null)), isA<UnavailableTarget>());
    });
  });

  test('boldSpans met en gras le pseudo et le spot', () {
    final spans = boldSpans('lea a aimé votre post à Canal.', ['lea', 'Canal']);
    expect(spans.map((s) => s.text), ['lea', ' a aimé votre post à ', 'Canal', '.']);
    expect(spans.first.style!.fontWeight, FontWeight.w700);
    expect(spans[1].style, isNull);
  });
}
