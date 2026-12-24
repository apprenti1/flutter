// Règles du back-office, en fonctions pures (sans Flutter ni Firebase) pour
// être testées facilement : regroupement des signalements, tris, filtres,
// tendances du tableau de bord, diff de texte, distances.
import '../../../domain/entities/entities.dart';
import '../../../domain/usecases/usecases.dart';

/// Délai de modération : au-delà, une proposition est mise en avant (décision 13).
const moderationDelay = Duration(hours: 48);

/// Distance au-delà de laquelle une fusion affiche un avertissement (décision 28).
const farMergeMeters = 200;

/// Rayon anti-doublon (SPOT-24), utilisé pour les spots proches.
const duplicateRadiusMeters = 50;

/// Taille d'une page des tables (maquette : 8 lignes).
const adminPageSize = 8;

/// Distance arrondie au mètre entre deux positions (Haversine).
int metersBetween(GeoPosition a, GeoPosition b) => (haversineKm(a, b) * 1000).round();

// ---------------------------------------------------------------------------
// Signalements regroupés par cible (MOD-11, BO-06)
// ---------------------------------------------------------------------------

/// Tous les signalements d'une même cible (`post:p17`, `spot:s10`…).
class ReportGroup {
  ReportGroup({required this.targetType, required this.targetId, required this.reports});

  final ReportTargetType targetType;
  final String targetId;

  /// Du plus récent au plus ancien.
  final List<Report> reports;

  String get key => groupKey(targetType, targetId);
  int get openCount => reports.where((r) => r.status == ReportStatus.open).length;
  bool get isOpen => openCount > 0;
  DateTime? get lastAt => reports.first.createdAt;

  /// Post parent (pour un commentaire signalé).
  String? get postId => reports.map((r) => r.postId).whereType<String>().firstOrNull;

  /// Motifs distincts, dans l'ordre d'apparition.
  List<ReportReason> get reasons => reports.map((r) => r.reason).toSet().toList();

  /// Signaleurs distincts avec un signalement ouvert (seuil MOD-10).
  int get openReporters =>
      reports.where((r) => r.status == ReportStatus.open).map((r) => r.reporterId).toSet().length;
}

String groupKey(ReportTargetType type, String id) => '${type.name}:$id';

int _byDateDesc(DateTime? a, DateTime? b) => (b ?? DateTime(0)).compareTo(a ?? DateTime(0));

/// Regroupe par cible ; les groupes ouverts d'abord, puis le plus récent.
List<ReportGroup> groupReports(Iterable<Report> reports) {
  final byKey = <String, List<Report>>{};
  for (final r in reports) {
    byKey.putIfAbsent(groupKey(r.targetType, r.targetId), () => []).add(r);
  }
  final groups = [
    for (final list in byKey.values)
      ReportGroup(
        targetType: list.first.targetType,
        targetId: list.first.targetId,
        reports: list..sort((a, b) => _byDateDesc(a.createdAt, b.createdAt)),
      ),
  ];
  groups.sort((a, b) {
    if (a.isOpen != b.isOpen) return a.isOpen ? -1 : 1;
    return _byDateDesc(a.lastAt, b.lastAt);
  });
  return groups;
}

enum ReportTab { open, closed, all }

bool groupInTab(ReportGroup g, ReportTab tab) => switch (tab) {
  ReportTab.open => g.isOpen,
  ReportTab.closed => !g.isOpen,
  ReportTab.all => true,
};

/// Groupes d'un onglet et d'un type de cible (`null` = tous les types).
List<ReportGroup> filterGroups(List<ReportGroup> groups, ReportTab tab, ReportTargetType? type) => [
  for (final g in groups)
    if (groupInTab(g, tab) && (type == null || g.targetType == type)) g,
];

/// Signalements qui visent un utilisateur ou ses posts (fiche utilisateur).
List<Report> reportsAgainstUser(String uid, Iterable<Report> reports, Map<String, Post> postsById) => [
  for (final r in reports)
    if ((r.targetType == ReportTargetType.user && r.targetId == uid) ||
        (r.targetType == ReportTargetType.post && postsById[r.targetId]?.authorId == uid))
      r,
];

/// Posts visibles dont le nombre de signaleurs ouverts atteint [threshold]
/// (impact du réglage MOD-18 ; 0 = masquage automatique désactivé).
int postsReachingThreshold(List<ReportGroup> groups, Map<String, Post> postsById, int threshold) {
  if (threshold <= 0) return 0;
  return groups
      .where((g) => g.targetType == ReportTargetType.post)
      .where((g) => postsById[g.targetId]?.hidden == false && g.openReporters >= threshold)
      .length;
}

// ---------------------------------------------------------------------------
// Propositions (BO-05)
// ---------------------------------------------------------------------------

/// Proposition en attente depuis plus de 48 h (décision 13).
bool isOverdue(EditSuggestion s, DateTime now) =>
    s.status == SuggestionStatus.pending &&
    s.createdAt != null &&
    now.difference(s.createdAt!) > moderationDelay;

