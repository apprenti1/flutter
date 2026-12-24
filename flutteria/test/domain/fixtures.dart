import 'package:flutteria/domain/entities/entities.dart';

/// Les 12 spots de maquettes/assets/data.js (coordonnées seulement).
Spot spotAt(String id, double lat, double lng, {SpotStatus status = SpotStatus.active, DateTime? createdAt}) => Spot(
  id: id,
  title: id,
  category: Category.other,
  location: GeoPosition(lat, lng),
  authorId: 'me',
  status: status,
  createdAt: createdAt,
);

final mockupSpots = [
  spotAt('s1', 48.8656, 2.3803),
  spotAt('s2', 48.8640, 2.3570),
  spotAt('s3', 48.8722, 2.3770),
  spotAt('s4', 48.8809, 2.3828),
  spotAt('s5', 48.8443, 2.3740),
  spotAt('s6', 48.8710, 2.3650),
  spotAt('s7', 48.8722, 2.3654),
  spotAt('s8', 48.8867, 2.3431),
  spotAt('s9', 48.8462, 2.3372),
  spotAt('s10', 48.8676, 2.3631),
  spotAt('s11', 48.8639, 2.3136),
  spotAt('s12', 48.8627, 2.3619),
];

const republique = GeoPosition(48.8674, 2.3636);
