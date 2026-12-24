import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/utils/debounce.dart';
import '../providers/search_providers.dart';

/// Champ de recherche arrondi (`#search-input` de la maquette).
///
/// La saisie est appliquée 300 ms après la dernière frappe (SEARCH-02) ;
/// « Entrée » l'applique tout de suite et l'ajoute aux recherches récentes.
class SearchField extends ConsumerStatefulWidget {
  const SearchField({super.key});

  @override
  ConsumerState<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<SearchField> {
  late final _controller = TextEditingController(text: ref.read(searchQueryProvider));
  final _debouncer = Debouncer();

  @override
  void dispose() {
    _debouncer.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _apply(String text) => ref.read(searchQueryProvider.notifier).set(text);

  void _submit(String text) {
    _debouncer.dispose();
    _apply(text);
    ref.read(recentSearchesProvider.notifier).add(text);
  }

  void _clear() {
    _controller.clear();
    _debouncer.dispose();
    _apply('');
  }

  @override
  Widget build(BuildContext context) {
    // Requête changée ailleurs (récent, tag touché) : on recopie dans le champ.
    ref.listen(searchQueryProvider, (_, query) {
      if (query != _controller.text) _controller.text = query;
    });
    final l10n = context.l10n;
    final colors = context.colors;
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      autocorrect: false,
      onChanged: (text) => _debouncer.run(() => _apply(text)),
      onSubmitted: _submit,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        hintText: l10n.searchPlaceholder,
        hintStyle: TextStyle(color: colors.muted),
        prefixIcon: Icon(Icons.search, color: colors.muted, size: 20),
        // La croix n'apparaît que s'il y a du texte.
        suffixIcon: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => _controller.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: l10n.searchClear,
                  icon: Icon(Icons.cancel, color: colors.muted, size: 20),
                  onPressed: _clear,
                ),
        ),
        filled: true,
        fillColor: colors.surface2,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}
