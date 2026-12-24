import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/layout/breakpoints.dart';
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
