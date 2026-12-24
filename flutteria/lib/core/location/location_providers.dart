import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../domain/entities/entities.dart';

/// Résultat de la localisation : la position et sa provenance.
class UserLocation {
  const UserLocation(this.position, {required this.isFallback});

  final GeoPosition position;

  /// `true` si on n'a pas pu lire le GPS (permission refusée, web…) et qu'on
  /// utilise la place de la République (GEO-08).
  final bool isFallback;
}

/// Lit la position GPS une fois ; ne lève jamais d'erreur (GEO-08).
Future<UserLocation> readUserLocation() async {
  const fallback = UserLocation(GeoPosition.paris, isFallback: true);
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return fallback;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return fallback;
    }
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    ).timeout(const Duration(seconds: 8));
    return UserLocation(GeoPosition(p.latitude, p.longitude), isFallback: false);
  } catch (_) {
    return fallback;
  }
}

/// Position de l'utilisateur (avec repli). `ref.invalidate(currentLocationProvider)`
/// relit le GPS (bouton « Autour de moi »).
final currentLocationProvider = FutureProvider<UserLocation>((ref) => readUserLocation());

/// Position seule, toujours disponible : le repli tant que le GPS n'a pas répondu.
final currentPositionProvider = Provider<GeoPosition>(
  (ref) => ref.watch(currentLocationProvider).value?.position ?? GeoPosition.paris,
);
