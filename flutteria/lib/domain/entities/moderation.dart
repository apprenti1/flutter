import 'value_equality.dart';

enum SuggestionStatus {
  pending,
  approved,
  rejected;

  static SuggestionStatus fromWire(String? v) =>
      values.firstWhere((s) => s.name == v, orElse: () => SuggestionStatus.pending);
}

/// Un champ modifié : valeur avant → après (`location` = map lat/lng, `tags` = liste).
class FieldChange with ValueEquality {
  const FieldChange({this.from, this.to});
  final Object? from;
  final Object? to;
  @override
  List<Object?> get props => [from, to];
}

/// Proposition de modification d'un spot `editSuggestions/{id}` (MOD-01).
class EditSuggestion with ValueEquality {
  const EditSuggestion({
    required this.id,
    required this.spotId,
    required this.authorId,
    required this.changes,
    this.reason = '',
    this.status = SuggestionStatus.pending,
    this.reviewedBy,
    this.reviewedAt,
    this.rejectReason,
    this.createdAt,
  });

  final String id;
  final String spotId;
  final String authorId;

  /// Nom du champ (`title`, `address`…) → changement.
  final Map<String, FieldChange> changes;
  final String reason;
  final SuggestionStatus status;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? rejectReason;
  final DateTime? createdAt;

  EditSuggestion copyWith({SuggestionStatus? status, String? rejectReason}) => EditSuggestion(
    id: id,
    spotId: spotId,
    authorId: authorId,
    changes: changes,
    reason: reason,
    status: status ?? this.status,
    reviewedBy: reviewedBy,
    reviewedAt: reviewedAt,
    rejectReason: rejectReason ?? this.rejectReason,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [
    id, spotId, authorId, changes, reason, status, reviewedBy, reviewedAt,
    rejectReason, createdAt,
  ];
}

enum ReportTargetType {
  post,
  comment,
  spot,
  user;

  static ReportTargetType fromWire(String? v) =>
      values.firstWhere((t) => t.name == v, orElse: () => ReportTargetType.post);
}

enum ReportReason {
  spam('spam'),
  inappropriate('inappropriate'),
  wrongInfo('wrong_info'),
  duplicate('duplicate'),
  other('other');

  const ReportReason(this.wire);
  final String wire;

  static ReportReason fromWire(String? v) =>
      values.firstWhere((r) => r.wire == v, orElse: () => ReportReason.other);
}

enum ReportStatus {
  open,
  resolved,
  dismissed;

  static ReportStatus fromWire(String? v) =>
      values.firstWhere((s) => s.name == v, orElse: () => ReportStatus.open);
}

/// Signalement `reports/{targetType}_{targetId}_{reporterId}` (MOD-08).
class Report with ValueEquality {
  const Report({
    required this.id,
    required this.targetType,
    required this.targetId,
    this.postId,
    required this.reporterId,
    required this.reason,
    this.details = '',
    this.status = ReportStatus.open,
    this.resolvedBy,
    this.resolvedAt,
    this.resolution,
    this.createdAt,
  });

  final String id;
  final ReportTargetType targetType;
  final String targetId;

  /// Post parent, obligatoire pour un commentaire.
  final String? postId;
  final String reporterId;
  final ReportReason reason;
  final String details;
  final ReportStatus status;
  final String? resolvedBy;
  final DateTime? resolvedAt;
  final String? resolution;
  final DateTime? createdAt;

  Report copyWith({ReportStatus? status}) => Report(
    id: id,
    targetType: targetType,
    targetId: targetId,
    postId: postId,
    reporterId: reporterId,
    reason: reason,
    details: details,
    status: status ?? this.status,
    resolvedBy: resolvedBy,
    resolvedAt: resolvedAt,
    resolution: resolution,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [
    id, targetType, targetId, postId, reporterId, reason, details, status,
    resolvedBy, resolvedAt, resolution, createdAt,
  ];
}

/// Corps de `POST /reports`.
class ReportDraft with ValueEquality {
  const ReportDraft({
    required this.targetType,
    required this.targetId,
    this.postId,
    required this.reason,
    this.details = '',
  });

