import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/theme/preferences.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/repositories/notification_repository.dart';
import 'package:flutteria/features/notifications/presentation/notifications_routes.dart';
import 'package:flutteria/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../profile/people_test_app.dart';

class _MockNotifications extends Mock implements NotificationRepository {}

void main() {
  testWidgets('écran groupé, non lues comptées, tout marquer comme lu (NOTIF-07, NOTIF-08)', (tester) async {
    final repo = _MockNotifications();
    when(() => repo.markAllRead('me')).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final list = [
      AppNotification(id: 'n1', type: NotificationType.reportResolved, createdAt: now),
      AppNotification(id: 'n8', type: NotificationType.reportResolved, read: true, createdAt: now.subtract(const Duration(days: 30))),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          currentUidProvider.overrideWithValue('me'),
          notificationRepositoryProvider.overrideWithValue(repo),
          notificationsProvider.overrideWithValue(AsyncData(list)),
          unreadNotificationsCountProvider.overrideWithValue(const AsyncData(1)),
          postsFeedProvider.overrideWithValue(const AsyncData([])),
          allSpotsIncludingMergedProvider.overrideWithValue(const AsyncData([])),
        ],
        child: const PeopleTestApp(child: NotificationsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Aujourd'hui"), findsOneWidget);
    expect(find.text('Plus tôt'), findsOneWidget);
    expect(find.text('Cette semaine'), findsNothing);
    expect(find.text('1 non lue'), findsOneWidget);
    await tester.tap(find.text('Tout marquer comme lu'));
    await tester.pumpAndSettle();
    verify(() => repo.markAllRead('me')).called(1);
    expect(find.text('Toutes les notifications sont lues'), findsOneWidget);
  });
}
