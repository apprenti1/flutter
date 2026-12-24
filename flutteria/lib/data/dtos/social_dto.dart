import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/entities.dart';
import 'read_helpers.dart';

/// Commentaires, J'aime, signets et abonnements.
class SocialDto {
  const SocialDto._();

  /// `posts/{postId}/comments/{id}`.
  static Comment comment(String postId, DocumentSnapshot<Json> doc) {
    final d = doc.data() ?? const {};
    return Comment(
      id: doc.id,
      postId: postId,
      text: readString(d['text']),
      authorId: readString(d['authorId']),
      authorName: readString(d['authorName']),
      authorAvatarUrl: d['authorAvatarUrl'] as String?,
      mentions: readStringList(d['mentions']),
      createdAt: readDate(d['createdAt']),
    );
  }

  /// `users/{uid}/favorites/{spotId}`.
  static Favorite favorite(DocumentSnapshot<Json> doc) {
    final d = doc.data() ?? const {};
    return Favorite(spotId: readString(d['spotId'], doc.id), createdAt: readDate(d['createdAt']));
  }

  /// `follows/{followerId}_{followedId}`.
  static Follow follow(DocumentSnapshot<Json> doc) {
    final d = doc.data() ?? const {};
    return Follow(
      followerId: readString(d['followerId']),
      followedId: readString(d['followedId']),
      createdAt: readDate(d['createdAt']),
    );
  }

  static LikeResult likeResult(Object? json) {
    final d = readMap(json);
    return LikeResult(liked: d['liked'] == true, likeCount: readInt(d['likeCount']));
  }

  static FollowResult followResult(Object? json) {
    final d = readMap(json);
    return FollowResult(following: d['following'] == true, followerCount: readInt(d['followerCount']));
  }

  static RatingResult ratingResult(Object? json) {
    final d = readMap(json);
    return RatingResult(ratingCount: readInt(d['ratingCount']), ratingAverage: readDouble(d['ratingAverage']));
  }
}
