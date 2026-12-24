import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:flutteria/core/theme/preferences.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/repositories/follow_repository.dart';
import 'package:flutteria/features/profile/presentation/providers/follow_providers.dart';
import 'package:flutteria/features/profile/presentation/widgets/follow_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'people_test_app.dart';

class _MockFollows extends Mock implements FollowRepository {}

/// Parent qui compte ses reconstructions : il ne doit pas se reconstruire
/// quand on appuie sur le bouton (FOLLOW-04, rebuild isolé).
class _CountingParent extends StatelessWidget {
  const _CountingParent();

  static var builds = 0;

  @override
  Widget build(BuildContext context) {
    builds++;
    return const Scaffold(
      body: Column(
        children: [
          FollowButton(uid: 'lea'),
          _FollowerCount(),
        ],
      ),
    );
  }
}

class _FollowerCount extends ConsumerWidget {
  const _FollowerCount();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Text('abonnés: ${ref.watch(followerCountProvider('lea'))}');
}

void main() {
  late _MockFollows follows;
  late StreamController<bool> isFollowing;

  setUp(() {
    follows = _MockFollows();
    isFollowing = StreamController<bool>.broadcast();
    when(() => follows.watchIsFollowing('me', 'lea')).thenAnswer((_) => isFollowing.stream);
    _CountingParent.builds = 0;
  });

  tearDown(() => isFollowing.close());

  Future<void> pump(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          followRepositoryProvider.overrideWithValue(follows),
          currentUidProvider.overrideWithValue('me'),
          userProvider('lea').overrideWithValue(
            const AsyncData(AppUser(uid: 'lea', displayName: 'Léa', handle: 'lea.explore', followerCount: 1830)),
          ),
        ],
        child: const PeopleTestApp(child: _CountingParent()),
      ),
    );
    isFollowing.add(false);
    await tester.pumpAndSettle();
  }

  testWidgets('S\'abonner : bouton et compteur changent tout de suite, le parent ne se reconstruit pas',
      (tester) async {
    // L'API répond plus tard : on vérifie l'affichage optimiste avant la réponse.
    final api = Completer<FollowResult>();
    when(() => follows.follow('lea')).thenAnswer((_) => api.future);
    await pump(tester);
    expect(find.text("S'abonner"), findsOneWidget);
    expect(find.text('abonnés: 1830'), findsOneWidget);
    final buildsBefore = _CountingParent.builds;

    await tester.tap(find.byType(FollowButton));
    await tester.pumpAndSettle();
    expect(find.text('Abonné'), findsOneWidget);
    expect(find.text('abonnés: 1831'), findsOneWidget);

    api.complete(const FollowResult(following: true, followerCount: 1831));
    await tester.pumpAndSettle();
    expect(find.text('Vous suivez maintenant lea.explore'), findsOneWidget);
    expect(_CountingParent.builds, buildsBefore);
    verify(() => follows.follow('lea')).called(1);
  });

  testWidgets('erreur de l\'API : retour à l\'état précédent et message traduit', (tester) async {
    when(() => follows.follow('lea')).thenThrow(const NetworkFailure());
    await pump(tester);
    await tester.tap(find.byType(FollowButton));
    await tester.pumpAndSettle();
    expect(find.text("S'abonner"), findsOneWidget);
    expect(find.text('abonnés: 1830'), findsOneWidget);
    expect(find.text('Pas de connexion. Vérifiez votre réseau.'), findsOneWidget);
  });

  testWidgets('se désabonner appelle DELETE (unfollow)', (tester) async {
    when(() => follows.unfollow('lea')).thenAnswer((_) async => const FollowResult(following: false, followerCount: 1829));
    await pump(tester);
    isFollowing.add(true);
    await tester.pumpAndSettle();
    expect(find.text('Abonné'), findsOneWidget);
    await tester.tap(find.byType(FollowButton));
    await tester.pumpAndSettle();
    expect(find.text("S'abonner"), findsOneWidget);
    verify(() => follows.unfollow('lea')).called(1);
  });
}
