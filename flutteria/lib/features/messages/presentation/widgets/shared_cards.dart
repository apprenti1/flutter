import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/location/location_providers.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/usecases.dart';

/// Carte d'un spot partagé dans une conversation (MSG-10) : couverture,
/// « SPOT », titre, catégorie · distance · note. Un tap ouvre la page Spot ;
/// un spot fusionné ouvre le spot conservé.
class SharedSpotCard extends ConsumerWidget {
  const SharedSpotCard({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spots = ref.watch(spotsByIdProvider);
    var spot = spots[spotId];
    // Spot fusionné : on montre et on ouvre le spot conservé (SPOT-27).
    if (spot != null && spot.isMerged && spot.mergedInto != null) spot = spots[spot.mergedInto!];
    if (spot == null) return const UnavailableCard();
    final l10n = context.l10n;
    final colors = context.colors;
    final distance = formatDistance(
      haversineKm(ref.watch(currentPositionProvider), spot.location),
      context.languageCode,
    );
    final details = [
      categoryLabel(l10n, spot.category),
      '${distance.value} ${distance.meters ? 'm' : 'km'}',
      if (spot.ratingCount > 0) '★ ${formatRating(spot.ratingAverage, context.languageCode)}',
    ].join(' · ');
    final target = spot.id;
    return _CardFrame(
      width: 220,
      onTap: () => context.openSpot(target),
      children: [
        SizedBox(height: 112, width: double.infinity, child: NetworkMedia(url: spot.coverUrl)),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.location_on, size: 14, color: colors.primary),
                  const SizedBox(width: 4),
                  Text(
                    l10n.chatSpotLabel.toUpperCase(),
                    style: TextStyle(fontSize: 11, letterSpacing: 1, color: colors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(spot.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              Text(details, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.muted)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Carte d'un post partagé (MSG-10) : auteur, premier média (▶ si vidéo),
/// légende. Post masqué ou supprimé → « Contenu indisponible ».
class SharedPostCard extends ConsumerWidget {
  const SharedPostCard({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(postProvider(postId));
    return value.when(
      loading: () => const _CardFrame(width: 200, children: [SizedBox(height: 250)]),
      // Les règles refusent la lecture d'un post masqué : même affichage qu'absent.
      error: (_, _) => const UnavailableCard(),
      data: (post) => post == null || post.hidden ? const UnavailableCard() : _PostCardBody(post: post),
    );
  }
}

class _PostCardBody extends ConsumerWidget {
  const _PostCardBody({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final author = ref.watch(userProvider(post.authorId)).value;
    return _CardFrame(
      width: 200,
      onTap: () => context.openPost(post.id),
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              AppAvatar(url: author?.avatarUrl ?? post.authorAvatarUrl, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(author?.label ?? post.authorName, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
        AspectRatio(
          aspectRatio: 4 / 5,
          child: Stack(
            fit: StackFit.expand,
            children: [
              NetworkMedia(url: post.thumbnailUrl),
              if (post.hasVideo)
                const Positioned(top: 8, right: 8,
                    child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22)),
            ],
          ),
        ),
        if (post.caption.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(post.caption, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5, height: 1.3)),
          ),
      ],
    );
  }
}

/// « Ce contenu n'est plus disponible » (MSG-10).
class UnavailableCard extends StatelessWidget {
  const UnavailableCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(context.l10n.chatUnavailable,
          style: TextStyle(fontSize: 13, color: context.colors.muted)),
    );
  }
}

/// Cadre commun des cartes : bordure fine, coins arrondis, tap.
class _CardFrame extends StatelessWidget {
  const _CardFrame({required this.width, required this.children, this.onTap});

  final double width;
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      width: width,
      child: Material(
        color: colors.bg,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.line),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
        ),
      ),
    );
  }
}
