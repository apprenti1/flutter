import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../providers/map_providers.dart';
import 'map_controls.dart';
import 'map_results.dart';

/// Hauteur visible de la feuille repliée : poignée, titre, rayon et onglets.
const double mapSheetCollapsedHeight = 150;

/// Feuille du bas de la Carte mobile : repliée, à mi-hauteur ou ouverte.
/// Elle se replie quand un aperçu s'ouvre et s'ouvre à moitié quand un
/// repère est posé (comme la maquette).
class MapBottomSheet extends ConsumerStatefulWidget {
  const MapBottomSheet({super.key, required this.availableHeight});

  /// Hauteur de la zone de la carte, pour convertir les pixels en fraction.
  final double availableHeight;

  @override
  ConsumerState<MapBottomSheet> createState() => _MapBottomSheetState();
}

class _MapBottomSheetState extends ConsumerState<MapBottomSheet> {
  final _controller = DraggableScrollableController();

  double get _collapsed => (mapSheetCollapsedHeight / widget.availableHeight).clamp(0.1, 0.5);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(double size) {
    if (!_controller.isAttached) return;
    _controller.animateTo(size, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
  }

  void _toggle() => _animateTo(_controller.size > _collapsed + 0.05 ? _collapsed : 0.8);

  @override
  Widget build(BuildContext context) {
    ref.listen(mapStateProvider.select((s) => s.selectedSpotId), (_, id) {
      if (id != null) _animateTo(_collapsed);
    });
    ref.listen(mapStateProvider.select((s) => s.pin), (_, pin) {
      if (pin != null) _animateTo(0.45);
    });
    final colors = context.colors;
    return DraggableScrollableSheet(
      controller: _controller,
      initialChildSize: _collapsed,
      minChildSize: _collapsed,
      maxChildSize: 0.85,
      snap: true,
      snapSizes: [_collapsed, 0.45, 0.85],
      builder: (context, scroll) => Material(
        color: colors.bg,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          side: BorderSide(color: colors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: CustomScrollView(
          controller: scroll,
          slivers: [
            SliverToBoxAdapter(child: _SheetHeader(onToggle: _toggle)),
            const MapResultsSliver(),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.onToggle});

  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      children: [
        Semantics(
          button: true,
          label: context.l10n.mapToggleList,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: colors.line, borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(height: 10),
                  const MapResultsHeader(),
                ],
              ),
            ),
          ),
        ),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: RadiusSlider()),
        const MapListTabs(underline: true),
      ],
    );
  }
}
