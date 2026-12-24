import '../entities/entities.dart';

/// Profils `users/{uid}`.
abstract interface class UserRepository {
  Stream<AppUser?> watch(String uid);

  /// Tous les profils (recherche côté app, décision 21 ; back-office).
  Stream<List<AppUser>> watchAll();

  /// `POST /me/profile` : crée le profil et un pseudo unique à l'inscription.
  /// Idempotent. Retourne le pseudo.
  Future<String> initProfile(String displayName);

  /// Écriture directe des champs éditables par le propriétaire (PROF-13).
  Future<void> updateProfile(
    String uid, {
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? language,
    String? themeMode,
  });

  /// `PUT /me/handle` (PROF-14). Retourne le pseudo normalisé.
  Future<String> setHandle(String handle);
}