/// Les 3 parties d'un diff de texte : le début et la fin communs sont gardés,
/// seule la partie du milieu change (`removed` → `inserted`).
class TextDiff {
  const TextDiff(this.prefix, this.removed, this.inserted, this.suffix);
  final String prefix;
  final String removed;
  final String inserted;
  final String suffix;
}

TextDiff textDiff(String before, String after) {
  var start = 0;
  while (start < before.length && start < after.length && before[start] == after[start]) {
    start++;
  }
  var end = 0;
  while (end < before.length - start &&
      end < after.length - start &&
      before[before.length - 1 - end] == after[after.length - 1 - end]) {
    end++;
  }
  return TextDiff(
    before.substring(0, start),
    before.substring(start, before.length - end),
    after.substring(start, after.length - end),
    before.substring(before.length - end),
  );
}

/// Position d'un changement `location` (`{lat, lng}` dans Firestore).
GeoPosition? positionOf(Object? value) {
  if (value is! Map) return null;
  final lat = value['lat'], lng = value['lng'];
  return (lat is num && lng is num) ? GeoPosition(lat.toDouble(), lng.toDouble()) : null;
}

/// Valeur actuelle d'un champ du spot, au format de la proposition.
Object? currentSpotValue(Spot spot, String field) => switch (field) {
  'title' => spot.title,
  'description' => spot.description,
  'category' => spot.category.wire,
  'address' => spot.address,
  'tags' => spot.tags,
  'location' => spot.location.toJson(),
  _ => null,
};

/// La fiche a-t-elle changé depuis la proposition (MOD-04 → 409 à l'approbation) ?
bool isStale(Spot spot, String field, Object? from) {
  final current = currentSpotValue(spot, field);
  if (field == 'location') {
    final a = positionOf(current), b = positionOf(from);
    return a == null || b == null || metersBetween(a, b) > 0;
  }
  if (current is List && from is List) return current.join('\u0000') != from.join('\u0000');
  return current != from;
}

// ---------------------------------------------------------------------------
// Tableau de bord (BO-02, BO-03)
// ---------------------------------------------------------------------------

/// Évolution en % : éléments créés pendant les [windowDays] derniers jours
/// comparés à la fenêtre précédente de même durée.
int trendPercent(Iterable<DateTime?> dates, int windowDays, DateTime now) {
  final window = Duration(days: windowDays);
  var current = 0, previous = 0;
  for (final d in dates.whereType<DateTime>()) {
    final age = now.difference(d);
    if (age < Duration.zero) continue;
    if (age <= window) {
      current++;
    } else if (age <= window * 2) {
      previous++;
    }
  }
  if (previous == 0) return current == 0 ? 0 : 100;
  return ((current - previous) * 100 / previous).round();
}

/// Nombre d'éléments créés chaque jour de [days] (jours locaux).
List<int> countPerDay(Iterable<DateTime?> dates, List<DateTime> days) {
  String key(DateTime d) => '${d.year}-${d.month}-${d.day}';
  final counts = <String, int>{};
  for (final d in dates.whereType<DateTime>()) {
    final local = d.toLocal();
    counts.update(key(local), (n) => n + 1, ifAbsent: () => 1);
  }
  return [for (final day in days) counts[key(day)] ?? 0];
}

/// Maximum « rond » de l'axe vertical du graphique (maquette `niceMax`).
int niceMax(int value) {
  const steps = [4, 8, 12, 16, 20, 24, 32, 40, 60, 80, 100];
  for (final s in steps) {
    if (s >= value) return s;
  }
  return (value / 20).ceil() * 20;
}

/// Nombre de spots par catégorie, du plus grand au plus petit (donut).
List<(Category, int)> spotsPerCategory(Iterable<Spot> spots) {
  final counts = <Category, int>{};
  for (final s in spots) {
    counts.update(s.category, (n) => n + 1, ifAbsent: () => 1);
  }
  return counts.entries.map((e) => (e.key, e.value)).toList()..sort((a, b) => b.$2.compareTo(a.$2));
}

/// Top 5 par note moyenne, puis nombre d'avis (onglet « Note » du top).
List<Spot> topSpotsByRating(Iterable<Spot> spots) {
  final list = spots.where((s) => s.ratingCount > 0).toList()
    ..sort((a, b) {
      final byAvg = b.ratingAverage.compareTo(a.ratingAverage);
      return byAvg != 0 ? byAvg : b.ratingCount.compareTo(a.ratingCount);
    });
  return list.take(5).toList();
}

// ---------------------------------------------------------------------------
// Tables : recherche, tri, pagination (BO-07 à BO-09)
// ---------------------------------------------------------------------------

/// Vrai si tous les mots de [query] apparaissent dans un des [fields]
/// (sans accents ni majuscules, décision 21).
bool matchesQuery(String query, Iterable<String> fields) {
  final q = normalizeForSearch(query.replaceFirst(RegExp(r'^[@#]'), ''));
  if (q.isEmpty) return true;
  final haystack = normalizeForSearch(fields.join(' '));
  return q.split(' ').where((w) => w.isNotEmpty).every(haystack.contains);
}

