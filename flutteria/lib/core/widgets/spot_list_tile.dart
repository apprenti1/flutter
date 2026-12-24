import 'package:material_ui/material_ui.dart';

import '../../domain/entities/entities.dart';
import '../../domain/usecases/format.dart';
import '../l10n/l10n.dart';
import '../theme/spot_colors.dart';
import '../utils/distance_text.dart';
import 'category_chip.dart';
import 'network_media.dart';

/// Ligne d'un spot (recherche, carte, création) : couverture, nom,
/// catégorie · distance · note, puis un bandeau de 3 vignettes (SEARCH-03).
class SpotListTile extends StatelessWidget {
  const SpotListTile({
    super.key,
    required this.spot,
    this.distanceKm,
    this.thumbnails = const [],
    this.onTap,
    this.trailing,
  });

  final Spot spot;
  final double? distanceKm;

  /// Vignettes des posts récents du spot (3 au plus affichées).
  final List<String> thumbnails;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final subtitle = [
      categoryLabel(l10n, spot.category),
      if (distanceKm != null) distanceText(l10n, distanceKm!),
      if (spot.ratingCount > 0) '★ ${formatRating(spot.ratingAverage, l10n.localeName)}',
    ].join(' · ');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: NetworkMedia(
                    url: spot.coverUrl,
                    width: 48,
                    height: 48,
                    fallbackIcon: categoryIcon(spot.category),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(spot.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: colors.muted, fontSize: 13)),
                    ],
                  ),
                ),
                ?trailing, // `?` : élément ajouté seulement s'il n'est pas null
              ],
            ),
            if (thumbnails.isNotEmpty) ...[
              const SizedBox(height: 8),
              _ThumbnailStrip(urls: thumbnails.take(3).toList()),
            ],
          ],
        ),
      ),
    );
  }
}

class _ThumbnailStrip extends StatelessWidget {
  const _ThumbnailStrip({required this.urls});

  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: i < urls.length
                  ? ClipRRect(borderRadius: BorderRadius.circular(6), child: NetworkMedia(url: urls[i]))
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ],
    );
  }
}
