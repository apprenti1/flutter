import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/usecases.dart';
import '../providers/spot_providers.dart';

/// Note moyenne en grand + répartition des notes 5 → 1 (NOTE-12).
/// Les barres s'animent quand la répartition change.
class RatingHistogram extends StatelessWidget {
  const RatingHistogram({super.key, required this.spot, this.showCounts = false});

  final Spot spot;

  /// Desktop : nombre de votes au bout de chaque barre.
  final bool showCounts;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lang = context.languageCode;
    return Row(
      children: [
        SizedBox(
          width: 96,
          child: Column(
            children: [
              Text(
                spot.ratingCount == 0 ? '–' : formatRating(spot.ratingAverage, lang),
                style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w700, height: 1),
              ),
              const SizedBox(height: 8),
              RatingStars(value: spot.ratingAverage, size: 16),
              const SizedBox(height: 4),
              Text(
                context.l10n.coreRatingCount(spot.ratingCount, formatCount(spot.ratingCount, lang)),
                style: TextStyle(color: colors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            children: [
              for (var stars = 5; stars >= 1; stars--)
                _HistogramBar(spot: spot, stars: stars, showCount: showCounts),
            ],
          ),
        ),
      ],
    );
  }
}

class _HistogramBar extends StatelessWidget {
  const _HistogramBar({required this.spot, required this.stars, required this.showCount});

  final Spot spot;
  final int stars;
  final bool showCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final share = histogramShare(spot.ratingHistogram, stars);
    const label = TextStyle(fontSize: 12);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(width: 14, child: Text('$stars', style: label.copyWith(color: colors.muted))),
          const SizedBox(width: 6),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 8,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: colors.surface2),
                    // La barre glisse vers sa nouvelle longueur (0 → part).
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: share),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (_, value, _) => FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: value,
                        child: ColoredBox(color: colors.star),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (showCount)
            SizedBox(
              width: 44,
              child: Text('${spot.ratingHistogram[stars] ?? 0}', textAlign: TextAlign.right,
                  style: label.copyWith(color: colors.muted)),
            ),
        ],
      ),
    );
  }
}

/// « Votre note » : 5 étoiles modifiables. Optimiste : l'étoile touchée
/// s'allume tout de suite. **Seul ce widget se reconstruit** (il lit
/// `myRatingProvider(spotId)`), pas la page.
class MyRatingCard extends ConsumerWidget {
  const MyRatingCard({super.key, required this.spotId, this.compact = false});

  final String spotId;

  /// Desktop : titre et étoiles sur une ligne.
  final bool compact;

  Future<void> _rate(BuildContext context, WidgetRef ref, int value) async {
    final l10n = context.l10n;
    try {
      await ref.read(myRatingControllerProvider(spotId).notifier).rate(value);
      if (context.mounted) showInfoSnackBar(context, l10n.ratingThanks(value));
    } catch (e) {
      if (context.mounted) showErrorSnackBar(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final mine = ref.watch(myRatingProvider(spotId));
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.ratingYours, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        Text(
          mine == null ? l10n.ratingTapToRate : l10n.ratingYouGave(mine),
          style: TextStyle(color: colors.muted, fontSize: 12.5),
        ),
      ],
    );
    final stars = RatingStars(
      key: const ValueKey('my-rating-stars'),
      value: (mine ?? 0).toDouble(),
      size: compact ? 28 : 34,
      onChanged: (v) => _rate(context, ref, v),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.line),
      ),
      child: compact
          ? Row(children: [Expanded(child: texts), stars])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [texts, const SizedBox(height: 6), stars]),
    );
  }
}
