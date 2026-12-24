import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/location/location_providers.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/usecases.dart';
import '../providers/map_providers.dart';
import 'map_view.dart';

/// Distance courte sans « à » : `10 m`, `1,0 km` (liste, curseur).
String shortDistance(double km, String languageCode) {
  final d = formatDistance(km, languageCode);
  return d.meters ? '${d.value} m' : '${d.value} km';
}

/// « Autour de moi » : relit le GPS et recadre la carte sur ma position.
void goAroundMe(WidgetRef ref) {
  ref.invalidate(currentLocationProvider);
  ref.read(mapStateProvider.notifier).aroundMe();
}

/// Filtres de catégorie. Mobile : pastilles qui défilent sur la carte ;
/// desktop ([wrap]) : pastilles sur plusieurs lignes dans le panneau.
class MapCategoryChips extends ConsumerWidget {
  const MapCategoryChips({super.key, this.wrap = false});

  final bool wrap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(mapStateProvider.select((s) => s.category));
    final chips = [
      for (final c in <Category?>[null, ...Category.values])
        _MapChip(category: c, selected: c == current, floating: !wrap),
    ];
    if (wrap) return Wrap(spacing: 6, runSpacing: 6, children: chips);
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }
}

class _MapChip extends ConsumerWidget {
  const _MapChip({required this.category, required this.selected, required this.floating});

  final Category? category;
  final bool selected;

  /// Pastille posée sur la carte (fond, ombre, couleur primaire si active).
  final bool floating;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    void onTap() => ref.read(mapStateProvider.notifier).setCategory(category);
    if (!floating) return CategoryChip(category: category, selected: selected, onTap: onTap);
    final fg = selected ? colors.onPrimary : colors.fg;
    final c = category;
    return Material(
      color: selected ? colors.primary : colors.bg,
      elevation: 2,
      shape: StadiumBorder(side: BorderSide(color: selected ? colors.primary : colors.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(c == null ? Icons.apps : categoryIcon(c), size: 16, color: fg),
              const SizedBox(width: 6),
              Text(
                c == null ? context.l10n.commonAll : categoryLabel(context.l10n, c),
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Boutons flottants de la carte mobile : « Poser un signet » (au centre de
/// la carte, d'où `MapCamera.of`) et « Autour de moi ».
class MapFloatingButtons extends ConsumerWidget {
  const MapFloatingButtons({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Align(
      alignment: Alignment.topRight,
      child: Padding(
        padding: const EdgeInsets.only(top: 56, right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            MapPillButton(
              icon: Icons.bookmark,
              iconColor: colors.like,
              label: l10n.mapDropPin,
              onTap: () => ref.read(mapStateProvider.notifier).placePin(toGeo(MapCamera.of(context).center)),
            ),
            const SizedBox(height: 8),
            MapPillButton(
              icon: Icons.near_me,
              iconColor: colors.primary,
              label: l10n.mapNearMe,
              onTap: () => goAroundMe(ref),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouton arrondi blanc avec ombre, posé sur la carte.
class MapPillButton extends StatelessWidget {
  const MapPillButton({super.key, required this.icon, required this.label, required this.onTap, this.iconColor});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.bg,
      elevation: 4,
      shape: StadiumBorder(side: BorderSide(color: colors.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bulle d'aide « Appui long… », masquée dès qu'un repère est posé.
class MapLongPressHint extends ConsumerWidget {
  const MapLongPressHint({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasPin = ref.watch(mapStateProvider.select((s) => s.pin != null));
    return IgnorePointer(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 166),
          child: AnimatedOpacity(
            opacity: hasPin ? 0 : 1,
            duration: const Duration(milliseconds: 250),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
              child: Text(
                context.l10n.mapLongPressHint,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Curseur du rayon, 100 m → 10 km (GEO-15). Seuls ce curseur, le cercle et
/// la liste se reconstruisent pendant le glissement.
class RadiusSlider extends ConsumerWidget {
  const RadiusSlider({super.key, this.showLabel = true});

  /// Mobile : « Rayon » à gauche et la valeur à droite. Desktop : curseur seul.
  final bool showLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final km = ref.watch(mapStateProvider.select((s) => s.radiusKm));
    final slider = Slider(
      value: radiusStepIndex(km).toDouble(),
      max: (radiusSteps.length - 1).toDouble(),
      divisions: radiusSteps.length - 1,
      label: shortDistance(km, context.languageCode),
      semanticFormatterCallback: (_) => shortDistance(km, context.languageCode),
      onChanged: (v) => ref.read(mapStateProvider.notifier).setRadius(radiusSteps[v.round()]),
    );
    // Pas de points de graduation : un curseur continu comme la maquette.
    final themed = SliderTheme(
      data: SliderTheme.of(context).copyWith(tickMarkShape: SliderTickMarkShape.noTickMark),
      child: slider,
    );
    if (!showLabel) return themed;
    return Row(
      children: [
        Text(
          context.l10n.mapRadius,
          style: TextStyle(color: context.colors.muted, fontWeight: FontWeight.w600, fontSize: 13),
        ),
        Expanded(child: themed),
        SizedBox(
          width: 60,
          child: Text(
            shortDistance(km, context.languageCode),
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
