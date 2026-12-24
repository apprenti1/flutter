import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/repositories/favorite_repository.dart';
import 'package:flutteria/features/map/presentation/map_routes.dart';
import 'package:flutteria/features/map/presentation/providers/map_providers.dart';
import 'package:flutteria/features/map/presentation/widgets/map_pins.dart';

import '../spot/zone_b_test_app.dart';

Spot _spot(String id, double lat, double lng, Category c) =>
    Spot(id: id, title: 'Spot $id', category: c, location: GeoPosition(lat, lng), authorId: 'me');

// Deux spots à quelques mètres (un cluster), un à ≈ 600 m, un à ≈ 3 km.
final spots = [
  _spot('a', 48.8675, 2.3637, Category.cafe),
  _spot('b', 48.8676, 2.3638, Category.streetArt),
  _spot('c', 48.8720, 2.3680, Category.park),
  _spot('d', 48.8443, 2.3790, Category.cafe),
];

class _NoFavorites implements FavoriteRepository {
  @override
  Stream<bool> watchIsFavorite(String uid, String spotId) => Stream.value(false);
  @override
  Stream<List<Favorite>> watchFavorites(String uid) => Stream.value(const []);
  @override
  Future<bool> toggle(String uid, String spotId) async => true;
}

void main() {
  Future<ProviderContainer> pump(WidgetTester tester) async {
    await pumpZoneB(tester, const MapScreen(), overrides: [
      authStateProvider.overrideWith((ref) => Stream.value('me')),
      allSpotsIncludingMergedProvider.overrideWith((ref) => Stream.value(spots)),
      postsFeedProvider.overrideWith((ref) => Stream.value(const [])),
      favoriteRepositoryProvider.overrideWithValue(_NoFavorites()),
    ]);
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(MapScreen)));
  }

  testWidgets('regroupe les spots proches en cluster avec le nombre (GEO-06)', (tester) async {
    await pump(tester);
    expect(find.byType(ClusterBubble), findsOneWidget);
    expect(find.descendant(of: find.byType(ClusterBubble), matching: find.text('2')), findsOneWidget);
    // Le spot à 600 m reste une épingle seule.
    expect(find.byType(SpotPin), findsWidgets);
  });

  testWidgets('liste du rayon : 1 km par défaut, puis 5 km', (tester) async {
    final container = await pump(tester);
    expect(find.text('Spots (3)'), findsOneWidget);
    expect(find.text('Autour de moi'), findsWidgets);
    container.read(mapStateProvider.notifier).setRadius(5);
    await tester.pumpAndSettle();
    expect(find.text('Spots (4)'), findsOneWidget);
  });

  testWidgets('filtre de catégorie : la liste et les marqueurs suivent', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Café').first);
    await tester.pumpAndSettle();
    expect(find.text('Spots (1)'), findsOneWidget);
    expect(find.byType(ClusterBubble), findsNothing);
  });

  testWidgets('poser un signet : le titre devient « Autour du signet »', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Poser un signet'));
    await tester.pumpAndSettle();
    expect(find.text('Autour du signet'), findsOneWidget);
    expect(find.byType(BookmarkPin), findsOneWidget);
  });

  testWidgets('toucher une épingle ouvre l\'aperçu « Voir le spot »', (tester) async {
    final container = await pump(tester);
    container.read(mapStateProvider.notifier).select('c');
    await tester.pumpAndSettle();
    expect(find.text('Voir le spot'), findsOneWidget);
    expect(find.text('Spot c'), findsWidgets);
  });
}
