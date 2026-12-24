import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';

/// « Tous les posts (n) » + « Publier ici ».
class SpotPostsHeader extends ConsumerWidget {
  const SpotPostsHeader({super.key, required this.spotId, this.desktop = false});

  final String spotId;
  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final count = ref.watch(postsBySpotProvider(spotId).select((v) => v.value?.length ?? 0));
    final publish = desktop
        ? TextButton.icon(
            onPressed: () => context.openCreate(spotId: spotId),
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.spotPublishHere),
          )
        : FilledButton.icon(
            onPressed: () => context.openCreate(spotId: spotId),
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.spotPublishHere),
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          if (desktop) ...[Icon(Icons.grid_view, size: 16, color: colors.fg), const SizedBox(width: 8)],
          Expanded(
            child: Text(
              desktop ? l10n.spotPostsOfSpot(count) : l10n.spotAllPosts(count),
              style: desktop
                  ? const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1.2)
                  : const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          publish,
        ],
      ),
    );
  }
}

/// Grille de tous les posts visibles du spot (badge ▶ sur les vidéos), en
/// sliver. Un tap ouvre le post (Hero `post-media-<id>`).
class SpotPostsGrid extends ConsumerWidget {
  const SpotPostsGrid({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(postsBySpotProvider(spotId));
    return posts.when(
      loading: () => const SliverToBoxAdapter(
        child: Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
      ),
      error: (e, _) => SliverToBoxAdapter(
        child: ErrorView(error: e, onRetry: () => ref.invalidate(postsBySpotProvider(spotId))),
      ),
      data: (list) => list.isEmpty ? _NoPosts(spotId: spotId) : _Grid(posts: list),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.posts});

  final List<Post> posts;

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
      ),
      itemCount: posts.length,
      itemBuilder: (context, i) => PostGridTile(
        post: posts[i],
        heroTag: 'post-media-${posts[i].id}',
        onTap: () => context.openPost(posts[i].id),
      ),
    );
  }
}

class _NoPosts extends StatelessWidget {
  const _NoPosts({required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SliverToBoxAdapter(
      child: EmptyState(
        icon: Icons.photo_camera_outlined,
        message: '${l10n.spotNoPosts}\n${l10n.spotNoPostsHint}',
        action: OutlinedButton(
          onPressed: () => context.openCreate(spotId: spotId),
          child: Text(l10n.spotPublishHere),
        ),
      ),
    );
  }
}
