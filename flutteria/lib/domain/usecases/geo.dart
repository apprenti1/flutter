import 'dart:math' as math;

import '../entities/entities.dart';

/// Rayon moyen de la Terre en km (GEO-01, identique à `data.js`).
const double earthRadiusKm = 6371;

/// Distance en km entre deux positions, formule de Haversine (GEO-01).
double haversineKm(GeoPosition a, GeoPosition b) {
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(b.lat - a.lat);
  final dLng = rad(b.lng - a.lng);
  final h = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.lat)) * math.cos(rad(b.lat)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * earthRadiusKm * math.asin(math.sqrt(h));
}

/// Un spot et sa distance à un point de référence.
class SpotDistance {
  const SpotDistance(this.spot, this.distanceKm);
  final Spot spot;
  final double distanceKm;
}

/// Bornes du rayon de la carte : 100 m à 10 km (GEO-15).
const double minRadiusKm = 0.1;
const double maxRadiusKm = 10;

/// Ramène un rayon hors bornes à la borne la plus proche (GEO-15).
double clampRadiusKm(double km) => km.clamp(minRadiusKm, maxRadiusKm).toDouble();

/// Spots actifs à `distance ≤ rayon` (inclusif, GEO-03) autour de [center],
/// triés par distance croissante puis `createdAt` décroissant (GEO-04, GEO-16).
List<SpotDistance> spotsWithinRadius(
  Iterable<Spot> spots,
  GeoPosition center,
  double radiusKm,
) {
  final result = [
    for (final s in spots)
      if (!s.isMerged) SpotDistance(s, haversineKm(center, s.location)),
  ].where((x) => x.distanceKm <= radiusKm).toList();
  result.sort((a, b) {
    final byDistance = a.distanceKm.compareTo(b.distanceKm);
    if (byDistance != 0) return byDistance;
    final da = a.spot.createdAt ?? DateTime(0);
    final db = b.spot.createdAt ?? DateTime(0);
    return db.compareTo(da);
  });
  return result;
}

/// Tous les spots actifs triés par distance (sans limite de rayon).
List<SpotDistance> spotsByDistance(Iterable<Spot> spots, GeoPosition center) =>
    spotsWithinRadius(spots, center, double.infinity);

/// Doublons probables à moins de [maxMeters] mètres, borne incluse (SPOT-24).
List<SpotDistance> nearbyDuplicates(
  Iterable<Spot> spots,
  GeoPosition location, {
  double maxMeters = 50,
}) => spotsWithinRadius(spots, location, maxMeters / 1000);

/// Suggestions de spots à l'étape 3 de la création (POST-16) :
/// rayon 1 km, 10 au plus, triées par distance.
List<SpotDistance> nearbySuggestions(
  Iterable<Spot> spots,
  GeoPosition position, {
  double radiusKm = 1,
  int max = 10,
}) => spotsWithinRadius(spots, position, radiusKm).take(max).toList();
