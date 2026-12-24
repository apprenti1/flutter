import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/repositories/favorite_repository.dart';
import 'package:flutteria/domain/repositories/rating_repository.dart';
import 'package:flutteria/features/spot/presentation/providers/spot_providers.dart';
import 'package:mocktail/mocktail.dart';

class _MockRating extends Mock implements RatingRepository {}

class _MockFavorite extends Mock implements FavoriteRepository {}

void main() {
  late _MockRating rating;
  late _MockFavorite favorite;
  late ProviderContainer container;

  setUp(() {
    rating = _MockRating();
    favorite = _MockFavorite();
    when(() => rating.watchMyRating('s1', 'me')).thenAnswer((_) => Stream.value(3));
    container = ProviderContainer(overrides: [
      authStateProvider.overrideWith((ref) => Stream.value('me')),
      ratingRepositoryProvider.overrideWithValue(rating),
      favoriteRepositoryProvider.overrideWithValue(favorite),
    ]);
    addTearDown(container.dispose);
  });

  /// Garde les providers autoDispose en vie pendant le test.
  void keepAlive<T>(ProviderListenable<T> p) => container.listen(p, (_, _) {});

  test('ma note : la note enregistrée, puis la valeur optimiste pendant l\'envoi', () async {
    final done = Completer<RatingResult>();
    when(() => rating.rate('s1', 5)).thenAnswer((_) => done.future);
    keepAlive(myRatingProvider('s1'));
    await container.read(authStateProvider.future);
    await container.read(savedRatingProvider('s1').future);
    expect(container.read(myRatingProvider('s1')), 3);

    final sending = container.read(myRatingControllerProvider('s1').notifier).rate(5);
    // Avant la réponse de l'API, l'étoile touchée est déjà affichée.
    expect(container.read(myRatingProvider('s1')), 5);
    done.complete(const RatingResult(ratingCount: 10, ratingAverage: 4.2));
    await sending;
    expect(container.read(myRatingProvider('s1')), 5);
  });

  test("ma note : en cas d'erreur, retour à la note enregistrée et erreur relancée", () async {
    when(() => rating.rate('s1', 1)).thenThrow(const NetworkFailure());
    keepAlive(myRatingProvider('s1'));
    await container.read(authStateProvider.future);
    await container.read(savedRatingProvider('s1').future);
    await expectLater(
      container.read(myRatingControllerProvider('s1').notifier).rate(1),
      throwsA(isA<NetworkFailure>()),
    );
    expect(container.read(myRatingProvider('s1')), 3);
  });

  test('signet : isFavoriteProvider suit le dépôt, toggle passe par lui', () async {
    when(() => favorite.watchIsFavorite('me', 's1')).thenAnswer((_) => Stream.value(true));
    when(() => favorite.toggle('me', 's1')).thenAnswer((_) async => false);
    keepAlive(isFavoriteProvider('s1'));
    await container.read(authStateProvider.future);
    expect(await container.read(isFavoriteProvider('s1').future), isTrue);
    expect(await container.read(toggleFavoriteProvider)('s1'), isFalse);
    verify(() => favorite.toggle('me', 's1')).called(1);
  });
}
