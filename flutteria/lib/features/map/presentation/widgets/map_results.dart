import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../domain/usecases/usecases.dart';
import '../providers/map_providers.dart';
import 'map_controls.dart';

/// Titre de la liste : « Autour de moi » ou « Autour du signet », et le
/// nombre de spots et de posts dans le rayon.
class MapResultsHeader extends ConsumerWidget {
  const MapResultsHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final hasPin = ref.watch(mapStateProvider.select((s) => s.pin != null));
    final spots = ref.watch(mapNearbySpotsProvider).length;
    final posts = ref.watch(mapNearbyPostsProvider).length;
    return Row(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Icon(
            hasPin ? Icons.bookmark : Icons.near_me,
            key: ValueKey(hasPin),
            size: 18,
            color: hasPin ? colors.like : colors.primary,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            hasPin ? l10n.mapAroundPin : l10n.mapNearMe,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        Text(l10n.mapCount(spots, posts), style: TextStyle(color: colors.muted, fontSize: 12.5)),
      ],
    );
  }
}

/// Onglets « Spots (n) » / « Posts (n) » : soulignés sur mobile ([underline]),
/// boutons segmentés dans le panneau desktop.
class MapListTabs extends ConsumerWidget {
  const MapListTabs({super.key, this.underline = false});

  final bool underline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tab = ref.watch(mapStateProvider.select((s) => s.tab));
    final spots = ref.watch(mapNearbySpotsProvider).length;
    final posts = ref.watch(mapNearbyPostsProvider).length;
    void select(MapListTab t) => ref.read(mapStateProvider.notifier).setTab(t);
    if (underline) {
      return Row(children: [
        _UnderlineTab(label: l10n.mapTabSpots(spots), selected: tab == MapListTab.spots,
            onTap: () => select(MapListTab.spots)),
        _UnderlineTab(label: l10n.mapTabPosts(posts), selected: tab == MapListTab.posts,
            onTap: () => select(MapListTab.posts)),
      ]);
    }
    return SegmentedButton<MapListTab>(
      showSelectedIcon: false,
      expandedInsets: EdgeInsets.zero,
      segments: [
        ButtonSegment(value: MapListTab.spots, label: Text(l10n.mapTabSpots(spots))),
        ButtonSegment(value: MapListTab.posts, label: Text(l10n.mapTabPosts(posts))),
      ],
      selected: {tab},
      onSelectionChanged: (s) => select(s.first),
    );
  }
}

class _UnderlineTab extends StatelessWidget {
  const _UnderlineTab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: selected ? colors.fg : colors.line, width: selected ? 2 : 1)),
          ),
          child: Text(label, style: TextStyle(
            fontWeight: FontWeight.w600, fontSize: 13.5, color: selected ? colors.fg : colors.muted)),
        ),
      ),
    );
  }
}

/// Liste des résultats en sliver (dans la feuille mobile ou le panneau desktop).
class MapResultsSliver extends ConsumerWidget {
  const MapResultsSliver({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(mapStateProvider.select((s) => s.tab));
    return tab == MapListTab.spots ? const _SpotResults() : const _PostResults();
  }
}

class _SpotResults extends ConsumerWidget {
  const _SpotResults();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spots = ref.watch(mapNearbySpotsProvider);
    if (spots.isEmpty) return const _EmptyResults();
    return SliverList.builder(
      itemCount: spots.length,
      itemBuilder: (_, i) => MapSpotRow(item: spots[i]),
    );
  }
}

class _PostResults extends ConsumerWidget {
  const _PostResults();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(mapNearbyPostsProvider);
    if (posts.isEmpty) return const _EmptyResults();
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
      ),
      itemCount: posts.length,
      itemBuilder: (context, i) => _PostCell(item: posts[i]),
    );
  }
}

class _PostCell extends StatelessWidget {
  const _PostCell({required this.item});

  final PostDistance item;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        PostGridTile(
          post: item.post,
          heroTag: 'post-media-${item.post.id}',
          onTap: () => context.openPost(item.post.id),
        ),
        Positioned(
          left: 4,
          bottom: 4,
          child: IgnorePointer(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(10)),
              child: Text(
                shortDistance(item.distanceKm, context.languageCode),
                style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: EmptyState(icon: Icons.explore_outlined, message: context.l10n.mapNone),
    );
  }
}

/// Ligne d'un spot : couverture, nom, catégorie · note · posts, distance.
/// Toucher la ligne centre la carte dessus ; le chevron ouvre la page Spot.
class MapSpotRow extends ConsumerWidget {
  const MapSpotRow({super.key, required this.item});

  final SpotDistance item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spot = item.spot;
    final l10n = context.l10n;
    final colors = context.colors;
    final selected = ref.watch(mapStateProvider.select((s) => s.selectedSpotId == spot.id));
    final meta = [
      categoryLabel(l10n, spot.category),
      if (spot.ratingCount > 0) '★ ${formatRating(spot.ratingAverage, context.languageCode)}',
      l10n.spotPostsCount(spot.postCount),
    ].join(' · ');
    Widget cover = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: NetworkMedia(url: spot.coverUrl, width: 56, height: 56, fallbackIcon: categoryIcon(spot.category)),
    );
    // Hero vers la page Spot, sauf si l'aperçu (même tag) est déjà affiché.
    if (!selected) cover = Hero(tag: 'spot-cover-${spot.id}', child: cover);
    return Material(
      color: selected ? colors.surface2 : Colors.transparent,
      child: InkWell(
        onTap: () => ref.read(mapStateProvider.notifier).focusSpot(spot),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
          child: Row(
            children: [
              cover,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(spot.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
                    const SizedBox(height: 4),
                    Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colors.muted, fontSize: 12.5)),
                  ],
                ),
              ),
              Text(
                shortDistance(item.distanceKm, context.languageCode),
                style: TextStyle(color: colors.primary, fontWeight: FontWeight.w600, fontSize: 12.5),
              ),
              IconButton(
                tooltip: l10n.mapSeeSpot,
                icon: Icon(Icons.chevron_right, color: colors.muted),
                onPressed: () => context.openSpot(spot.id),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
