import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/firebase/firebase_options.dart';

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
  Future<void> signInWithGoogle() async {
    await _guard(() async {
      if (kIsWeb) {
        // Web : fenêtre Google gérée directement par Firebase Auth.
        await _auth.signInWithPopup(GoogleAuthProvider());
      } else {
        // Android / iOS : Google Sign-In fournit un jeton d'identité,
        // échangé contre une session Firebase.
        final google = GoogleSignIn.instance;
        await google.initialize(serverClientId: DefaultFirebaseOptions.googleServerClientId);
        final account = await google.authenticate();
        final credential = GoogleAuthProvider.credential(idToken: account.authentication.idToken);
        await _auth.signInWithCredential(credential);
      }
    });
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      // Premier passage : crée le profil et le pseudo (idempotent).
      await _users.initProfile(user.displayName ?? user.email?.split('@').first ?? 'SpotSharer');
    } on Failure {
      // API injoignable : le profil sera créé à la prochaine connexion.
    }
  }

  @override
  Future<void> signOut() async {
    if (!kIsWeb) {
      // Sans ça, Google reconnecte automatiquement le même compte.
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    await _auth.signOut();
  }

  /// Traduit les codes Firebase Auth en [Failure] (AUTH-14).
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on GoogleSignInException catch (e) {
      // L'utilisateur a fermé la fenêtre Google : ce n'est pas une erreur à afficher.
      if (e.code == GoogleSignInExceptionCode.canceled) throw const AuthFailure(AuthErrorCode.cancelled);
      throw UnknownFailure(e.code.name);
    } on FirebaseAuthException catch (e) {
      throw switch (e.code) {
        'invalid-credential' || 'wrong-password' || 'user-not-found' || 'user-disabled' =>
          const AuthFailure(AuthErrorCode.invalidCredentials),
        'email-already-in-use' => const AuthFailure(AuthErrorCode.emailAlreadyInUse),
        'weak-password' => const AuthFailure(AuthErrorCode.weakPassword),
        'invalid-email' => const AuthFailure(AuthErrorCode.invalidEmail),
        'too-many-requests' => const AuthFailure(AuthErrorCode.tooManyRequests),
        'network-request-failed' => const NetworkFailure(),
        'popup-closed-by-user' || 'cancelled-popup-request' => const AuthFailure(AuthErrorCode.cancelled),
        _ => UnknownFailure(e.code),
      };
    }
  }
}
