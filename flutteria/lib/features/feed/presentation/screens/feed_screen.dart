import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/router/tab_events.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../data/providers.dart';
import '../../../post/presentation/widgets/post_card.dart';
import '../providers/feed_providers.dart';
import '../widgets/category_stories_row.dart';
import '../widgets/feed_end.dart';
import '../widgets/right_column.dart';

/// Onglet Accueil (`/`) : filtres de catégorie puis le fil de posts
/// (FEED-08, FEED-10). Desktop : colonne centrale + colonne de droite.
class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Toucher l'onglet Accueil déjà actif remonte en haut (NAV).
    ref.listen(tabEventProvider, (_, event) {
      if (event?.tab == AppTab.home && event?.kind == TabEventKind.reselected && _scroll.hasClients) {
        _scroll.animateTo(0, duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
      }
    });
    final desktop = context.isDesktop;
    final feed = _FeedScroll(controller: _scroll, desktop: desktop);
    if (!desktop) {
      return RefreshIndicator(onRefresh: () async => ref.invalidate(postsFeedProvider), child: feed);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 470), child: feed),
          ),
        ),
        if (context.isWide) const SizedBox(width: 320, child: FeedRightColumn()),
      ],
    );
  }
}

/// Filtres + liste ; la liste ne dépend que des ids (pas des compteurs).
class _FeedScroll extends ConsumerWidget {
  const _FeedScroll({required this.controller, required this.desktop});

  final ScrollController controller;
  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(feedPostIdsProvider);
    return CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(top: desktop ? 24 : 0),
          sliver: SliverToBoxAdapter(child: CategoryStoriesRow(desktop: desktop)),
        ),
        if (!desktop) SliverToBoxAdapter(child: Divider(height: 1, color: context.colors.line)),
        ...ids.when(
          loading: () => [const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))],
          error: (error, _) => [
            SliverFillRemaining(child: ErrorView(error: error, onRetry: () => ref.invalidate(postsFeedProvider))),
          ],
          data: (list) => list.ids.isEmpty
              ? [const SliverFillRemaining(hasScrollBody: false, child: _EmptyFeed())]
              : [
                  SliverPadding(
                    padding: EdgeInsets.only(top: desktop ? 8 : 0),
                    sliver: SliverList.builder(
                      itemCount: list.ids.length,
                      itemBuilder: (context, i) => PostCard(key: ValueKey(list.ids[i]), postId: list.ids[i]),
                    ),
                  ),
                  const SliverToBoxAdapter(child: FeedCaughtUp()),
                ],
        ),
      ],
    );
  }
}

/// Aucun post (dans cette catégorie) : bouton pour retirer le filtre.
class _EmptyFeed extends ConsumerWidget {
  const _EmptyFeed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(feedCategoryProvider) != null;
    final l10n = context.l10n;
    return EmptyState(
      icon: Icons.explore_outlined,
      message: filtered ? '${l10n.feedEmpty}. ${l10n.feedEmptyHint}' : l10n.feedEmpty,
      action: filtered
          ? TextButton(onPressed: () => ref.read(feedCategoryProvider.notifier).toggle(null), child: Text(l10n.feedClearFilter))
          : null,
    );
  }
}
