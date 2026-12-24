/// Authentification Firebase : e-mail + mot de passe, ou Google (OAuth).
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

  /// Connexion OAuth avec un compte Google ; crée le profil s'il n'existe pas.
  Future<void> signInWithGoogle();

  Future<void> signOut();
}
