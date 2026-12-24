import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/notifications/push_providers.dart';
import 'package:flutteria/core/offline/offline_providers.dart';
import 'package:flutteria/core/theme/palettes.dart';
import 'package:flutteria/core/theme/preferences.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/features/settings/presentation/providers/settings_providers.dart';
import 'package:flutteria/features/settings/presentation/settings_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../profile/people_test_app.dart';

/// Simulation sans Firebase (le vrai `set` touche FirebaseFirestore.instance).
class _FakeOfflineSimulation extends OfflineSimulation {
  @override
  Future<void> set(bool simulate) async => state = simulate;
}

void main() {
  late SharedPreferences prefs;
  var signedOut = false;

  Future<void> pump(WidgetTester tester, {UserRole role = UserRole.user}) async {
    // Écran haut : toute la page mobile est construite (ListView paresseuse).
    tester.view.physicalSize = const Size(420, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    signedOut = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          currentUidProvider.overrideWithValue('me'),
          currentUserProvider.overrideWithValue(
            AsyncData(AppUser(uid: 'me', displayName: 'Elias', handle: 'elias', role: role)),
          ),
          postsFeedProvider.overrideWithValue(const AsyncData([])),
          allSpotsIncludingMergedProvider.overrideWithValue(const AsyncData([])),
          mySuggestionsProvider.overrideWithValue(const AsyncData([])),
          pendingOpsProvider.overrideWithValue(const AsyncData([])),
          signOutProvider.overrideWithValue(() async => signedOut = true),
          // Déconnexion « propre » (jeton push retiré) : ici, simple déconnexion.
          pushAwareSignOutProvider.overrideWithValue(() async => signedOut = true),
          pushSupportedProvider.overrideWithValue(false),
          offlineSimulationProvider.overrideWith(_FakeOfflineSimulation.new),
        ],
        child: const PeopleTestApp(child: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mode Sombre appliqué tout de suite et mémorisé (PREF-01)', (tester) async {
    await pump(tester);
    expect(Theme.of(tester.element(find.byType(SettingsScreen))).brightness, Brightness.light);
    await tester.tap(find.text('Sombre'));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.byType(SettingsScreen))).brightness, Brightness.dark);
    expect(prefs.getString('themeMode'), 'dark');
  });

  testWidgets('palette choisie mémorisée', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Grape'));
    await tester.pumpAndSettle();
    expect(prefs.getString('palette'), AppPalette.grape.name);
  });

  testWidgets('langue : passer en anglais traduit l\'écran (décision 1)', (tester) async {
    await pump(tester);
    expect(find.text('Paramètres'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(prefs.getString('language'), 'en');
  });

  testWidgets('lien Back-office visible seulement pour un modérateur (ROLE-02)', (tester) async {
    await pump(tester);
    expect(find.text('Back-office'), findsNothing);
    await pump(tester, role: UserRole.moderator);
    expect(find.text('Back-office'), findsOneWidget);
  });

  testWidgets('déconnexion après confirmation seulement', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    expect(find.text('Se déconnecter de elias ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(signedOut, isFalse);
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-logout')));
    await tester.pumpAndSettle();
    expect(signedOut, isTrue);
  });

  testWidgets('simulation hors ligne : l\'interrupteur change l\'état', (tester) async {
    await pump(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(SettingsScreen)));
    expect(container.read(offlineSimulationProvider), isFalse);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(container.read(offlineSimulationProvider), isTrue);
    expect(find.text('Mode hors ligne activé'), findsOneWidget);
  });
}
