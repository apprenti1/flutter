import 'geo_position.dart';
import 'value_equality.dart';

/// Résultat de géocodage (`/geocode/search` et `/geocode/reverse`).
class Place with ValueEquality {
  const Place({required this.label, required this.lat, required this.lng});

  final String label;
  final double lat;
  final double lng;

  GeoPosition get position => GeoPosition(lat, lng);

  factory Place.fromJson(Map<String, dynamic> json) => Place(
    label: json['label'] as String? ?? '',
    lat: (json['lat'] as num).toDouble(),
    lng: (json['lng'] as num).toDouble(),
  );

  @override
  List<Object?> get props => [label, lat, lng];
}
