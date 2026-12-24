import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/usecases/usecases.dart';

import 'fixtures.dart';

void main() {
  group('haversineKm (GEO-01, GEO-02)', () {
    const tolerance = 0.005;
    final expected = {
      's10': 0.04, 's6': 0.41, 's12': 0.54, 's7': 0.55, 's2': 0.61, 's3': 1.12,
      's1': 1.24, 's4': 2.06, 's8': 2.62, 's5': 2.68, 's9': 3.05, 's11': 3.68,
    };
    for (final s in mockupSpots) {
      test('République → ${s.id}', () {
        expect(haversineKm(republique, s.location), closeTo(expected[s.id]!, tolerance));
      });
    }

    test('autres vecteurs', () {
      expect(haversineKm(const GeoPosition(0, 0), const GeoPosition(0, 1)), closeTo(111.19, tolerance));
      expect(haversineKm(const GeoPosition(0, 0), const GeoPosition(0, 180)), closeTo(20015.09, tolerance));
      expect(
        haversineKm(const GeoPosition(48.8566, 2.3522), const GeoPosition(45.7640, 4.8357)),
        closeTo(391.50, tolerance),
      );
      expect(haversineKm(mockupSpots[0].location, mockupSpots[3].location), closeTo(1.71, tolerance));
    });

    test('symétrie et même point', () {
      final a = mockupSpots[0].location, b = mockupSpots[5].location;
      expect(haversineKm(a, a), 0);
      expect(haversineKm(a, b), closeTo(haversineKm(b, a), 1e-12));
    });
  });

  group('spotsWithinRadius (GEO-03, GEO-04, GEO-16)', () {
    List<String> ids(double radius, [GeoPosition center = republique]) =>
        spotsWithinRadius(mockupSpots, center, radius).map((x) => x.spot.id).toList();

    test('depuis République', () {
      expect(ids(1), ['s10', 's6', 's12', 's7', 's2']);
      expect(ids(2), ['s10', 's6', 's12', 's7', 's2', 's3', 's1']);
      expect(ids(3).length, 10);
      expect(ids(3), isNot(contains('s9')));
      expect(ids(3.05).length, 11);
      expect(ids(4).length, 12);
    });

    test('repère (48.8700, 2.3700)', () {
      const pin = GeoPosition(48.8700, 2.3700);
      expect(ids(0.1, pin), isEmpty);
      expect(ids(0.5, pin), ['s6', 's7']);
      expect(ids(1, pin), ['s6', 's7', 's3', 's10', 's1']);
      expect(ids(1.01, pin).last, 's12');
    });

    test('les spots fusionnés sont exclus (SPOT-27)', () {
      final spots = [...mockupSpots, spotAt('sx', 48.8674, 2.3636, status: SpotStatus.merged)];
      expect(spotsWithinRadius(spots, republique, 1).map((x) => x.spot.id), isNot(contains('sx')));
    });

    test('égalité de distance : createdAt décroissant', () {
      final old = spotAt('old', 48.8, 2.3, createdAt: DateTime(2026, 1, 1));
      final recent = spotAt('new', 48.8, 2.3, createdAt: DateTime(2026, 6, 1));
      expect(
        spotsWithinRadius([old, recent], const GeoPosition(48.8, 2.3), 1).map((x) => x.spot.id),
        ['new', 'old'],
      );
    });

    test('clampRadiusKm (GEO-15)', () {
      expect(clampRadiusKm(0.05), 0.1);
      expect(clampRadiusKm(25), 10);
      expect(clampRadiusKm(1), 1);
    });
  });

  group('nearbyDuplicates (SPOT-24)', () {
    List<String> dup(double lat, double lng) =>
        nearbyDuplicates(mockupSpots, GeoPosition(lat, lng)).map((x) => x.spot.id).toList();

    test('vecteurs §5.4.2', () {
      expect(dup(48.8725, 2.3657), ['s7']);
      expect(dup(48.8714, 2.3651), ['s6']);
      expect(dup(48.8718, 2.3652), ['s7']);
      expect(dup(48.87145, 2.3650), isEmpty);
      expect(dup(48.8716, 2.3652), isEmpty);
      expect(dup(48.8740, 2.3660), isEmpty);
      expect(dup(48.8674, 2.3636), ['s10']);
    });

    test('borne incluse à 50 m', () {
      final s = mockupSpots[5];
      final d = haversineKm(s.location, const GeoPosition(48.87145, 2.3650)) * 1000;
      expect(
        nearbyDuplicates([s], const GeoPosition(48.87145, 2.3650), maxMeters: d),
        hasLength(1),
      );
    });

    test('suggestions de création : 1 km, 10 au plus (POST-16)', () {
      expect(nearbySuggestions(mockupSpots, republique).map((x) => x.spot.id),
          ['s10', 's6', 's12', 's7', 's2']);
      expect(nearbySuggestions(mockupSpots, republique, radiusKm: 10, max: 3), hasLength(3));
    });
  });

  group('formatDistance (GEO-05)', () {
    test('km avec séparateur de langue', () {
      expect(formatDistance(1.234, 'fr'), (value: '1,2', meters: false));
      expect(formatDistance(1.234, 'en'), (value: '1.2', meters: false));
    });
    test('moins d\'un km en mètres', () {
      expect(formatDistance(0.413, 'fr'), (value: '413', meters: true));
    });
    test('formatCount et formatRating', () {
      expect(formatCount(1520, 'en'), '1,520');
      expect(formatCount(1520, 'fr'), '1\u202f520');
      expect(formatCount(42, 'fr'), '42');
      expect(formatRating(4.6, 'fr'), '4,6');
      expect(formatDuration(const Duration(seconds: 75)), '1:15');
    });
  });
}
