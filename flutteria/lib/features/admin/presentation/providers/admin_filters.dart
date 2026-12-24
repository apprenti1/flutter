// État d'interface du back-office : filtres, tris et pages de chaque écran.
// Gardé dans des Notifiers (pas de setState) pour survivre aux changements de
// page et pour qu'un raccourci (ex. KPI « Posts vidéo ») prérègle un filtre.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/entities/entities.dart';
import '../../domain/admin_rules.dart';

/// Recherche, filtres, tri et page d'une table (Spots, Posts, Utilisateurs,
/// Journal). Les filtres sont des chaînes : `{'media': 'video'}`, `{'role': 'admin'}`…
@immutable
class TableQuery {
  const TableQuery({
    this.q = '',
    required this.sortKey,
    this.ascending = false,
    this.page = 1,
    this.filters = const {},
  });

  final String q;
  final String sortKey;
  final bool ascending;
  final int page;
  final Map<String, String> filters;

  /// Valeur d'un filtre, `'all'` par défaut.
  String filter(String name) => filters[name] ?? 'all';

  TableQuery copyWith({String? q, String? sortKey, bool? ascending, int? page, Map<String, String>? filters}) =>
      TableQuery(
        q: q ?? this.q,
        sortKey: sortKey ?? this.sortKey,
        ascending: ascending ?? this.ascending,
        page: page ?? this.page,
        filters: filters ?? this.filters,
      );
}

/// Nom de table → tri par défaut (colonne, croissant ?).
const _defaultSorts = {
  'spots': ('created', false),
  'posts': ('date', false),
  'users': ('joined', false),
  'audit': ('date', false),
};

class TableQueryNotifier extends Notifier<TableQuery> {
  TableQueryNotifier(this.table);

  /// `spots`, `posts`, `users` ou `audit`.
  final String table;

  @override
  TableQuery build() {
    final (key, asc) = _defaultSorts[table] ?? ('date', false);
    return TableQuery(sortKey: key, ascending: asc);
  }

  /// Une nouvelle recherche revient à la page 1.
  void setQuery(String q) => state = state.copyWith(q: q, page: 1);

  void setFilter(String name, String value) =>
      state = state.copyWith(filters: {...state.filters, name: value}, page: 1);

  /// Même colonne → on inverse ; nouvelle colonne → décroissant pour un
  /// nombre ou une date, croissant pour un texte (comme la maquette).
  void sortBy(String key, {required bool numeric}) {
    final ascending = key == state.sortKey ? !state.ascending : !numeric;
    state = state.copyWith(sortKey: key, ascending: ascending, page: 1);
  }

  void setPage(int page) => state = state.copyWith(page: page);

  /// « Réinitialiser les filtres » ; [filters] pour prérégler (raccourcis).
  void reset({Map<String, String> filters = const {}}) =>
      state = build().copyWith(filters: filters, sortKey: state.sortKey, ascending: state.ascending);
}

final tableQueryProvider = NotifierProvider.family<TableQueryNotifier, TableQuery, String>(
  TableQueryNotifier.new,
);

// ---------- Propositions ----------

@immutable
class SuggestionsFilter {
  const SuggestionsFilter({this.status = SuggestionStatus.pending, this.q = ''});
  final SuggestionStatus status;
  final String q;
}

class SuggestionsFilterNotifier extends Notifier<SuggestionsFilter> {
  @override
  SuggestionsFilter build() => const SuggestionsFilter();

  void setStatus(SuggestionStatus status) => state = SuggestionsFilter(status: status, q: state.q);
  void setQuery(String q) => state = SuggestionsFilter(status: state.status, q: q);
}

final suggestionsFilterProvider = NotifierProvider<SuggestionsFilterNotifier, SuggestionsFilter>(
  SuggestionsFilterNotifier.new,
);

// ---------- Signalements ----------

@immutable
class ReportsFilter {
  const ReportsFilter({this.tab = ReportTab.open, this.type, this.selectedKey});
  final ReportTab tab;

  /// `null` = tous les types de cible.
  final ReportTargetType? type;

  /// Groupe affiché à droite (`post:p17`) ; `null` = le premier de la liste.
  final String? selectedKey;
}

class ReportsFilterNotifier extends Notifier<ReportsFilter> {
  @override
  ReportsFilter build() => const ReportsFilter();

  void setTab(ReportTab tab) => state = ReportsFilter(tab: tab, type: state.type);
  void setType(ReportTargetType? type) => state = ReportsFilter(tab: state.tab, type: type);
  void select(String key) => state = ReportsFilter(tab: state.tab, type: state.type, selectedKey: key);

  /// Depuis la fiche d'un utilisateur : ouvre un groupe précis, tous onglets.
  void focus(String key) => state = ReportsFilter(tab: ReportTab.all, selectedKey: key);
}

final reportsFilterProvider = NotifierProvider<ReportsFilterNotifier, ReportsFilter>(
  ReportsFilterNotifier.new,
);

// ---------- Tableau de bord ----------

/// Séries masquées du graphique (`posts`, `users`) ; on en garde au moins une.
class ChartSeriesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String series) {
    if (state.contains(series)) {
      state = {...state}..remove(series);
    } else if (state.isEmpty) {
      state = {series};
    }
  }
}

final chartHiddenSeriesProvider = NotifierProvider<ChartSeriesNotifier, Set<String>>(
  ChartSeriesNotifier.new,
);

/// Tri du top 5 : `true` = par note, `false` = par nombre de posts.
class TopByRatingNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool byRating) => state = byRating;
}

final topByRatingProvider = NotifierProvider<TopByRatingNotifier, bool>(TopByRatingNotifier.new);

// ---------- Réglages : brouillon du seuil (texte saisi, validé à part) ----------

class ThresholdDraftNotifier extends Notifier<String?> {
  /// `null` = pas de modification en cours (on affiche la valeur enregistrée).
  @override
  String? build() => null;
  void set(String? value) => state = value;
}

final thresholdDraftProvider = NotifierProvider<ThresholdDraftNotifier, String?>(ThresholdDraftNotifier.new);
