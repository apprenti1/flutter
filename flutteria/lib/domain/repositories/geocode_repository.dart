import '../entities/entities.dart';

/// Géocodage par le proxy de l'API (la clé Geoapify reste sur le serveur).
abstract interface class GeocodeRepository {
  /// `GET /geocode/search` : 5 résultats au plus. [lang] = `fr` ou `en`.
  Future<List<Place>> search(String query, {String lang = 'fr'});

  /// `GET /geocode/reverse` : adresse d'une position, ou `null`.
  Future<Place?> reverse(GeoPosition position, {String lang = 'fr'});
}
