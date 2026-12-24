import 'media.dart';
import 'value_equality.dart';

/// Une publication rattachée à un spot (§2.6 Post).
class Post with ValueEquality {
  const Post({
    required this.id,
    required this.spotId,
    required this.authorId,
    this.authorName = '',
    this.authorAvatarUrl,
    required this.media,
    this.caption = '',
    this.hashtags = const [],
    this.mentions = const [],
    this.likeCount = 0,
    this.commentCount = 0,
    this.hidden = false,
    this.hiddenBy,
    this.hiddenAt,
    this.createdAt,
    this.pendingSync = false,
  });

  final String id;
  final String spotId;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final List<Media> media;
  final String caption;
  final List<String> hashtags;
  final List<String> mentions;
  final int likeCount;
  final int commentCount;
  final bool hidden;

  /// `"auto"` (masquage automatique) ou uid du modérateur.
  final String? hiddenBy;
  final DateTime? hiddenAt;
  final DateTime? createdAt;

  /// `true` pour un post créé hors ligne, encore dans la file d'envoi (OFF-10).
  final bool pendingSync;

  bool get hasVideo => media.any((m) => m.isVideo);

  /// Vignette du post : premier média (poster si vidéo).
  String? get thumbnailUrl => media.isEmpty ? null : media.first.thumbnailUrl;

  Post copyWith({
    String? spotId,
    String? caption,
    int? likeCount,
    int? commentCount,
    bool? hidden,
    List<Media>? media,
    bool? pendingSync,
  }) => Post(
    id: id,
    spotId: spotId ?? this.spotId,
    authorId: authorId,
    authorName: authorName,
    authorAvatarUrl: authorAvatarUrl,
    media: media ?? this.media,
    caption: caption ?? this.caption,
    hashtags: hashtags,
    mentions: mentions,
    likeCount: likeCount ?? this.likeCount,
    commentCount: commentCount ?? this.commentCount,
    hidden: hidden ?? this.hidden,
    hiddenBy: hiddenBy,
    hiddenAt: hiddenAt,
    createdAt: createdAt,
    pendingSync: pendingSync ?? this.pendingSync,
  );

  @override
  List<Object?> get props => [
    id, spotId, authorId, authorName, authorAvatarUrl, media, caption,
    hashtags, mentions, likeCount, commentCount, hidden, hiddenBy, hiddenAt,
    createdAt, pendingSync,
  ];
}

/// Corps de `POST /posts` (l'UUID est généré une seule fois par l'app, OFF-04).
class PostDraft with ValueEquality {
  const PostDraft({
    required this.id,
    required this.spotId,
    required this.media,
    this.caption = '',
  });

  final String id;
  final String spotId;
  final List<Media> media;
  final String caption;

  Map<String, dynamic> toJson() => {
    'id': id,
    'spotId': spotId,
    'media': [for (final m in media) m.toJson()],
    'caption': caption,
  };

  @override
  List<Object?> get props => [id, spotId, media, caption];
}
