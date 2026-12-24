import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/category_chip.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/network_media.dart';
import '../../../../core/widgets/post_grid_tile.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/format.dart';
import '../providers/profile_providers.dart';

/// Barre d'onglets Posts / Spots créés / Signets, avec un trait qui glisse
/// sous l'onglet choisi (AnimatedAlign).
class ProfileTabBar extends ConsumerWidget {
  const ProfileTabBar({super.key, required this.uid, required this.isMe, required this.desktop});

  final String uid;
  final bool isMe;
  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = ref.watch(profileTabProvider(uid));
    final tabs = [
      (ProfileTab.posts, Icons.grid_view, l10n.profileTabPosts),
      (ProfileTab.created, Icons.place_outlined, l10n.profileTabCreated),
      if (isMe) (ProfileTab.saved, Icons.bookmark_border, l10n.profileTabSaved),
    ];
    final index = tabs.indexWhere((t) => t.$1 == current).clamp(0, tabs.length - 1);
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
      child: Stack(
        children: [
          Row(
            children: [
              for (final (tab, icon, label) in tabs)
                Expanded(
                  child: _TabButton(
                    icon: icon,
                    label: desktop ? label.toUpperCase() : label,
                    selected: tab == current,
                    onTap: () => ref.read(profileTabProvider(uid).notifier).select(tab),
                  ),
                ),
            ],
          ),
          Positioned.fill(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              // -1 = tout à gauche, 1 = tout à droite.
              alignment: Alignment(tabs.length == 1 ? 0 : -1 + 2 * index / (tabs.length - 1), 1),
              child: FractionallySizedBox(
                widthFactor: 1 / tabs.length,
                child: Container(height: 1.5, color: colors.fg),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? context.colors.fg : context.colors.muted;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Contenu de l'onglet choisi, avec un fondu au changement d'onglet.
class ProfileTabContent extends ConsumerWidget {
  const ProfileTabContent({super.key, required this.uid, required this.isMe});

  final String uid;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var tab = ref.watch(profileTabProvider(uid));
    if (!isMe && tab == ProfileTab.saved) tab = ProfileTab.posts;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: switch (tab) {
        ProfileTab.posts => _PostsTab(key: const ValueKey('posts'), uid: uid, isMe: isMe),
        ProfileTab.created => _CreatedTab(key: const ValueKey('created'), uid: uid, isMe: isMe),
        ProfileTab.saved => const _SavedTab(key: ValueKey('saved')),
      },
    );
  }
}

class _PostsTab extends ConsumerWidget {
  const _PostsTab({super.key, required this.uid, required this.isMe});

  final String uid;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AsyncValueView<List<Post>>(
      value: ref.watch(postsByAuthorProvider(uid)),
      onRetry: () => ref.invalidate(postsByAuthorProvider(uid)),
      loading: const _Loading(),
      data: (posts) => posts.isEmpty
          ? EmptyState(
              icon: Icons.photo_camera_outlined,
              message: '${l10n.profileEmptyPosts}\n${isMe ? l10n.profileEmptyPostsHint : ''}'.trim(),
              action: isMe
                  ? FilledButton(onPressed: () => context.openCreate(), child: Text(l10n.profilePublishFirst))
                  : null,
            )
          : ProfilePostGrid(posts: posts),
    );
  }
}

/// Grille 3 colonnes de vignettes ; Hero `post-media-<id>` vers le détail.
class ProfilePostGrid extends StatelessWidget {
  const ProfilePostGrid({super.key, required this.posts});

  final List<Post> posts;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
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

class _CreatedTab extends ConsumerWidget {
  const _CreatedTab({super.key, required this.uid, required this.isMe});

  final String uid;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AsyncValueView<List<Spot>>(
      value: ref.watch(spotsCreatedProvider(uid)),
      loading: const _Loading(),
      data: (spots) => spots.isEmpty
          ? EmptyState(
              icon: Icons.place_outlined,
              message: '${l10n.profileEmptyCreated}\n${isMe ? l10n.profileEmptyCreatedHint : ''}'.trim(),
            )
          : ProfileSpotList(spots: spots),
    );
  }
}

class _SavedTab extends ConsumerWidget {
  const _SavedTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AsyncValueView<List<Spot>>(
      value: ref.watch(mySavedSpotsProvider),
      loading: const _Loading(),
      data: (spots) => spots.isEmpty
          ? EmptyState(icon: Icons.bookmark_border, message: '${l10n.profileEmptyFavs}\n${l10n.profileEmptyFavsHint}')
          : ProfileSpotList(spots: spots),
    );
  }
}

/// Liste de spots (`spotRows` de la maquette) : couverture, nom, catégorie ·
/// nombre de posts · note, chevron. Hero `spot-cover-<id>` vers la page Spot.
class ProfileSpotList extends StatelessWidget {
  const ProfileSpotList({super.key, required this.spots});

  final List<Spot> spots;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < spots.length; i++) ...[
          if (i > 0) Divider(height: 1, color: context.colors.line),
          _SpotRow(spot: spots[i]),
        ],
      ],
    );
  }
}

class _SpotRow extends StatelessWidget {
  const _SpotRow({required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final subtitle = [
      categoryLabel(l10n, spot.category),
      l10n.profileSpotPosts(spot.postCount),
      if (spot.ratingCount > 0) '★ ${formatRating(spot.ratingAverage, context.languageCode)}',
    ].join(' · ');
    return InkWell(
      onTap: () => context.openSpot(spot.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Hero(
              tag: 'spot-cover-${spot.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: NetworkMedia(url: spot.coverUrl, width: 56, height: 56, fallbackIcon: categoryIcon(spot.category)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(spot.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: colors.muted)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: colors.muted),
          ],
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) =>
      const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
}
