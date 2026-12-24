import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/collections.dart';
import '../dtos/user_dto.dart';

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(this._col, this._api);

  final Collections _col;
  final ApiClient _api;

  @override
  Stream<AppUser?> watch(String uid) => _col.users.doc(uid).snapshots().map(
    (doc) => doc.exists ? UserDto.fromFirestore(doc) : null,
  );

  @override
  Stream<List<AppUser>> watchAll() => _col.users.snapshots().map(
    (snap) => snap.docs.map(UserDto.fromFirestore).toList(),
  );

  @override
  Future<String> initProfile(String displayName) async {
    final json = await _api.post('/me/profile', body: {'displayName': displayName});
    return (json as Map?)?['handle'] as String? ?? '';
  }

  @override
  Future<void> updateProfile(
    String uid, {
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? language,
    String? themeMode,
  }) {
    // Seuls les champs éditables par le propriétaire (PROF-13) ; écriture directe.
    final changes = <String, dynamic>{
      if (displayName != null) 'displayName': displayName.trim(),
      if (bio != null) 'bio': bio.trim(),
      // `?valeur` : la clé n'est ajoutée que si la valeur n'est pas null.
      'avatarUrl': ?avatarUrl,
      'language': ?language,
      'themeMode': ?themeMode,
    };
    if (changes.isEmpty) return Future.value();
    return _col.users.doc(uid).update(changes);
  }

  @override
  Future<String> setHandle(String handle) async {
    final json = await _api.put('/me/handle', body: {'handle': handle});
    return (json as Map?)?['handle'] as String? ?? handle;
  }
}
