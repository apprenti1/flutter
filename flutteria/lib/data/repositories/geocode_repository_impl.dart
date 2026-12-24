import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/geocode_repository.dart';

class GeocodeRepositoryImpl implements GeocodeRepository {
  GeocodeRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<Place>> search(String query, {String lang = 'fr'}) async {
    final json = await _api.get('/geocode/search', query: {'q': query, 'lang': lang});
    return [
      for (final p in (json as List? ?? const []))
        if (p is Map) Place.fromJson(Map<String, dynamic>.from(p)),
    ];
  }

  @override
  Future<Place?> reverse(GeoPosition position, {String lang = 'fr'}) async {
    final json = await _api.get('/geocode/reverse', query: {
      'lat': '${position.lat}',
      'lng': '${position.lng}',
      'lang': lang,
    });
    return json is Map ? Place.fromJson(Map<String, dynamic>.from(json)) : null;
  }
}
