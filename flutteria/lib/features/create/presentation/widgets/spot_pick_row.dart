import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/utils/distance_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../domain/entities/entities.dart';

/// Ligne de choix d'un spot : couverture, nom, « catégorie · distance ·
/// n post(s) », adresse, puis un chevron, une coche ([selected]) ou un
/// bouton ([actionLabel], ex. « Utiliser ce spot »).
class SpotPickRow extends StatelessWidget {
  const SpotPickRow({
    super.key,
    required this.spot,
    this.distanceKm,
    this.selected = false,
    this.onTap,
    this.actionLabel,
  });

  final Spot spot;
  final double? distanceKm;
  final bool selected;
  final VoidCallback? onTap;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected ? colors.primary.withValues(alpha: 0.06) : colors.bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? colors.primary : colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: NetworkMedia(
                  url: spot.coverUrl,
                  width: 56,
                  height: 56,
                  fallbackIcon: categoryIcon(spot.category),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SpotTexts(spot: spot, distanceKm: distanceKm),
              ),
              const SizedBox(width: 8),
              _Trailing(selected: selected, actionLabel: actionLabel, onTap: onTap),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpotTexts extends StatelessWidget {
  const _SpotTexts({required this.spot, required this.distanceKm});
  final Spot spot;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.colors.muted;
    final details = [
      categoryLabel(l10n, spot.category),
      if (distanceKm != null) distanceText(l10n, distanceKm!),
      l10n.createPostsCount(spot.postCount),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          spot.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Text(
          details,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12.5, color: muted),
        ),
        if (spot.address.isNotEmpty)
          Text(
            spot.address,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: muted),
          ),
      ],
    );
  }
}

class _Trailing extends StatelessWidget {
  const _Trailing({required this.selected, required this.actionLabel, required this.onTap});
  final bool selected;
  final String? actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = actionLabel;
    if (label != null) {
      return FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 34),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
        ),
        child: Text(label),
      );
    }
    return selected
        ? Icon(Icons.check_circle, color: colors.primary, size: 24)
        : Icon(Icons.chevron_right, color: colors.muted);
  }
}
