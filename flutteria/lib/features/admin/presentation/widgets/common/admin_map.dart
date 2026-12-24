// Petites cartes du back-office (déplacement proposé, édition de spot, fusion) :
// flutter_map + tuiles OpenStreetMap, sans clé.
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/spot_colors.dart';
import '../../../../../domain/entities/entities.dart';

LatLng toLatLng(GeoPosition p) => LatLng(p.lat, p.lng);

/// Couche de tuiles OpenStreetMap.
class AdminTileLayer extends StatelessWidget {
  const AdminTileLayer({super.key});

  @override
  Widget build(BuildContext context) => TileLayer(
    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    userAgentPackageName: 'fr.hainu.spotshare',
  );
}

enum PinKind { before, after, current, other }

/// Épingle de la maquette : rouge (avant), couleur principale (après / spot),
/// petit point gris (spots voisins).
class AdminPin extends StatelessWidget {
  const AdminPin({super.key, required this.kind, this.label});

  final PinKind kind;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (kind == PinKind.other) {
      return Tooltip(
        message: label ?? '',
        child: Container(
          decoration: BoxDecoration(
            color: colors.muted,
            shape: BoxShape.circle,
            border: Border.all(color: colors.bg, width: 2),
          ),
        ),
      );
    }
    final color = kind == PinKind.before ? colors.like : colors.primary;
    return Tooltip(
      message: label ?? '',
      child: Icon(Icons.location_on, size: 36, color: color, shadows: const [Shadow(blurRadius: 6)]),
    );
  }
}

/// Marqueur centré sur la pointe de l'épingle.
Marker adminMarker(GeoPosition p, PinKind kind, {String? label}) => Marker(
  point: toLatLng(p),
  width: kind == PinKind.other ? 14 : 36,
  height: kind == PinKind.other ? 14 : 36,
  alignment: kind == PinKind.other ? Alignment.center : Alignment.topCenter,
  child: AdminPin(kind: kind, label: label),
);

/// Carte « avant → après » d'une proposition de déplacement : 2 épingles et un trait.
class MoveMap extends StatelessWidget {
  const MoveMap({super.key, required this.from, required this.to, this.beforeLabel, this.afterLabel, this.height = 192});

  final GeoPosition from;
  final GeoPosition to;
  final String? beforeLabel;
  final String? afterLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final same = from == to;
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: colors.line)),
      child: FlutterMap(
        options: MapOptions(
          initialCenter: toLatLng(from),
          initialZoom: 17,
          initialCameraFit: same
              ? null
              : CameraFit.coordinates(
                  coordinates: [toLatLng(from), toLatLng(to)],
                  padding: const EdgeInsets.all(50),
                  maxZoom: 18,
                ),
          interactionOptions: const InteractionOptions(flags: InteractiveFlag.drag | InteractiveFlag.pinchZoom | InteractiveFlag.scrollWheelZoom),
        ),
        children: [
          const AdminTileLayer(),
          PolylineLayer(
            polylines: [
              Polyline(points: [toLatLng(from), toLatLng(to)], color: colors.fg, strokeWidth: 2, pattern: StrokePattern.dashed(segments: const [6, 5])),
            ],
          ),
          MarkerLayer(
            markers: [
              adminMarker(from, PinKind.before, label: beforeLabel),
              adminMarker(to, PinKind.after, label: afterLabel),
            ],
          ),
        ],
      ),
    );
  }
}
