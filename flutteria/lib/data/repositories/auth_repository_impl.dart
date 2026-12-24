import 'package:firebase_auth/firebase_auth.dart';

import '../../core/errors/failure.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/user_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._auth, this._users);

  final FirebaseAuth _auth;
  final UserRepository _users;

  @override
  Stream<String?> watchUid() => _auth.authStateChanges().map((u) => u?.uid);

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _guard(() => _auth.signInWithEmailAndPassword(email: email.trim(), password: password));
    // Filet de sécurité : crée le profil s'il manque (idempotent, AUTH-08).
    // Une erreur ici ne bloque pas la connexion.
    final name = _auth.currentUser?.displayName ?? email.trim().split('@').first;
    try {
      await _users.initProfile(name);
    } on Failure {
      // API injoignable : le profil sera créé à la prochaine connexion.
    }
  }

  @override
  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await _guard(
      () => _auth.createUserWithEmailAndPassword(email: email.trim(), password: password),
    );
    await credential.user?.updateDisplayName(displayName.trim());
    // Jeton rafraîchi pour que l'API voie le nouveau nom (AUTH-07).
    await credential.user?.getIdToken(true);
    await _users.initProfile(displayName.trim());
  }

  @override
  Future<void> signOut() => _auth.signOut();

  /// Traduit les codes Firebase Auth en [Failure] (AUTH-14).
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on FirebaseAuthException catch (e) {
      throw switch (e.code) {
        'invalid-credential' || 'wrong-password' || 'user-not-found' || 'user-disabled' =>
          const AuthFailure(AuthErrorCode.invalidCredentials),
        'email-already-in-use' => const AuthFailure(AuthErrorCode.emailAlreadyInUse),
        'weak-password' => const AuthFailure(AuthErrorCode.weakPassword),
        'invalid-email' => const AuthFailure(AuthErrorCode.invalidEmail),
        'too-many-requests' => const AuthFailure(AuthErrorCode.tooManyRequests),
        'network-request-failed' => const NetworkFailure(),
        _ => UnknownFailure(e.code),
      };
    }
  }
}
