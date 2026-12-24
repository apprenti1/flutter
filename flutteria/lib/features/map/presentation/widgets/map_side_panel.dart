import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../providers/map_providers.dart';
import 'map_controls.dart';
import 'map_results.dart';

/// Panneau gauche de la Carte desktop (maquette `renderMapControls` +
/// `renderMapList`) : repère, rayon, catégories, puis la liste.
class MapSidePanel extends StatelessWidget {
  const MapSidePanel({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(color: colors.bg, border: Border(right: BorderSide(color: colors.line))),
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            sliver: SliverList.list(
              children: [
                Text(l10n.navMap, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                const _PinCard(),
                const SizedBox(height: 16),
                Text(l10n.mapCategory.toUpperCase(),
                    style: TextStyle(fontSize: 12, color: colors.muted, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
                const SizedBox(height: 8),
                const MapCategoryChips(wrap: true),
                const SizedBox(height: 16),
                Divider(height: 1, color: colors.line),
                const SizedBox(height: 12),
                const MapListTabs(),
              ],
            ),
          ),
          const MapResultsSliver(),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

/// Carte « Signet » : où est le repère, Poser un signet / Autour de moi,
/// l'aide et le curseur du rayon.
class _PinCard extends ConsumerWidget {
  const _PinCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final pin = ref.watch(mapStateProvider.select((s) => s.pin));
    final placing = ref.watch(mapStateProvider.select((s) => s.placing));
    final km = ref.watch(mapStateProvider.select((s) => s.radiusKm));
    final where = pin == null
        ? l10n.mapPinAtMe
        : l10n.mapPinAt(pin.lat.toStringAsFixed(4), pin.lng.toStringAsFixed(4));
    final small = TextStyle(color: colors.muted, fontSize: 12);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(border: Border.all(color: colors.line), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.bookmark, size: 16, color: colors.like),
            const SizedBox(width: 6),
            Text(l10n.mapPinLabel, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
            Expanded(
              child: Text(' · $where', maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
            ),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: _PanelButton(
                icon: placing ? Icons.close : Icons.push_pin_outlined,
                label: placing ? l10n.commonCancel : l10n.mapDropPin,
                active: placing,
                onTap: () => ref.read(mapStateProvider.notifier).togglePlacing(),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _PanelButton(icon: Icons.my_location, label: l10n.mapNearMe, onTap: () => goAroundMe(ref)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(placing ? l10n.mapPlacingHint : l10n.mapDesktopHint, style: small),
          const SizedBox(height: 10),
          Row(children: [
            Text(l10n.mapRadiusValue(shortDistance(km, context.languageCode)),
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
            const Spacer(),
            Text(l10n.mapRadiusRange, style: small),
          ]),
          const RadiusSlider(showLabel: false),
        ],
      ),
    );
  }
}

class _PanelButton extends StatelessWidget {
  const _PanelButton({required this.icon, required this.label, required this.onTap, this.active = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = active ? colors.bg : colors.fg;
    return Material(
      color: active ? colors.fg : colors.surface2,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Flexible(
                child: Text(label, overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 13.5)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
