import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/post_grid_tile.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/search_providers.dart';

/// Champ vide (SEARCH-07) : recherches récentes puis grille « Explorer ».
class ExploreView extends ConsumerWidget {
  const ExploreView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AsyncValueView<List<Post>>(
      value: ref.watch(exploreProvider),
      data: (posts) => CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: RecentSearchList()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(l10n.searchExplore, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),
          if (posts.isEmpty)
            SliverToBoxAdapter(child: EmptyState(icon: Icons.explore_outlined, message: l10n.searchExploreEmpty))
          else
            SearchPostGrid(posts: posts),
        ],
      ),
    );
  }
}

/// Grille 3 colonnes de vignettes (Explorer et onglet Posts). Hero
/// `post-media-<id>` : la vignette s'agrandit jusqu'au détail du post.
class SearchPostGrid extends ConsumerWidget {
  const SearchPostGrid({super.key, required this.posts});

  final List<Post> posts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        onTap: () {
          rememberCurrentQuery(ref);
          context.openPost(posts[i].id);
        },
      ),
    );
  }
}

/// Ajoute la requête affichée aux recherches récentes (quand on ouvre un résultat).
void rememberCurrentQuery(WidgetRef ref) {
  final query = ref.read(searchQueryProvider);
  if (query.trim().isNotEmpty) ref.read(recentSearchesProvider.notifier).add(query);
}

/// Liste des recherches récentes : toucher relance la recherche, × la retire.
class RecentSearchList extends ConsumerWidget {
  const RecentSearchList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentSearchesProvider);
    if (recent.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final colors = context.colors;
    final notifier = ref.read(recentSearchesProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(l10n.searchRecent, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
              TextButton(onPressed: notifier.clear, child: Text(l10n.searchClearAll)),
            ],
          ),
        ),
        for (final query in recent)
          ListTile(
            dense: true,
            leading: CircleAvatar(
              radius: 16,
              backgroundColor: colors.surface2,
              child: Icon(Icons.history, size: 18, color: colors.muted),
            ),
            title: Text(query, style: const TextStyle(fontSize: 14.5)),
            onTap: () => ref.read(searchQueryProvider.notifier).set(query),
            trailing: IconButton(
              tooltip: l10n.searchRemoveRecent(query),
              icon: Icon(Icons.close, color: colors.muted, size: 20),
              onPressed: () => notifier.remove(query),
            ),
          ),
      ],
    );
  }
}
