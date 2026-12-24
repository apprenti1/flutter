import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/utils/distance_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/usecases.dart';
import '../providers/spot_providers.dart';

/// Couverture du spot (Hero `spot-cover-<id>` depuis la carte, la liste ou
/// la recherche), assombrie en bas, avec catégorie et nom par-dessus.
class SpotCover extends StatelessWidget {
  const SpotCover({super.key, required this.spot, this.height = 210, this.radius = 0, this.footer});

  final Spot spot;
  final double height;
  final double radius;

  /// Ligne sous le nom (desktop : adresse et distance).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'spot-cover-${spot.id}',
              child: NetworkMedia(url: spot.coverUrl, fallbackIcon: categoryIcon(spot.category)),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.45, 1],
                  colors: [Colors.transparent, Color(0xB3000000)],
                ),
              ),
            ),
            Positioned(left: 16, right: 16, bottom: 12, child: _CoverTitle(spot: spot, footer: footer)),
          ],
        ),
      ),
    );
  }
}

class _CoverTitle extends StatelessWidget {
  const _CoverTitle({required this.spot, this.footer});

  final Spot spot;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(20)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(categoryIcon(spot.category), size: 14, color: Colors.white),
              const SizedBox(width: 6),
              Text(categoryLabel(context.l10n, spot.category),
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(spot.title,
            style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w700, height: 1.15)),
        ?footer,
      ],
    );
  }
}

/// « Rue Dénoyez, 75020 Paris · à 1,1 km ».
class SpotAddressLine extends ConsumerWidget {
  const SpotAddressLine({super.key, required this.spot, this.color, this.fontSize = 14});

  final Spot spot;
  final Color? color;
  final double fontSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final distance = ref.watch(spotDistanceProvider(spot.id));
    final muted = color ?? context.colors.muted;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.place_outlined, size: fontSize + 4, color: color ?? context.colors.primary),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: spot.address.isEmpty ? spot.title : spot.address),
              if (distance != null)
                TextSpan(text: ' · ${distanceText(context.l10n, distance)}', style: TextStyle(color: muted)),
            ]),
            style: TextStyle(fontSize: fontSize, color: color),
          ),
        ),
      ],
    );
  }
}

/// Étoiles + « 4,8 · 211 avis », puis « 2 post(s) · 1 vidéo(s) ».
class SpotRatingLine extends ConsumerWidget {
  const SpotRatingLine({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final lang = context.languageCode;
    final posts = ref.watch(postsBySpotProvider(spot.id)).value ?? const <Post>[];
    final videos = posts.where((p) => p.hasVideo).length;
    final muted = TextStyle(color: colors.muted, fontSize: 13);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        RatingStars(value: spot.ratingAverage, size: 16),
        if (spot.ratingCount > 0)
          Text(formatRating(spot.ratingAverage, lang), style: const TextStyle(fontWeight: FontWeight.w600)),
        Text(
          spot.ratingCount == 0
              ? l10n.spotNoReviews
              : '· ${l10n.coreRatingCount(spot.ratingCount, formatCount(spot.ratingCount, lang))}',
          style: muted,
        ),
        Text(
          [l10n.spotPostsCount(posts.length), if (videos > 0) l10n.spotVideosCount(videos)].join(' · '),
          style: muted,
        ),
      ],
    );
  }
}

/// Description, tags et « Spot créé par @pseudo ».
class SpotAbout extends StatelessWidget {
  const SpotAbout({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (spot.description.isNotEmpty) ...[
          Text(spot.description, style: const TextStyle(fontSize: 14.5, height: 1.45)),
          const SizedBox(height: 8),
        ],
        if (spot.tags.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            children: [for (final t in spot.tags) Text('#$t', style: TextStyle(color: colors.primary, fontSize: 14.5))],
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

/// « Spot créé par » + avatar et pseudo du créateur (ouvre son profil).
class SpotCreator extends ConsumerWidget {
  const SpotCreator({super.key, required this.spot, this.prefix});

  final Spot spot;

  /// Texte avant le pseudo (« Spot créé par » / « Ajouté par »).
  final String? prefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final author = ref.watch(userProvider(spot.authorId)).value;
    final name = author?.handle.isNotEmpty == true ? author!.handle : spot.authorName;
    return InkWell(
      onTap: () => context.openUser(spot.authorId),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(prefix ?? context.l10n.spotCreatedBy, style: TextStyle(color: context.colors.muted, fontSize: 12.5)),
          const SizedBox(width: 6),
          AppAvatar(url: author?.avatarUrl, size: 20),
          const SizedBox(width: 5),
          Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}
