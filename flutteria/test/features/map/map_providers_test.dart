import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/location/location_providers.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/features/map/presentation/providers/map_providers.dart';

Spot _spot(String id, double lat, double lng, Category c) =>
    Spot(id: id, title: id, category: c, location: GeoPosition(lat, lng), authorId: 'me');

Post _post(String id, String spotId) => Post(id: id, spotId: spotId, authorId: 'me', media: const []);

void main() {
  const me = GeoPosition(48.8674, 2.3636); // place de la République
  final spots = [
    _spot('near', 48.8675, 2.3637, Category.cafe), // ≈ 13 m
    _spot('mid', 48.8722, 2.3770, Category.streetArt), // ≈ 1,1 km
    _spot('far', 48.8443, 2.3740, Category.park), // ≈ 2,7 km
    Spot(id: 'old', title: 'old', category: Category.cafe, location: me, authorId: 'me', status: SpotStatus.merged),
  ];
  late ProviderContainer c;

  setUp(() {
    c = ProviderContainer(overrides: [
      allSpotsIncludingMergedProvider.overrideWith((ref) => Stream.value(spots)),
      postsFeedProvider.overrideWith((ref) => Stream.value([_post('p1', 'mid'), _post('p2', 'near'), _post('p3', 'far')])),
      currentLocationProvider.overrideWith((ref) async => const UserLocation(me, isFallback: false)),
    ]);
    addTearDown(c.dispose);
  });

  Future<void> ready() async {
    // Riverpod 3 met en pause un provider sans auditeur : on écoute d'abord.
    c.listen(mapNearbySpotsProvider, (_, _) {});
    c.listen(mapNearbyPostsProvider, (_, _) {});
    await c.read(allSpotsIncludingMergedProvider.future);
    await c.read(postsFeedProvider.future);
    await c.read(currentLocationProvider.future);
  }

  List<String> nearby() => c.read(mapNearbySpotsProvider).map((s) => s.spot.id).toList();

  test('rayon 1 km par défaut autour de moi, sans spot fusionné (GEO-16, SPOT-27)', () async {
    await ready();
    expect(nearby(), ['near']);
    c.read(mapStateProvider.notifier).setRadius(2);
    expect(nearby(), ['near', 'mid']);
  });

  test('le rayon est borné à 100 m – 10 km (GEO-15)', () {
    final n = c.read(mapStateProvider.notifier);
    n.setRadius(50);
    expect(c.read(mapStateProvider).radiusKm, 10);
    n.setRadius(0.01);
    expect(c.read(mapStateProvider).radiusKm, 0.1);
    expect(radiusSteps.first, 0.1);
    expect(radiusSteps.last, 10);
    expect(radiusStepIndex(1), 9);
  });

  test('le repère remplace ma position comme centre (GEO-14)', () async {
    await ready();
    c.read(mapStateProvider.notifier)
      ..setRadius(0.5)
      ..placePin(const GeoPosition(48.8443, 2.3740));
    expect(nearby(), ['far']);
    c.read(mapStateProvider.notifier).aroundMe();
    expect(c.read(mapStateProvider).pin, isNull);
    expect(nearby(), ['near']);
  });

  test('filtre de catégorie, et posts du rayon triés par distance', () async {
    await ready();
    final n = c.read(mapStateProvider.notifier)..setRadius(5);
    expect(c.read(mapNearbyPostsProvider).map((p) => p.post.id), ['p2', 'p1', 'p3']);
    n.setCategory(Category.streetArt);
    expect(nearby(), ['mid']);
    expect(c.read(mapNearbyPostsProvider).map((p) => p.post.id), ['p1']);
  });

  test('focusSpot ouvre l\'aperçu et retire un filtre qui cacherait le spot', () async {
    await ready();
    final n = c.read(mapStateProvider.notifier)..setCategory(Category.park);
    n.focusSpot(spots[0]);
    final s = c.read(mapStateProvider);
    expect(s.selectedSpotId, 'near');
    expect(s.category, isNull);
    expect(s.focusSerial, 1);
  });
}
