import 'value_equality.dart';

/// Position GPS (latitude, longitude en degrés).
///
/// Nommée `GeoPosition` pour ne pas se confondre avec `GeoPoint` de Firestore
/// ni `LatLng` de latlong2 (la couche présentation fait la conversion).
class GeoPosition with ValueEquality {
  const GeoPosition(this.lat, this.lng);

  final double lat;
  final double lng;

  /// Place de la République, Paris : position de repli sans GPS (data.js).
  static const paris = GeoPosition(48.8674, 2.3636);

  bool get isValid => lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180;

  Map<String, dynamic> toJson() => {'lat': lat, 'lng': lng};

  @override
  List<Object?> get props => [lat, lng];

  @override
  String toString() => 'GeoPosition($lat, $lng)';
}
