// Actions de modération : chaque méthode appelle un repository (donc l'API,
// qui vérifie le rôle), puis rafraîchit les statistiques. Les listes se mettent
// à jour seules grâce aux flux Firestore en temps réel.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/admin_rules.dart';
import 'admin_providers.dart';

/// Notification envoyée par l'API pendant la session (popover « avion en papier »).
class SentNotification {
  const SentNotification({required this.recipientId, required this.type, this.spotId, required this.at});
  final String recipientId;

  /// `edit_approved`, `edit_rejected` ou `report_resolved` (§ Notifications).
  final String type;
  final String? spotId;
  final DateTime at;
}

class SentNotificationsNotifier extends Notifier<List<SentNotification>> {
  @override
  List<SentNotification> build() => const [];

  void addAll(Iterable<SentNotification> items) => state = [...items, ...state];
}

final sentNotificationsProvider = NotifierProvider<SentNotificationsNotifier, List<SentNotification>>(
  SentNotificationsNotifier.new,
);

class AdminActions {
  AdminActions(this._ref);

  final Ref _ref;

  DateTime get _now => _ref.read(adminClockProvider)();

  /// Après une action : statistiques à jour (les flux Firestore suivent seuls).
  void _done() => _ref.invalidate(adminStatsProvider);

  void _sent(Iterable<String> recipients, String type, {String? spotId}) => _ref
      .read(sentNotificationsProvider.notifier)
      .addAll([for (final uid in recipients) SentNotification(recipientId: uid, type: type, spotId: spotId, at: _now)]);

  /// Signaleurs avec un signalement ouvert sur la cible : l'API les notifie
  /// (`report_resolved`) quand une action ferme leurs signalements (MOD-12).
  Set<String> _openReporters(ReportTargetType type, String id) {
    final groups = _ref.read(reportGroupsProvider).value ?? const <ReportGroup>[];
    final group = groups.where((g) => g.key == groupKey(type, id)).firstOrNull;
    return {
      for (final r in group?.reports ?? const <Report>[])
        if (r.status == ReportStatus.open) r.reporterId,
    };
  }

  Future<void> _closing(ReportTargetType type, String id, Future<void> Function() action) async {
    final reporters = _openReporters(type, id);
    await action();
    _sent(reporters, 'report_resolved');
    _done();
  }

  // ---------- Propositions (MOD-04, MOD-05) ----------

  Future<void> approveSuggestion(EditSuggestion s) async {
    await _ref.read(adminRepositoryProvider).approveSuggestion(s.id);
    _sent([s.authorId], 'edit_approved', spotId: s.spotId);
    _done();
  }

  Future<void> rejectSuggestion(EditSuggestion s, String reason) async {
    await _ref.read(adminRepositoryProvider).rejectSuggestion(s.id, reason);
    _sent([s.authorId], 'edit_rejected', spotId: s.spotId);
    _done();
  }

  // ---------- Posts et commentaires (MOD-12, MOD-13) ----------

  Future<void> setPostHidden(String postId, {required bool hidden}) async {
    final repo = _ref.read(adminRepositoryProvider);
    if (!hidden) {
      // Réafficher classe les signalements ouverts (dismissed) : signaleurs notifiés.
      return _closing(ReportTargetType.post, postId, () => repo.unhidePost(postId));
    }
    return _closing(ReportTargetType.post, postId, () => repo.hidePost(postId));
  }

  Future<void> deleteComment(String postId, String commentId) => _closing(
    ReportTargetType.comment,
    commentId,
    () => _ref.read(commentRepositoryProvider).delete(postId, commentId),
  );

  /// « Classer sans suite » : renvoie le nombre de signalements classés.
  Future<int> dismissReports(ReportTargetType type, String id) async {
    final reporters = _openReporters(type, id);
    final n = await _ref.read(adminRepositoryProvider).dismissReports(type, id);
    _sent(reporters, 'report_resolved');
    _done();
    return n;
  }

  // ---------- Utilisateurs (MOD-14, ROLE-04) ----------

  Future<void> suspendUser(String uid, String reason) => _closing(
    ReportTargetType.user,
    uid,
    () => _ref.read(adminRepositoryProvider).suspendUser(uid, reason),
  );

  Future<void> reactivateUser(String uid) async {
    await _ref.read(adminRepositoryProvider).reactivateUser(uid);
    _done();
  }

  Future<void> setRole(String uid, UserRole role) async {
    await _ref.read(adminRepositoryProvider).setRole(uid, role);
    _done();
  }

  // ---------- Spots (SPOT-21, SPOT-22, MOD-15) ----------

  Future<void> updateSpot(String spotId, Map<String, dynamic> changes) async {
    await _ref.read(spotRepositoryProvider).update(spotId, changes);
    _done();
  }

  Future<void> deleteSpot(String spotId) =>
      _closing(ReportTargetType.spot, spotId, () => _ref.read(spotRepositoryProvider).delete(spotId));

  Future<MergeResult> mergeSpots(String sourceId, String targetId) async {
    final reporters = _openReporters(ReportTargetType.spot, sourceId);
    final result = await _ref.read(adminRepositoryProvider).mergeSpots(sourceId, targetId);
    _sent(reporters, 'report_resolved');
    _done();
    return result;
  }

  // ---------- Réglages (MOD-18) ----------

  Future<void> saveThreshold(int threshold) async {
    await _ref
        .read(adminRepositoryProvider)
        .updateModerationSettings(ModerationSettings(autoHideThreshold: threshold));
    _done();
  }
}

final adminActionsProvider = Provider<AdminActions>(AdminActions.new);
