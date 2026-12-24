import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/location/location_providers.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/map_providers.dart';
import 'map_pins.dart';

/// Conversion domaine → latlong2 (le domaine ne dépend pas du paquet de carte).
LatLng toLatLng(GeoPosition p) => LatLng(p.lat, p.lng);
GeoPosition toGeo(LatLng p) => GeoPosition(p.latitude, p.longitude);

/// Points du cercle de rayon [radiusKm] autour de [center] (72 sommets).
List<LatLng> circlePoints(GeoPosition center, double radiusKm) {
  const distance = Distance();
  final c = toLatLng(center);
  return [for (var deg = 0; deg < 360; deg += 5) distance.offset(c, radiusKm * 1000, deg)];
}

/// Carte principale (onglet Carte).
///
/// Ce widget ne se reconstruit pas quand l'état change : chaque couche
/// (cercle, marqueurs, repère) est un `ConsumerWidget` qui ne lit que ce dont
/// elle a besoin. Faire glisser le curseur de rayon ne redessine que le cercle
/// et la liste, jamais les tuiles (pas de saccade).
class MapView extends ConsumerStatefulWidget {
  const MapView({super.key, this.fitPadding = const EdgeInsets.all(40), this.overlays = const []});

  /// Marges du cadrage du cercle (place laissée à la liste en bas sur mobile).
  final EdgeInsets fitPadding;

  /// Boutons posés sur la carte : ils peuvent lire la caméra avec `MapCamera.of`.
  final List<Widget> overlays;

  @override
  ConsumerState<MapView> createState() => _MapViewState();
}

class _MapViewState extends ConsumerState<MapView> {
  final _controller = MapController();
  var _ready = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Cadre le cercle de recherche (repère posé, « Autour de moi »).
  void _fitCircle() {
    if (!_ready) return;
    final bounds = LatLngBounds.fromPoints(
      circlePoints(ref.read(mapCenterProvider), ref.read(mapStateProvider).radiusKm),
    );
    _controller.fitCamera(CameraFit.bounds(bounds: bounds, padding: widget.fitPadding, maxZoom: 17));
  }

  /// Centre la carte sur le spot sélectionné (« Voir sur la carte »).
  void _focusSelected() {
    if (!_ready) return;
    final id = ref.read(mapStateProvider).selectedSpotId;
    final spot = ref.read(spotsByIdProvider)[id];
    if (spot == null) return;
    _controller.move(toLatLng(spot.location), math.max(_controller.camera.zoom, 16));
  }

  void _onTap(LatLng point) {
    final notifier = ref.read(mapStateProvider.notifier);
    if (ref.read(mapStateProvider).placing) {
      notifier.placePin(toGeo(point));
    } else {
      notifier.select(null);
    }
  }

  void _onReady() {
    _ready = true;
    if (ref.read(mapStateProvider).focusSerial > 0) {
      _focusSelected();
    } else {
      _fitCircle();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(mapStateProvider.select((s) => s.focusSerial), (_, _) => _focusSelected());
    ref.listen(mapStateProvider.select((s) => s.fitSerial), (_, _) => _fitCircle());
    // Le GPS répond après l'ouverture : on recadre sur la vraie position.
    ref.listen(currentPositionProvider, (_, _) {
      if (ref.read(mapStateProvider).pin == null) _fitCircle();
    });
    final pinLater = ref.read(mapStateProvider.notifier).placePin;
    return FlutterMap(
      mapController: _controller,
      options: MapOptions(
        initialCenter: toLatLng(ref.read(currentPositionProvider)),
        initialZoom: 14,
        minZoom: 3,
        maxZoom: 19,
        onMapReady: _onReady,
        onTap: (_, point) => _onTap(point),
        // Appui long (mobile) ou clic droit (web) : pose le repère (GEO-14).
        onLongPress: (_, point) => pinLater(toGeo(point)),
        onSecondaryTap: (_, point) => pinLater(toGeo(point)),
        interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
      ),
      children: [
        const OsmTiles(),
        const RadiusCircleLayer(),
        const SpotClusterLayer(),
        const UserPositionLayer(),
        const BookmarkPinLayer(),
        const OsmAttribution(),
        ...widget.overlays,
      ],
    );
  }
}

/// Cercle pointillé du rayon de recherche (GEO-15).
class RadiusCircleLayer extends ConsumerWidget {
  const RadiusCircleLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final center = ref.watch(mapCenterProvider);
    final radius = ref.watch(mapStateProvider.select((s) => s.radiusKm));
    final color = context.colors.like;
    return PolygonLayer(
      polygons: [
        Polygon(
          points: circlePoints(center, radius),
          color: color.withValues(alpha: 0.08),
          borderColor: color,
          borderStrokeWidth: 2,
          pattern: StrokePattern.dashed(segments: const [10, 7]),
        ),
      ],
    );
  }
}

