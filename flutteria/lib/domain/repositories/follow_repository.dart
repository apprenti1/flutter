import '../entities/entities.dart';

/// Abonnements (zone D).
abstract interface class FollowRepository {
  Stream<bool> watchIsFollowing(String followerId, String followedId);

  /// Abonnés de [uid].
  Stream<List<Follow>> watchFollowers(String uid);

  /// Abonnements de [uid].
  Stream<List<Follow>> watchFollowing(String uid);

  /// `PUT /users/{uid}/follow`.
  Future<FollowResult> follow(String uid);

  /// `DELETE /users/{uid}/follow`.
  Future<FollowResult> unfollow(String uid);
}
