import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/layout/breakpoints.dart';
import '../../../../core/router/routes.dart';
import '../providers/search_providers.dart';
import '../widgets/explore_view.dart';
import '../widgets/search_field.dart';
import '../widgets/search_results_view.dart';

/// Onglet Rechercher (`/search`) : champ, puis soit l'Explorer (champ vide),
/// soit les onglets de résultats (SEARCH-01 à SEARCH-07).
class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    _applyQueryFromLink(context, ref);
    // Seul « la requête est-elle vide ? » reconstruit cet écran.
    final hasQuery = ref.watch(searchQueryProvider.select((q) => q.trim().isNotEmpty));
    final desktop = context.isDesktop;
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: desktop ? 930 : double.infinity),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(12, desktop ? 24 : 8, 12, 8),
                child: const SearchField(),
              ),
              if (hasQuery) const SearchTabBar(),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: hasQuery
                      ? const SearchResultsView(key: ValueKey('results'))
                      : const ExploreView(key: ValueKey('explore')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `/search?q=%23tag` (hashtag touché dans une légende, lien) : remplit la
/// recherche une fois, puis retire `q` de l'adresse. Un `#tag` passe par
/// [openTag] (onglet qui a des résultats, recherche récente).
void _applyQueryFromLink(BuildContext context, WidgetRef ref) {
  if (GoRouter.maybeOf(context) == null) return; // tests sans routeur
  final q = GoRouterState.of(context).uri.queryParameters['q'];
  if (q == null || q.trim().isEmpty) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    final query = q.trim();
    if (query.startsWith('#')) {
      openTag(ref, query.substring(1));
    } else {
      ref.read(searchQueryProvider.notifier).set(query);
    }
    context.go(Routes.search);
  });
}
