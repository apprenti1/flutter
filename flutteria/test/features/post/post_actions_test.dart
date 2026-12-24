import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:flutteria/core/offline/pending_op.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/features/post/presentation/providers/interaction_providers.dart';
import 'package:flutteria/features/post/presentation/providers/post_providers.dart';
import 'package:mocktail/mocktail.dart';

import 'harness.dart';

void main() {
  late ProviderContainer container;
  late ({MockLikeRepository likes, MockFavoriteRepository favorites, MockRatingRepository ratings, StreamController<bool> liked}) mocks;

  setUp(() {
    mocks = interactionMocks();
    container = ProviderContainer(
      overrides: baseOverrides(posts: [post('p1', likes: 702)], likes: mocks.likes, favorites: mocks.favorites, ratings: mocks.ratings),
    );
    addTearDown(container.dispose);
  });

  /// Garde le provider vivant et attend la première valeur Firestore.
  Future<void> listenLike(bool liked) async {
    container.listen(likeViewProvider('p1'), (_, _) {});
    await container.read(postsFeedProvider.future);
    mocks.liked.add(liked);
    await Future<void>.delayed(Duration.zero);
  }

  test('toggleLike : valeur optimiste puis celle du serveur (POST-09)', () async {
    await listenLike(false);
    expect(container.read(likeViewProvider('p1')), const LikeView(liked: false, count: 702));
    final server = Completer<LikeResult>();
    when(() => mocks.likes.like('p1')).thenAnswer((_) => server.future);
    final pending = container.read(postActionsProvider).toggleLike('p1');
    expect(container.read(likeViewProvider('p1')), const LikeView(liked: true, count: 703));
    server.complete(const LikeResult(liked: true, likeCount: 710));
    await pending;
    expect(container.read(likeViewProvider('p1')), const LikeView(liked: true, count: 710));
  });

  test('toggleLike : en cas d\'erreur, retour à l\'état réel et Failure levée', () async {
    await listenLike(false);
    when(() => mocks.likes.like('p1')).thenThrow(const NetworkFailure());
    await expectLater(container.read(postActionsProvider).toggleLike('p1'), throwsA(isA<NetworkFailure>()));
    expect(container.read(likeViewProvider('p1')), const LikeView(liked: false, count: 702));
  });

  test('likeOnly (double-tap) : aucun appel si déjà aimé (FEED-11)', () async {
    await listenLike(true);
    await container.read(postActionsProvider).likeOnly('p1');
    verifyNever(() => mocks.likes.like(any()));
    verifyNever(() => mocks.likes.unlike(any()));
  });

  test('likeOnly : aime si pas encore aimé, jamais de retrait', () async {
    await listenLike(false);
    when(() => mocks.likes.like('p1')).thenAnswer((_) async => const LikeResult(liked: true, likeCount: 703));
    await container.read(postActionsProvider).likeOnly('p1');
    verify(() => mocks.likes.like('p1')).called(1);
    verifyNever(() => mocks.likes.unlike(any()));
  });

  test('rate : note optimiste du spot, appel PUT par le repository', () async {
    container.listen(myRatingViewProvider('s1'), (_, _) {});
    when(() => mocks.ratings.rate('s1', 4)).thenAnswer((_) async => const RatingResult(ratingCount: 3, ratingAverage: 4.3));
    final pending = container.read(postActionsProvider).rate('s1', 4);
    expect(container.read(myRatingViewProvider('s1')), 4);
    await pending;
    verify(() => mocks.ratings.rate('s1', 4)).called(1);
  });

  test('toggleFavorite : signet du SPOT (FAV-07), nouvel état renvoyé', () async {
    when(() => mocks.favorites.toggle('me', 's1')).thenAnswer((_) async => true);
    expect(await container.read(postActionsProvider).toggleFavorite('s1'), isTrue);
    expect(container.read(favoriteViewProvider('s1')), isTrue);
  });

  test('postFromPendingOp : post « en attente » construit depuis la file (OFF-10)', () {
    final op = PendingOp(
      id: 'p-new',
      type: 'create_post',
      createdAt: DateTime(2026, 12, 24),
      payload: {
        'id': 'p-new',
        'spotId': 's2',
        'caption': 'hors ligne',
        'media': [
          {'type': 'image', 'url': 'file:///a.jpg'},
        ],
      },
    );
    final p = postFromPendingOp(op, me)!;
    expect(p.id, 'p-new');
    expect(p.spotId, 's2');
    expect(p.pendingSync, isTrue);
    expect(p.authorId, 'me');
    expect(p.media.single.url, 'file:///a.jpg');
    expect(postFromPendingOp(PendingOp(id: 'x', type: 'create_post', createdAt: DateTime(2026), payload: const {}), me), isNull);
  });
}
