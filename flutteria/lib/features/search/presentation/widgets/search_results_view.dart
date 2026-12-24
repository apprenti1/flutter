import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/spot_list_tile.dart';
import '../../../../domain/usecases/format.dart';
import '../../../profile/presentation/providers/follow_providers.dart';
import '../../../profile/presentation/widgets/follow_list_sheet.dart';
import '../../domain/search_filter.dart';
import '../providers/search_providers.dart';
import 'explore_view.dart';

/// Barre d'onglets Spots / Posts / Utilisateurs / Tags avec le nombre de résultats.
class SearchTabBar extends ConsumerWidget {
  const SearchTabBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final results = ref.watch(searchResultsProvider).value ?? SearchResults.empty;
    final current = ref.watch(searchTabProvider);
    final tabs = [
      (SearchTab.spots, Icons.place_outlined, l10n.searchTabSpots, results.spots.length),
      (SearchTab.posts, Icons.photo_library_outlined, l10n.searchTabPosts, results.posts.length),
      (SearchTab.users, Icons.people_outline, l10n.searchTabUsers, results.users.length),
      (SearchTab.tags, Icons.sell_outlined, l10n.searchTabTags, results.tags.length),
    ];
    return Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
      child: Row(
        children: [
          for (final (tab, icon, label, count) in tabs)
            Expanded(
              child: InkWell(
                onTap: () => ref.read(searchTabProvider.notifier).select(tab),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 44,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(width: 2, color: tab == current ? colors.fg : Colors.transparent),
                    ),
                  ),
                  child: _TabLabel(icon: icon, label: label, count: count, selected: tab == current),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TabLabel extends StatelessWidget {
  const _TabLabel({required this.icon, required this.label, required this.count, required this.selected});

  final IconData icon;
  final String label;
  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.fg : colors.muted;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
          const SizedBox(width: 4),
          Text('$count', style: TextStyle(fontSize: 11, color: colors.muted)),
        ],
      ),
    );
  }
}

/// Résultats de l'onglet choisi ; fondu quand on change d'onglet.
class SearchResultsView extends ConsumerWidget {
  const SearchResultsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(searchQueryProvider);
    final tab = ref.watch(searchTabProvider);
    return AsyncValueView<SearchResults>(
      value: ref.watch(searchResultsProvider),
      data: (results) {
        final normalized = query.trim().replaceFirst('#', '');
        final Widget child;
        if (normalized.length < searchMinChars) {
          child = EmptyState(icon: Icons.search, message: l10n.searchMinChars);
        } else {
          final empty = switch (tab) {
            SearchTab.spots => results.spots.isEmpty,
            SearchTab.posts => results.posts.isEmpty,
            SearchTab.users => results.users.isEmpty,
            SearchTab.tags => results.tags.isEmpty,
          };
          child = empty
              ? EmptyState(icon: Icons.search_off, message: '${l10n.searchNone(query.trim())}\n${l10n.searchNoneHint}')
              : _ResultList(tab: tab, results: results);
        }
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: KeyedSubtree(key: ValueKey('$tab-${child.runtimeType}'), child: child),
        );
      },
    );
  }
}

class _ResultList extends ConsumerWidget {
  const _ResultList({required this.tab, required this.results});

  final SearchTab tab;
  final SearchResults results;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = context.languageCode;
    final l10n = context.l10n;
    final divider = Divider(height: 1, color: context.colors.line);
    return switch (tab) {
      SearchTab.posts => CustomScrollView(slivers: [SearchPostGrid(posts: results.posts)]),
      SearchTab.spots => ListView.separated(
        itemCount: results.spots.length,
        separatorBuilder: (_, _) => divider,
        itemBuilder: (context, i) {
          final hit = results.spots[i];
          return SpotListTile(
            spot: hit.spot,
            distanceKm: hit.distanceKm,
            thumbnails: hit.thumbnails,
            trailing: Icon(Icons.chevron_right, color: context.colors.muted),
            onTap: () {
              rememberCurrentQuery(ref);
              context.openSpot(hit.spot.id);
            },
          );
        },
      ),
      SearchTab.users => ListView(
        children: [
          for (final user in results.users)
            _UserResult(uid: user.uid, displayName: user.displayName, lang: lang),
        ],
      ),
      SearchTab.tags => ListView(
        children: [
          for (final hit in results.tags)
            ListTile(
              leading: Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: context.colors.line)),
                child: const Text('#', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              ),
              title: Text('#${hit.tag}', style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(l10n.searchTagCount(hit.count)),
              onTap: () => openTag(ref, hit.tag),
            ),
        ],
      ),
    };
  }
}

/// Utilisateur trouvé : « nom · 1 830 abonnés » sous le pseudo.
class _UserResult extends ConsumerWidget {
  const _UserResult({required this.uid, required this.displayName, required this.lang});

  final String uid;
  final String displayName;
  final String lang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final followers = ref.watch(followerCountProvider(uid));
    return UserRow(
      uid: uid,
      subtitle: '$displayName · ${context.l10n.profileFollowersCount(formatCount(followers, lang))}',
      onTap: () {
        rememberCurrentQuery(ref);
        context.openUser(uid);
      },
    );
  }
}

/// Toucher un tag : on cherche `#tag` et on ouvre l'onglet qui a des
/// résultats (spots, sinon posts) (SEARCH-06).
void openTag(WidgetRef ref, String tag) {
  final query = '#$tag';
  ref.read(searchQueryProvider.notifier).set(query);
  ref.read(recentSearchesProvider.notifier).add(query);
  final results = ref.read(searchResultsProvider).value;
  final hasSpots = results?.spots.isNotEmpty ?? true;
  ref.read(searchTabProvider.notifier).select(hasSpots ? SearchTab.spots : SearchTab.posts);
}
