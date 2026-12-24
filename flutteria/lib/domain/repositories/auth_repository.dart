/// Authentification e-mail + mot de passe (Firebase Auth).
abstract interface class AuthRepository {
  /// uid de l'utilisateur connecté, `null` si déconnecté.
  Stream<String?> watchUid();

  String? get currentUid;

  Future<void> signIn({required String email, required String password});

  /// Crée le compte, renseigne le nom puis crée le profil via l'API.
  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  });

  Future<void> signOut();
}