  final ReportTargetType targetType;
  final String targetId;
  final String? postId;
  final ReportReason reason;
  final String details;

  Map<String, dynamic> toJson() => {
    'targetType': targetType.name,
    'targetId': targetId,
    if (postId != null) 'postId': postId,
    'reason': reason.wire,
    'details': details,
  };

  @override
  List<Object?> get props => [targetType, targetId, postId, reason, details];
}

/// Réponse de `POST /reports`.
class ReportResult with ValueEquality {
  const ReportResult({required this.id, this.autoHidden = false});
  final String id;
  final bool autoHidden;
  @override
  List<Object?> get props => [id, autoHidden];
}

/// Ligne du journal d'audit `auditLog/{id}` (MOD-16, MOD-17).
class AuditEntry with ValueEquality {
  const AuditEntry({
    required this.id,
    required this.actorId,
    required this.action,
    required this.targetType,
    required this.targetId,
    this.details = const {},
    this.createdAt,
  });

  final String id;

  /// uid du modérateur, ou `"system"` (masquage automatique).
  final String actorId;

  /// `approve_edit`, `hide_post`, `merge_spots`… (MOD-17).
  final String action;
  final String targetType;
  final String targetId;
  final Map<String, dynamic> details;
  final DateTime? createdAt;

  AuditEntry copyWith({Map<String, dynamic>? details}) => AuditEntry(
    id: id,
    actorId: actorId,
    action: action,
    targetType: targetType,
    targetId: targetId,
    details: details ?? this.details,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [id, actorId, action, targetType, targetId, details, createdAt];
}

/// Réglages `settings/moderation` (MOD-18).
class ModerationSettings with ValueEquality {
  const ModerationSettings({this.autoHideThreshold = 3});

  /// Nombre de signaleurs distincts qui masque un post ; 0 = désactivé.
  final int autoHideThreshold;

  ModerationSettings copyWith({int? autoHideThreshold}) =>
      ModerationSettings(autoHideThreshold: autoHideThreshold ?? this.autoHideThreshold);

  @override
  List<Object?> get props => [autoHideThreshold];
}

/// Nombre de posts créés un jour donné (graphique 14 jours, BO-03).
class DayActivity with ValueEquality {
  const DayActivity({required this.day, required this.count, this.users = 0});
  final DateTime day;

  /// Posts publiés ce jour-là.
  final int count;

  /// Nouveaux utilisateurs inscrits ce jour-là.
  final int users;
  @override
  List<Object?> get props => [day, count, users];
}

/// Spot du classement du tableau de bord (BO-04).
class TopSpot with ValueEquality {
  const TopSpot({
    required this.spotId,
    required this.title,
    this.postCount = 0,
    this.ratingCount = 0,
    this.ratingAverage = 0,
  });
  final String spotId;
  final String title;
  final int postCount;
  final int ratingCount;
  final double ratingAverage;
  @override
  List<Object?> get props => [spotId, title, postCount, ratingCount, ratingAverage];
}

/// Réponse de `GET /admin/stats` (BO-02 à BO-04).
class AdminStats with ValueEquality {
  const AdminStats({
    this.users = 0,
    this.spots = 0,
    this.posts = 0,
    this.videoPosts = 0,
    this.openReports = 0,
    this.pendingSuggestions = 0,
    this.activity14d = const [],
    this.topSpots = const [],
  });

  final int users;
  final int spots;
  final int posts;
  final int videoPosts;
  final int openReports;
  final int pendingSuggestions;
  final List<DayActivity> activity14d;
  final List<TopSpot> topSpots;

  @override
  List<Object?> get props =>
      [users, spots, posts, videoPosts, openReports, pendingSuggestions, activity14d, topSpots];
}

/// Réponse de `POST /admin/spots/{id}/merge`.
class MergeResult with ValueEquality {
  const MergeResult({required this.into, required this.movedPosts});
  final String into;
  final int movedPosts;
  @override
  List<Object?> get props => [into, movedPosts];
}
