import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/admin_repository.dart';
import '../datasources/collections.dart';
import '../dtos/moderation_dto.dart';
import '../dtos/read_helpers.dart';

/// Back-office (zone G) : les écritures passent par les routes `/admin/**` de
/// l'API (le rôle est vérifié côté serveur), les lectures `auditLog` et
/// `settings/moderation` se font directement dans Firestore (réservées aux
/// modérateurs par les règles).
class AdminRepositoryImpl implements AdminRepository {
  AdminRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  @override
  Future<AdminStats> fetchStats() async => ModerationDto.stats(await api.get('/admin/stats'));

  @override
  Future<void> approveSuggestion(String suggestionId) =>
      api.post('/admin/suggestions/$suggestionId/approve');

  @override
  Future<void> rejectSuggestion(String suggestionId, String reason) =>
      api.post('/admin/suggestions/$suggestionId/reject', body: {'reason': reason});

  @override
  Future<void> hidePost(String postId) => api.post('/admin/posts/$postId/hide');

  @override
  Future<void> unhidePost(String postId) => api.post('/admin/posts/$postId/unhide');

  @override
  Future<int> dismissReports(ReportTargetType targetType, String targetId) async {
    final json = await api.post(
      '/admin/reports/dismiss',
      body: {'targetType': targetType.name, 'targetId': targetId},
    );
    return readInt(readMap(json)['dismissed']);
  }

  @override
  Future<void> suspendUser(String uid, String reason) =>
      api.post('/admin/users/$uid/suspend', body: {'reason': reason});

  @override
  Future<void> reactivateUser(String uid) => api.post('/admin/users/$uid/reactivate');

  @override
  Future<void> setRole(String uid, UserRole role) =>
      api.put('/admin/users/$uid/role', body: {'role': role.name});

  @override
  Future<MergeResult> mergeSpots(String sourceId, String targetId) async {
    final json = readMap(await api.post('/admin/spots/$sourceId/merge', body: {'targetId': targetId}));
    return MergeResult(into: readString(json['into'], targetId), movedPosts: readInt(json['movedPosts']));
  }

  @override
  Stream<ModerationSettings> watchModerationSettings() =>
      col.moderationSettings.snapshots().map((doc) => ModerationDto.settings(doc.data()));

  @override
  Future<void> updateModerationSettings(ModerationSettings settings) => api.put(
    '/admin/settings/moderation',
    body: {'autoHideThreshold': settings.autoHideThreshold},
  );

  @override
  Stream<List<AuditEntry>> watchAuditLog({DateTime? since}) {
    Query<Json> query = col.auditLog.orderBy('createdAt', descending: true);
    if (since != null) {
      query = query.where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(since));
    }
    return query.snapshots().map((snap) => snap.docs.map(ModerationDto.audit).toList());
  }
}
