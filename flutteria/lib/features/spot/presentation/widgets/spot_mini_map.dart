import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/location/location_providers.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../domain/entities/entities.dart';
import '../../../map/presentation/providers/map_providers.dart';
import '../../../map/presentation/widgets/map_pins.dart';
import '../../../map/presentation/widgets/map_view.dart';

/// Ouvre l'onglet Carte centré sur le spot, aperçu ouvert.
void showSpotOnMap(BuildContext context, WidgetRef ref, Spot spot) {
  ref.read(mapStateProvider.notifier).focusSpot(spot);
  context.go(Routes.map);
}

/// Mini-carte fixe de la page Spot (épingle du spot et ma position).
/// Un tap ouvre la Carte centrée sur le spot.
class SpotMiniMap extends ConsumerWidget {
  const SpotMiniMap({super.key, required this.spot, this.height = 144});

  final Spot spot;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentPositionProvider);
    return Semantics(
      button: true,
      label: context.l10n.spotSeeOnMap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.colors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: toLatLng(spot.location),
                initialZoom: 15,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                onTap: (_, _) => showSpotOnMap(context, ref, spot),
              ),
              children: [
                const OsmTiles(),
                MarkerLayer(markers: [
                  Marker(point: toLatLng(me), width: 18, height: 18, child: const UserDot()),
                  Marker(
                    point: toLatLng(spot.location),
                    width: spotPinSize,
                    height: spotPinSize,
                    alignment: Alignment.topCenter,
                    child: SpotPin(spot: spot),
                  ),
                ]),
                const OsmAttribution(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Carte desktop : mini-carte + adresse, coordonnées et « Voir sur la carte ».
class SpotLocationCard extends ConsumerWidget {
  const SpotLocationCard({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final small = TextStyle(color: colors.muted, fontSize: 12);
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: colors.line)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpotMiniMap(spot: spot, height: 200),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (spot.address.isNotEmpty) Text(spot.address, style: const TextStyle(fontSize: 12.5)),
                const SizedBox(height: 4),
                Text(
                  l10n.spotCoordinates(spot.location.lat.toStringAsFixed(4), spot.location.lng.toStringAsFixed(4)),
                  style: small,
                ),
                const SizedBox(height: 4),
                InkWell(
                  onTap: () => showSpotOnMap(context, ref, spot),
                  child: Text(l10n.spotSeeOnMap,
                      style: TextStyle(color: colors.primary, fontWeight: FontWeight.w600, fontSize: 12.5)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
