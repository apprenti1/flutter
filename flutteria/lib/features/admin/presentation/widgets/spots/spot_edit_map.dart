// Carte de la fiche spot : toucher la carte déplace l'épingle ; cercle du
// rayon anti-doublon (50 m) et petits points pour les spots voisins.
import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/spot_colors.dart';
import '../../../../../domain/entities/entities.dart';
import '../../../domain/admin_rules.dart';
import '../common/admin_map.dart';

class SpotEditMap extends StatelessWidget {
  const SpotEditMap({
    super.key,
    required this.spotId,
    required this.location,
    required this.neighbours,
    required this.onMove,
    this.height = 256,
  });

  final String spotId;
  final GeoPosition location;
  final List<Spot> neighbours;
  final ValueChanged<GeoPosition> onMove;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final near = [
      for (final s in neighbours)
        if (s.id != spotId && metersBetween(location, s.location) < 800) s,
    ];
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: colors.line)),
      child: FlutterMap(
        options: MapOptions(
          initialCenter: toLatLng(location),
          initialZoom: 16,
          onTap: (_, p) => onMove(GeoPosition(p.latitude, p.longitude)),
        ),
        children: [
          const AdminTileLayer(),
          CircleLayer(
            circles: [
              CircleMarker(
                point: toLatLng(location),
                radius: duplicateRadiusMeters.toDouble(),
                useRadiusInMeter: true,
                color: colors.primary.withValues(alpha: 0.15),
                borderColor: colors.primary,
                borderStrokeWidth: 1.5,
              ),
            ],
          ),
          MarkerLayer(
            markers: [
              for (final s in near) adminMarker(s.location, PinKind.other, label: s.title),
              adminMarker(location, PinKind.current),
            ],
          ),
        ],
      ),
    );
  }
}
