import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/repositories/favorite_repository.dart';
import 'package:flutteria/domain/repositories/post_repository.dart';
import 'package:flutteria/domain/repositories/rating_repository.dart';
import 'package:flutteria/domain/repositories/spot_repository.dart';
import 'package:flutteria/domain/repositories/user_repository.dart';
import 'package:flutteria/features/spot/presentation/screens/spot_mobile_body.dart';
import 'package:flutteria/features/spot/presentation/spot_routes.dart';
import 'package:flutteria/features/spot/presentation/widgets/spot_header.dart';
import 'package:flutteria/features/spot/presentation/widgets/spot_rating_block.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'zone_b_test_app.dart';

class _Spots extends Mock implements SpotRepository {}

class _Posts extends Mock implements PostRepository {}

class _Users extends Mock implements UserRepository {}

class _Ratings extends Mock implements RatingRepository {}

class _Favorites extends Mock implements FavoriteRepository {}

const spot = Spot(
  id: 's3',
  title: 'Rue Dénoyez',
  category: Category.streetArt,
  address: 'Rue Dénoyez, 75020 Paris',
  location: GeoPosition(48.8722, 2.377),
  tags: ['graffiti', 'belleville'],
  description: 'La rue la plus colorée de Belleville.',
  authorId: 'yanis',
  ratingCount: 3,
  ratingSum: 13,
  ratingAverage: 4.3,
  ratingHistogram: {5: 2, 3: 1},
);

const posts = [
  Post(id: 'p1', spotId: 's3', authorId: 'yanis', media: []),
  Post(id: 'p2', spotId: 's3', authorId: 'lea', media: [Media(type: MediaType.video, url: 'v.mp4', durationSec: 10)]),
];

void main() {
  late _Ratings ratings;
  late _Favorites favorites;

  Future<void> pump(WidgetTester tester, {required String uid, UserRole role = UserRole.user}) {
    final spots = _Spots();
    final postRepo = _Posts();
    final users = _Users();
    when(() => spots.watch('s3')).thenAnswer((_) => Stream.value(spot));
    when(() => postRepo.watchBySpot('s3')).thenAnswer((_) => Stream.value(posts));
    when(() => users.watch(any())).thenAnswer(
      (i) => Stream.value(AppUser(uid: i.positionalArguments.first as String, displayName: 'X', handle: 'x',
          role: i.positionalArguments.first == uid ? role : UserRole.user)),
    );
    when(() => ratings.watchMyRating('s3', uid)).thenAnswer((_) => Stream.value(null));
    when(() => favorites.watchIsFavorite(uid, 's3')).thenAnswer((_) => Stream.value(false));
    return pumpZoneB(tester, const SpotScreen(spotId: 's3'), overrides: [
      authStateProvider.overrideWith((ref) => Stream.value(uid)),
      spotRepositoryProvider.overrideWithValue(spots),
      postRepositoryProvider.overrideWithValue(postRepo),
      userRepositoryProvider.overrideWithValue(users),
      ratingRepositoryProvider.overrideWithValue(ratings),
      favoriteRepositoryProvider.overrideWithValue(favorites),
    ]);
  }

  setUp(() {
    ratings = _Ratings();
    favorites = _Favorites();
  });

  testWidgets('affiche la fiche : nom, adresse, note, répartition, posts', (tester) async {
    await pump(tester, uid: 'tom');
    await tester.pumpAndSettle();
    expect(find.text('Rue Dénoyez'), findsWidgets);
    expect(find.textContaining('75020 Paris'), findsOneWidget);
    expect(find.text('#graffiti'), findsOneWidget);
    expect(find.text('2 post(s) · 1 vidéo(s)'), findsOneWidget);
    expect(find.byType(RatingHistogram), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Tous les posts (2)'), 300);
    expect(find.text('Publier ici'), findsOneWidget);
  });

  testWidgets('utilisateur simple : « Proposer une modification »', (tester) async {
    await pump(tester, uid: 'tom');
    await tester.pumpAndSettle();
    expect(find.text('Proposer une modification'), findsOneWidget);
    expect(find.text('Modifier'), findsNothing);
  });

  testWidgets('créateur ou modérateur : « Modifier »', (tester) async {
    await pump(tester, uid: 'lea', role: UserRole.moderator);
    await tester.pumpAndSettle();
    expect(find.text('Modifier'), findsOneWidget);
    expect(find.text('Proposer une modification'), findsNothing);
  });

  testWidgets('noter : étoiles optimistes, seule la carte « Votre note » se reconstruit', (tester) async {
    final answer = Completer<RatingResult>();
    when(() => ratings.rate('s3', 4)).thenAnswer((_) => answer.future);
    await pump(tester, uid: 'tom');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byType(MyRatingCard), 300);
    expect(find.text('Touchez une étoile pour noter ce spot'), findsOneWidget);

    // Les widgets de la page sont recréés si la page se reconstruit :
    // on garde les instances avant le tap pour comparer.
    final stars = find.descendant(of: find.byType(MyRatingCard), matching: find.byIcon(Icons.star_outline_rounded));
    await tester.ensureVisible(stars.at(3));
    await tester.pumpAndSettle();
    final bodyBefore = tester.widget(find.byType(SpotMobileBody));
    final lineBefore = tester.widget(find.byType(SpotRatingLine, skipOffstage: false));
    await tester.tap(stars.at(3)); // 4e étoile
    await tester.pump();

    expect(find.text('Vous avez donné 4/5 · touchez pour modifier'), findsOneWidget);
    expect(identical(tester.widget(find.byType(SpotMobileBody)), bodyBefore), isTrue);
    expect(identical(tester.widget(find.byType(SpotRatingLine, skipOffstage: false)), lineBefore), isTrue);
    verify(() => ratings.rate('s3', 4)).called(1);
    answer.complete(const RatingResult(ratingCount: 4, ratingAverage: 4.3));
    await tester.pumpAndSettle();
  });
}
