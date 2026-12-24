import '../entities/entities.dart';

/// Actions du back-office, réservées aux modérateurs et admins (zone G).
abstract interface class AdminRepository {
  /// `GET /admin/stats`.
  Future<AdminStats> fetchStats();

  Future<void> approveSuggestion(String suggestionId);
  Future<void> rejectSuggestion(String suggestionId, String reason);

  Future<void> hidePost(String postId);
  Future<void> unhidePost(String postId);

  /// `POST /admin/reports/dismiss` → nombre de signalements classés.
  Future<int> dismissReports(ReportTargetType targetType, String targetId);

  Future<void> suspendUser(String uid, String reason);
  Future<void> reactivateUser(String uid);

  /// Admin seulement (ROLE-04).
  Future<void> setRole(String uid, UserRole role);

  Future<MergeResult> mergeSpots(String sourceId, String targetId);

  Stream<ModerationSettings> watchModerationSettings();

  /// Admin seulement (MOD-18).
  Future<void> updateModerationSettings(ModerationSettings settings);

  /// Journal d'audit, `createdAt` décroissant, depuis [since] si donné.
  Stream<List<AuditEntry>> watchAuditLog({DateTime? since});
}
