import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/usecases.dart';
import '../../../spot/presentation/widgets/spot_bookmark_button.dart';
import '../providers/map_providers.dart';
import 'map_controls.dart';

/// Aperçu du spot touché sur la carte. Il glisse et apparaît en fondu
/// (AnimatedSwitcher) ; « Voir le spot » ouvre la page Spot avec un Hero
/// sur la couverture.
class MapPreview extends ConsumerWidget {
  const MapPreview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(mapStateProvider.select((s) => s.selectedSpotId));
    final spot = id == null ? null : ref.watch(spotsByIdProvider)[id];
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(animation),
          child: child,
        ),
      ),
      child: spot == null ? const SizedBox.shrink() : _PreviewCard(key: ValueKey(spot.id), spot: spot),
    );
  }
}

class _PreviewCard extends ConsumerWidget {
  const _PreviewCard({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final distance = haversineKm(ref.watch(mapCenterProvider), spot.location);
    final meta = [
      categoryLabel(l10n, spot.category),
      shortDistance(distance, context.languageCode),
      l10n.spotPostsCount(spot.postCount),
    ].join(' · ');
    return Material(
      color: colors.bg,
      elevation: 12,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => context.openSpot(spot.id),
              child: Hero(
                tag: 'spot-cover-${spot.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: NetworkMedia(
                    url: spot.coverUrl, width: 92, height: 92, fallbackIcon: categoryIcon(spot.category)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _PreviewDetails(spot: spot, meta: meta)),
          ],
        ),
      ),
    );
  }
}

class _PreviewDetails extends ConsumerWidget {
  const _PreviewDetails({required this.spot, required this.meta});

  final Spot spot;
  final String meta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final rating = spot.ratingCount == 0
        ? Text(l10n.spotNoReviews, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: colors.muted, fontSize: 12.5))
        : Text.rich(TextSpan(children: [
            TextSpan(
              text: formatRating(spot.ratingAverage, context.languageCode),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: ' (${formatCount(spot.ratingCount, context.languageCode)})',
                style: TextStyle(color: colors.muted)),
          ]), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(spot.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            ),
            InkWell(
              customBorder: const CircleBorder(),
              onTap: () => ref.read(mapStateProvider.notifier).select(null),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(Icons.close, size: 20, color: colors.muted, semanticLabel: l10n.commonClose),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: colors.muted, fontSize: 12.5)),
        const SizedBox(height: 4),
        Row(children: [
          RatingStars(value: spot.ratingAverage, size: 14),
          const SizedBox(width: 4),
          Flexible(child: rating),
        ]),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => context.openSpot(spot.id),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: Text(l10n.mapSeeSpot, overflow: TextOverflow.ellipsis),
              ),
            ),
            SpotBookmarkButton(spotId: spot.id),
          ],
        ),
      ],
    );
  }
}