/// Trie [items] selon la valeur renvoyée par [key] (texte ou nombre).
List<T> sortedBy<T>(Iterable<T> items, Comparable<Object?> Function(T) key, {required bool ascending}) {
  final list = items.toList();
  list.sort((a, b) {
    final x = key(a), y = key(b);
    final cmp = (x is String && y is String)
        ? normalizeForSearch(x).compareTo(normalizeForSearch(y))
        : x.compareTo(y);
    return ascending ? cmp : -cmp;
  });
  return list;
}

/// Une page d'une liste : lignes affichées et nombre de pages.
class PageSlice<T> {
  const PageSlice(this.rows, this.page, this.pageCount, this.start, this.total);
  final List<T> rows;
  final int page;
  final int pageCount;
  final int start;
  final int total;
}

PageSlice<T> paginate<T>(List<T> items, int page, {int pageSize = adminPageSize}) {
  final pageCount = items.isEmpty ? 1 : (items.length / pageSize).ceil();
  final current = page.clamp(1, pageCount);
  final start = (current - 1) * pageSize;
  final end = (start + pageSize).clamp(0, items.length);
  return PageSlice(items.sublist(start, end), current, pageCount, start, items.length);
}

// ---------------------------------------------------------------------------
// Journal d'audit (BO-10)
// ---------------------------------------------------------------------------

enum AuditKind { suggestions, reports, content, spots, users, settings }

AuditKind? auditKindOf(String action) => switch (action) {
  'approve_edit' || 'reject_edit' => AuditKind.suggestions,
  'dismiss_report' || 'resolve_report' => AuditKind.reports,
  'hide_post' || 'unhide_post' || 'auto_hide_post' || 'delete_post' || 'delete_comment' => AuditKind.content,
  'merge_spots' || 'edit_spot' || 'delete_spot' => AuditKind.spots,
  'suspend_user' || 'reactivate_user' || 'change_role' => AuditKind.users,
  'update_settings' => AuditKind.settings,
  _ => null,
};

enum AuditPeriod { all, today, week }

bool inPeriod(DateTime? date, AuditPeriod period, DateTime now) {
  if (period == AuditPeriod.all) return true;
  if (date == null) return false;
  final local = date.toLocal();
  if (period == AuditPeriod.today) {
    return local.year == now.year && local.month == now.month && local.day == now.day;
  }
  return now.difference(local) <= const Duration(days: 7);
}

/// Ligne CSV (séparateur `;`, guillemets doublés) pour l'export du journal.
String csvLine(Iterable<Object?> cells) =>
    cells.map((c) => '"${(c ?? '').toString().replaceAll('"', '""')}"').join(';');

// ---------------------------------------------------------------------------
// Édition et fusion de spots (SPOT-21, SPOT-22, SPOT-24)
// ---------------------------------------------------------------------------

/// Brouillon éditable à partir d'un spot.
SpotDraft draftOf(Spot s) => SpotDraft(
  id: s.id,
  title: s.title,
  description: s.description,
  category: s.category,
  address: s.address,
  location: s.location,
  tags: s.tags,
);

/// Champs modifiés entre [orig] et [draft], au format de `PATCH /spots/{id}`
/// (seuls les champs changés sont envoyés).
Map<String, dynamic> spotChanges(SpotDraft orig, SpotDraft draft) => {
  if (draft.title.trim() != orig.title) 'title': draft.title.trim(),
  if (draft.description != orig.description) 'description': draft.description,
  if (draft.category != orig.category) 'category': draft.category.wire,
  if (draft.address.trim() != orig.address) 'address': draft.address.trim(),
  if (draft.location != orig.location) 'location': draft.location.toJson(),
  if (draft.tags.join(',') != orig.tags.join(',')) 'tags': draft.tags,
};

/// Spots actifs à moins de [radius] mètres de [at] (hors [excludeId]),
/// du plus proche au plus loin.
List<(Spot, int)> spotsNear(GeoPosition at, Iterable<Spot> spots, {String? excludeId, int radius = duplicateRadiusMeters}) {
  final list = [
    for (final s in spots)
      if (s.id != excludeId && !s.isMerged) (s, metersBetween(at, s.location)),
  ].where((o) => o.$2 <= radius).toList();
  list.sort((a, b) => a.$2.compareTo(b.$2));
  return list;
}

/// Note moyenne après fusion de deux spots (somme des notes / nombre d'avis).
double mergedRating(Spot a, Spot b) {
  final count = a.ratingCount + b.ratingCount;
  return count == 0 ? 0 : ((a.ratingSum + b.ratingSum) / count * 10).round() / 10;
}

// ---------------------------------------------------------------------------
// Réglages (MOD-18)
// ---------------------------------------------------------------------------

/// Bornes du seuil de masquage automatique (API : 0 à 20, 0 = désactivé).
const thresholdMin = 0, thresholdMax = 20, thresholdDefault = 3;

/// Seuil saisi : entier dans les bornes, sinon `null` (erreur affichée).
int? parseThreshold(String raw) {
  final v = int.tryParse(raw.trim());
  return v != null && v >= thresholdMin && v <= thresholdMax ? v : null;
}
