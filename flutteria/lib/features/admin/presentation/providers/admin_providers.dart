// Lectures du back-office : flux Firestore en temps réel (signalements,
// propositions, journal, réglages, posts masqués compris) et statistiques de
// l'API. Les écrans ne lisent que ces providers (et ceux de `data/providers.dart`).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/admin_rules.dart';

/// Horloge injectable (les tests figent « maintenant »).
final adminClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Début de la session back-office : les entrées du journal plus récentes
/// portent le badge « Cette session ».
final adminSessionStartProvider = Provider<DateTime>((ref) => ref.watch(adminClockProvider)());

/// Indicateurs, activité 14 jours et top des spots (`GET /admin/stats`).
final adminStatsProvider = FutureProvider.autoDispose<AdminStats>(
  (ref) => ref.watch(adminRepositoryProvider).fetchStats(),
);

final adminReportsProvider = StreamProvider<List<Report>>(
  (ref) => ref.watch(reportRepositoryProvider).watchAll(),
);

final adminSuggestionsProvider = StreamProvider<List<EditSuggestion>>(
  (ref) => ref.watch(suggestionRepositoryProvider).watchAll(),
);

final adminAuditLogProvider = StreamProvider<List<AuditEntry>>(
  (ref) => ref.watch(adminRepositoryProvider).watchAuditLog(),
);

final moderationSettingsProvider = StreamProvider<ModerationSettings>(
  (ref) => ref.watch(adminRepositoryProvider).watchModerationSettings(),
);

/// Tous les posts, masqués compris (lecture autorisée aux modérateurs).
final adminPostsProvider = StreamProvider<List<Post>>(
  (ref) => ref.watch(postRepositoryProvider).watchAllIncludingHidden(),
);

/// Commentaires d'un post (aperçu d'un post, commentaire signalé).
final adminCommentsProvider = StreamProvider.autoDispose.family<List<Comment>, String>(
  (ref, postId) => ref.watch(commentRepositoryProvider).watch(postId),
);

// ---------- Index pour retrouver vite un élément par son id ----------

final adminPostsByIdProvider = Provider<Map<String, Post>>((ref) {
  final posts = ref.watch(adminPostsProvider).value ?? const <Post>[];
  return {for (final p in posts) p.id: p};
});

final adminUsersByIdProvider = Provider<Map<String, AppUser>>((ref) {
  final users = ref.watch(allUsersProvider).value ?? const <AppUser>[];
  return {for (final u in users) u.uid: u};
});

// ---------- Rôle de la personne connectée ----------

/// Vrai pour un admin : seules actions réservées, les rôles et les réglages
/// (ROLE-04, MOD-18). Un modérateur voit ces contrôles désactivés.
final adminIsAdminProvider = Provider<bool>(
  (ref) => ref.watch(currentUserProvider.select((u) => u.value?.isAdmin ?? false)),
);

// ---------- Données dérivées ----------

/// Signalements regroupés par cible (MOD-11).
final reportGroupsProvider = Provider<AsyncValue<List<ReportGroup>>>(
  (ref) => ref.watch(adminReportsProvider).whenData(groupReports),
);

/// Pastille « Signalements » : nombre de cibles avec un signalement ouvert.
final openReportGroupsCountProvider = Provider<int>((ref) {
  final groups = ref.watch(reportGroupsProvider).value ?? const <ReportGroup>[];
  return groups.where((g) => g.isOpen).length;
});

/// Pastille « Propositions » : propositions en attente.
final pendingSuggestionsCountProvider = Provider<int>((ref) {
  final list = ref.watch(adminSuggestionsProvider).value ?? const <EditSuggestion>[];
  return list.where((s) => s.status == SuggestionStatus.pending).length;
});

/// Propositions en attente depuis plus de 48 h (décision 13).
final overdueSuggestionsCountProvider = Provider<int>((ref) {
  final list = ref.watch(adminSuggestionsProvider).value ?? const <EditSuggestion>[];
  final now = ref.watch(adminClockProvider)();
  return list.where((s) => isOverdue(s, now)).length;
});