/// Marqueurs des spots, regroupés en clusters (GEO-06). Un tap sur une
/// bulle zoome dessus ; un tap sur une épingle ouvre l'aperçu.
class SpotClusterLayer extends ConsumerWidget {
  const SpotClusterLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spots = ref.watch(mapSpotsProvider).value ?? const <Spot>[];
    final selected = ref.watch(mapStateProvider.select((s) => s.selectedSpotId));
    final byId = {for (final s in spots) s.id: s};
    return MarkerClusterLayerWidget(
      options: MarkerClusterLayerOptions(
        maxClusterRadius: 50,
        size: const Size(52, 52),
        padding: const EdgeInsets.all(60),
        maxZoom: 18,
        showPolygon: false,
        markers: [
          for (final s in spots)
            Marker(
              key: ValueKey(s.id),
              point: toLatLng(s.location),
              width: spotPinSize,
              height: spotPinSize,
              alignment: Alignment.topCenter, // la pointe est sur la position
              child: SpotPin(spot: s, selected: s.id == selected),
            ),
        ],
        onMarkerTap: (marker) {
          final id = (marker.key! as ValueKey<String>).value;
          ref.read(mapStateProvider.notifier).select(id);
        },
        builder: (context, markers) {
          final first = byId[(markers.first.key! as ValueKey<String>).value];
          return ClusterBubble(coverUrl: first?.coverUrl, count: markers.length);
        },
      ),
    );
  }
}

/// Point bleu de ma position.
class UserPositionLayer extends ConsumerWidget {
  const UserPositionLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentPositionProvider);
    return MarkerLayer(
      markers: [Marker(point: toLatLng(me), width: 18, height: 18, child: const UserDot())],
    );
  }
}

/// Repère posé par l'utilisateur, s'il existe.
class BookmarkPinLayer extends ConsumerWidget {
  const BookmarkPinLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pin = ref.watch(mapStateProvider.select((s) => s.pin));
    if (pin == null) return const SizedBox.shrink();
    return MarkerLayer(
      markers: [
        Marker(
          point: toLatLng(pin),
          width: 40,
          height: 50,
          alignment: Alignment.topCenter,
          child: const BookmarkPin(),
        ),
      ],
    );
  }
}

/// Boutons + / − (desktop, comme Leaflet).
class MapZoomButtons extends StatelessWidget {
  const MapZoomButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = MapController.of(context);
    final camera = MapCamera.of(context);
    final colors = context.colors;
    Widget button(IconData icon, double delta, String tooltip) => IconButton(
      tooltip: tooltip,
      icon: Icon(icon, size: 20),
      onPressed: () => controller.move(camera.center, camera.zoom + delta),
    );
    return Align(
      alignment: Alignment.topRight,
      child: Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.line),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [button(Icons.add, 1, '+'), button(Icons.remove, -1, '−')],
        ),
      ),
    );
  }
}
