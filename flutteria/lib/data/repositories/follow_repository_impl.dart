import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/follow_repository.dart';
import '../datasources/collections.dart';
import '../dtos/social_dto.dart';

/// Abonnements : lecture de `follows/{followerId}_{followedId}` dans Firestore,
/// écriture par l'API (`PUT`/`DELETE /users/{uid}/follow`, FOLLOW-01).
class FollowRepositoryImpl implements FollowRepository {
  FollowRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  /// L'id du document est connu : pas besoin de requête, on écoute le document.
  @override
  Stream<bool> watchIsFollowing(String followerId, String followedId) => col.follows
      .doc('${followerId}_$followedId')
      .snapshots()
      .map((doc) => doc.exists);

  @override
  Stream<List<Follow>> watchFollowers(String uid) => col.follows
      .where('followedId', isEqualTo: uid)
      .snapshots()
      .map((snap) => _sorted(snap.docs.map(SocialDto.follow)));

  @override
  Stream<List<Follow>> watchFollowing(String uid) => col.follows
      .where('followerId', isEqualTo: uid)
      .snapshots()
      .map((snap) => _sorted(snap.docs.map(SocialDto.follow)));

  @override
  Future<FollowResult> follow(String uid) async =>
      SocialDto.followResult(await api.put('/users/$uid/follow'));

  @override
  Future<FollowResult> unfollow(String uid) async =>
      SocialDto.followResult(await api.delete('/users/$uid/follow'));

  /// Plus récent d'abord. Le tri se fait dans l'app : un `orderBy` en plus du
  /// `where` demanderait un index composite.
  static List<Follow> _sorted(Iterable<Follow> follows) {
    final list = follows.toList();
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    list.sort((a, b) => (b.createdAt ?? epoch).compareTo(a.createdAt ?? epoch));
    return list;
  }
}
