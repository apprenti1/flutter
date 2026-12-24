import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/layout/breakpoints.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/router/tab_events.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/providers.dart';
import '../providers/map_providers.dart';
import '../widgets/map_controls.dart';
import '../widgets/map_preview.dart';
import '../widgets/map_sheet.dart';
import '../widgets/map_side_panel.dart';
import '../widgets/map_view.dart';

/// Onglet Carte (`/map`) : carte OSM avec clusters, repère, rayon, filtres,
/// aperçu et liste des spots et posts du rayon. Feuille en bas sur mobile,
/// panneau à gauche sur desktop (≥ 900 px).
class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Quitter l'onglet le remet à son état de base (NAV, `resetMap`).
    ref.listen(tabEventProvider, (_, event) {
      if (event?.tab == AppTab.map && event?.kind == TabEventKind.left) {
        ref.read(mapStateProvider.notifier).reset();
      }
    });
    _focusSpotFromLink(context, ref);
    final spots = ref.watch(mapSpotsProvider.select((v) => v.hasError ? v.error : null));
    if (spots != null) {
      return ErrorView(error: spots, onRetry: () => ref.invalidate(allSpotsIncludingMergedProvider));
    }
    return LayoutBuilder(
      builder: (context, constraints) => context.isDesktop
          ? const _DesktopMap()
          : _MobileMap(height: constraints.maxHeight),
    );
  }
}

/// `/map?spot=<id>` (menu d'un post « Voir sur la carte », notification) :
/// centre la carte sur ce spot et ouvre son aperçu, une seule fois, puis
/// retire le paramètre de l'adresse.
void _focusSpotFromLink(BuildContext context, WidgetRef ref) {
  if (GoRouter.maybeOf(context) == null) return; // tests sans routeur
  final spotId = GoRouterState.of(context).uri.queryParameters['spot'];
  if (spotId == null) return;
  final spot = ref.watch(spotsByIdProvider.select((m) => m[spotId]));
  if (spot == null) return; // spots pas encore chargés : on réessaiera au prochain build
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    ref.read(mapStateProvider.notifier).focusSpot(spot);
    context.go(Routes.map);
  });
}

class _MobileMap extends StatelessWidget {
  const _MobileMap({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: MapView(
            // Le cercle reste visible au-dessus de la feuille à mi-hauteur.
            fitPadding: EdgeInsets.fromLTRB(20, 110, 20, mapSheetCollapsedHeight + 30),
            overlays: [
              Align(alignment: Alignment.topCenter, child: MapCategoryChips()),
              MapFloatingButtons(),
              MapLongPressHint(),
            ],
          ),
        ),
        const Positioned(left: 12, right: 12, bottom: mapSheetCollapsedHeight + 12, child: MapPreview()),
        Positioned.fill(child: MapBottomSheet(availableHeight: height)),
      ],
    );
  }
}

class _DesktopMap extends StatelessWidget {
  const _DesktopMap();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        SizedBox(width: 390, child: MapSidePanel()),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: MapView(overlays: [MapZoomButtons()])),
              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(child: SizedBox(width: 420, child: MapPreview())),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
