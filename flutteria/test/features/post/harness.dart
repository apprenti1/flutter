import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutteria/core/location/location_providers.dart';
import 'package:flutteria/core/offline/offline_providers.dart';
import 'package:flutteria/core/offline/pending_op.dart';
import 'package:flutteria/core/theme/app_theme.dart';
import 'package:flutteria/core/theme/palettes.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/repositories/comment_repository.dart';
import 'package:flutteria/domain/repositories/favorite_repository.dart';
import 'package:flutteria/domain/repositories/like_repository.dart';
import 'package:flutteria/domain/repositories/rating_repository.dart';
import 'package:flutteria/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

// Données et faux repositories communs aux tests de la zone A.

class MockLikeRepository extends Mock implements LikeRepository {}

class MockFavoriteRepository extends Mock implements FavoriteRepository {}

class MockRatingRepository extends Mock implements RatingRepository {}

class MockCommentRepository extends Mock implements CommentRepository {}

const me = AppUser(uid: 'me', displayName: 'Elias', handle: 'elias');
const lea = AppUser(uid: 'lea', displayName: 'Léa Martin', handle: 'lea.explore');

const spotS1 = Spot(
  id: 's1',
  title: 'Rue Dénoyez',
  category: Category.streetArt,
  location: GeoPosition(48.8722, 2.3770),
  authorId: 'lea',
);
const spotS2 = Spot(
  id: 's2',
  title: 'Café Craft',
  category: Category.cafe,
  location: GeoPosition(48.8710, 2.3650),
  authorId: 'me',
);

/// Médias sans URL : `NetworkMedia` affiche son repli (aucun accès réseau).
Post post(String id, {String spotId = 's1', int likes = 702, int comments = 1, bool video = false, DateTime? at, String caption = 'Belleville a encore changé de couleurs #streetart'}) => Post(
  id: id,
  spotId: spotId,
  authorId: 'lea',
  authorName: 'lea.explore',
  media: [Media(type: video ? MediaType.video : MediaType.image, url: '', posterUrl: '')],
  caption: caption,
  likeCount: likes,
  commentCount: comments,
  createdAt: at ?? DateTime(2026, 12, 10, 8),
);

/// Overrides de base : session, fil, spots, profils, position, file vide.
List<Override> baseOverrides({
  required List<Post> posts,
  LikeRepository? likes,
  FavoriteRepository? favorites,
  RatingRepository? ratings,
  CommentRepository? comments,
  List<PendingOp> pending = const [],
}) => [
  currentUidProvider.overrideWithValue('me'),
  currentUserProvider.overrideWith((ref) => Stream.value(me)),
  postsFeedProvider.overrideWith((ref) => Stream.value(posts)),
  allSpotsIncludingMergedProvider.overrideWith((ref) => Stream.value(const [spotS1, spotS2])),
  allUsersProvider.overrideWith((ref) => Stream.value(const [me, lea])),
  currentPositionProvider.overrideWithValue(GeoPosition.paris),
  pendingOpsProvider.overrideWith((ref) => Stream.value(pending)),
  if (likes != null) likeRepositoryProvider.overrideWithValue(likes),
  if (favorites != null) favoriteRepositoryProvider.overrideWithValue(favorites),
  if (ratings != null) ratingRepositoryProvider.overrideWithValue(ratings),
  if (comments != null) commentRepositoryProvider.overrideWithValue(comments),
];

/// Faux repositories J'aime / signet / note avec des valeurs par défaut.
({MockLikeRepository likes, MockFavoriteRepository favorites, MockRatingRepository ratings, StreamController<bool> liked})
    interactionMocks({bool liked = false}) {
  final likes = MockLikeRepository();
  final favorites = MockFavoriteRepository();
  final ratings = MockRatingRepository();
  final controller = StreamController<bool>.broadcast();
  // Valeur initiale [liked] pour chaque abonné, puis les changements poussés par le test.
  when(() => likes.watchIsLiked(any(), any())).thenAnswer((_) async* {
    yield liked;
    yield* controller.stream;
  });
  when(() => favorites.watchIsFavorite(any(), any())).thenAnswer((_) => Stream.value(false));
  when(() => ratings.watchMyRating(any(), any())).thenAnswer((_) => Stream.value(null));
  return (likes: likes, favorites: favorites, ratings: ratings, liked: controller);
}

/// Application minimale (thème, français) autour de [child].
Widget testApp(List<Override> overrides, Widget child) => ProviderScope(
  overrides: overrides,
  child: MaterialApp(
    theme: buildAppTheme(AppPalette.sunset, Brightness.light),
    locale: const Locale('fr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  ),
);
