import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/entities.dart';
import 'read_helpers.dart';

/// Propositions, signalements, journal, réglages et statistiques.
class ModerationDto {
  const ModerationDto._();

  static EditSuggestion suggestion(DocumentSnapshot<Json> doc) {
    final d = doc.data() ?? const {};
    return EditSuggestion(
      id: doc.id,
      spotId: readString(d['spotId']),
      authorId: readString(d['authorId']),
      changes: {
        for (final e in readMap(d['changes']).entries)
          e.key: FieldChange(from: readMap(e.value)['from'], to: readMap(e.value)['to']),
      },
      reason: readString(d['reason']),
      status: SuggestionStatus.fromWire(d['status'] as String?),
      reviewedBy: d['reviewedBy'] as String?,
      reviewedAt: readDate(d['reviewedAt']),
      rejectReason: d['rejectReason'] as String?,
      createdAt: readDate(d['createdAt']),
    );
  }

  static Report report(DocumentSnapshot<Json> doc) {
    final d = doc.data() ?? const {};
    return Report(
      id: doc.id,
      targetType: ReportTargetType.fromWire(d['targetType'] as String?),
      targetId: readString(d['targetId']),
      postId: d['postId'] as String?,
      reporterId: readString(d['reporterId']),
      reason: ReportReason.fromWire(d['reason'] as String?),
      details: readString(d['details']),
      status: ReportStatus.fromWire(d['status'] as String?),
      resolvedBy: d['resolvedBy'] as String?,
      resolvedAt: readDate(d['resolvedAt']),
      resolution: d['resolution'] as String?,
      createdAt: readDate(d['createdAt']),
    );
  }

  static AuditEntry audit(DocumentSnapshot<Json> doc) {
    final d = doc.data() ?? const {};
    return AuditEntry(
      id: doc.id,
      actorId: readString(d['actorId']),
      action: readString(d['action']),
      targetType: readString(d['targetType']),
      targetId: readString(d['targetId']),
      details: readMap(d['details']),
      createdAt: readDate(d['createdAt']),
    );
  }

  static ModerationSettings settings(Json? d) =>
      ModerationSettings(autoHideThreshold: readInt(d?['autoHideThreshold'], 3));

  /// `GET /admin/stats` → `{kpis: {...}, activity14d: [...], topSpots: [...]}`.
  /// Lecture tolérante : les indicateurs peuvent aussi être à la racine.
  static AdminStats stats(Object? json) {
    final root = readMap(json);
    final kpis = root['kpis'] is Map ? readMap(root['kpis']) : root;
    return AdminStats(
      users: readInt(kpis['users']),
      spots: readInt(kpis['spots']),
      posts: readInt(kpis['posts']),
      videoPosts: readInt(kpis['videoPosts']),
      openReports: readInt(kpis['openReports']),
      pendingSuggestions: readInt(kpis['pendingSuggestions']),
      activity14d: [
        for (final a in (root['activity14d'] as List? ?? const []))
          if (a is Map)
            DayActivity(
              day: readDate(a['day'] ?? a['date']) ?? DateTime(1970),
              count: readInt(a['count'] ?? a['posts']),
              users: readInt(a['users']),
            ),
      ],
      topSpots: [
        for (final s in (root['topSpots'] as List? ?? const []))
          if (s is Map)
            TopSpot(
              spotId: readString(s['spotId'] ?? s['id']),
              title: readString(s['title']),
              postCount: readInt(s['postCount']),
              ratingCount: readInt(s['ratingCount']),
              ratingAverage: readDouble(s['ratingAverage']),
            ),
      ],
    );
  }
}
