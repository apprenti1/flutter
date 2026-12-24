import 'value_equality.dart';

/// Commentaire `posts/{postId}/comments/{id}` (§2.6 Comment v2).
class Comment with ValueEquality {
  const Comment({
    required this.id,
    required this.postId,
    required this.text,
    required this.authorId,
    this.authorName = '',
    this.authorAvatarUrl,
    this.mentions = const [],
    this.createdAt,
  });

  final String id;
  final String postId;
  final String text;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final List<String> mentions;
  final DateTime? createdAt;

  Comment copyWith({String? text}) => Comment(
    id: id,
    postId: postId,
    text: text ?? this.text,
    authorId: authorId,
    authorName: authorName,
    authorAvatarUrl: authorAvatarUrl,
    mentions: mentions,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props =>
      [id, postId, text, authorId, authorName, authorAvatarUrl, mentions, createdAt];
}

/// J'aime `posts/{postId}/likes/{uid}` : le document existe si le post est aimé.
class Like with ValueEquality {
  const Like({required this.postId, required this.uid, this.createdAt});

  final String postId;
  final String uid;
  final DateTime? createdAt;

  Like copyWith({DateTime? createdAt}) =>
      Like(postId: postId, uid: uid, createdAt: createdAt ?? this.createdAt);

  @override
  List<Object?> get props => [postId, uid, createdAt];
}

/// Réponse de `PUT/DELETE /posts/{id}/like`.
class LikeResult with ValueEquality {
  const LikeResult({required this.liked, required this.likeCount});
  final bool liked;
  final int likeCount;
  @override
  List<Object?> get props => [liked, likeCount];
}

/// Signet d'un spot `users/{uid}/favorites/{spotId}` (FAV-09).
class Favorite with ValueEquality {
  const Favorite({required this.spotId, this.createdAt});

  final String spotId;
  final DateTime? createdAt;

  Favorite copyWith({DateTime? createdAt}) =>
      Favorite(spotId: spotId, createdAt: createdAt ?? this.createdAt);

  @override
  List<Object?> get props => [spotId, createdAt];
}

/// Abonnement `follows/{followerId}_{followedId}`.
class Follow with ValueEquality {
  const Follow({required this.followerId, required this.followedId, this.createdAt});

  final String followerId;
  final String followedId;
  final DateTime? createdAt;

  /// ID du document Firestore.
  String get id => '${followerId}_$followedId';

  Follow copyWith({DateTime? createdAt}) => Follow(
    followerId: followerId,
    followedId: followedId,
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  List<Object?> get props => [followerId, followedId, createdAt];
}

/// Réponse de `PUT/DELETE /users/{uid}/follow`.
class FollowResult with ValueEquality {
  const FollowResult({required this.following, required this.followerCount});
  final bool following;
  final int followerCount;
  @override
  List<Object?> get props => [following, followerCount];
}

/// Réponse de `PUT /spots/{id}/rating`.
class RatingResult with ValueEquality {
  const RatingResult({required this.ratingCount, required this.ratingAverage});
  final int ratingCount;
  final double ratingAverage;
  @override
  List<Object?> get props => [ratingCount, ratingAverage];
}
