import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/admin_repository.dart';
import '../datasources/collections.dart';

/// TODO(zone G · Back-office) : implémenter (routes `/admin/**` du contrat v2,
/// lectures `auditLog` et `settings/moderation` avec `ModerationDto`).
class AdminRepositoryImpl implements AdminRepository {
  AdminRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  Never _todo(String method) => throw UnimplementedError('Zone G : AdminRepository.$method');

  @override
  Future<AdminStats> fetchStats() => _todo('fetchStats');
  @override
  Future<void> approveSuggestion(String suggestionId) => _todo('approveSuggestion');
  @override
  Future<void> rejectSuggestion(String suggestionId, String reason) => _todo('rejectSuggestion');
  @override
  Future<void> hidePost(String postId) => _todo('hidePost');
  @override
  Future<void> unhidePost(String postId) => _todo('unhidePost');
  @override
  Future<int> dismissReports(ReportTargetType targetType, String targetId) => _todo('dismissReports');
  @override
  Future<void> suspendUser(String uid, String reason) => _todo('suspendUser');
  @override
  Future<void> reactivateUser(String uid) => _todo('reactivateUser');
  @override
  Future<void> setRole(String uid, UserRole role) => _todo('setRole');
  @override
  Future<MergeResult> mergeSpots(String sourceId, String targetId) => _todo('mergeSpots');
  @override
  Stream<ModerationSettings> watchModerationSettings() => _todo('watchModerationSettings');
  @override
  Future<void> updateModerationSettings(ModerationSettings settings) => _todo('updateModerationSettings');
  @override
  Stream<List<AuditEntry>> watchAuditLog({DateTime? since}) => _todo('watchAuditLog');
}
