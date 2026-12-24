/// Erreurs métier de l'app, une sous-classe par cas (API-03, API-14).
///
/// Classe scellée : un `switch` sur une `Failure` doit traiter tous les cas,
/// sinon l'analyseur refuse de compiler (voir `failure_message.dart`).
sealed class Failure implements Exception {
  const Failure();
}

/// Pas de réseau ou délai dépassé (API-05).
final class NetworkFailure extends Failure {
  const NetworkFailure();
  @override
  String toString() => 'NetworkFailure';
}

/// 401 : jeton absent, invalide ou expiré.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure();
  @override
  String toString() => 'UnauthorizedFailure';
}

/// 403 sans code particulier (rôle insuffisant, pas propriétaire…).
final class ForbiddenFailure extends Failure {
  const ForbiddenFailure({this.code, this.message});

  /// Code machine du serveur (`forbidden_role`, `not_owner`…), s'il existe.
  final String? code;
  final String? message;
  @override
  String toString() => 'ForbiddenFailure($code)';
}

/// 403 avec `code == "suspended"` : compte suspendu (ROLE-05).
final class SuspendedFailure extends Failure {
  const SuspendedFailure();
  @override
  String toString() => 'SuspendedFailure';
}

/// 404.
final class NotFoundFailure extends Failure {
  const NotFoundFailure([this.message]);
  final String? message;
  @override
  String toString() => 'NotFoundFailure($message)';
}

/// 400 ou 422 : données refusées par le serveur (API-04).
final class ValidationFailure extends Failure {
  const ValidationFailure(this.message);
  final String message;
  @override
  String toString() => 'ValidationFailure($message)';
}

/// 409 : conflit (spot fusionné, pseudo pris, fiche modifiée…).
final class ConflictFailure extends Failure {
  const ConflictFailure(this.message);
  final String message;
  @override
  String toString() => 'ConflictFailure($message)';
}

/// Tout autre statut HTTP (413, 415, 500, 502…).
final class ServerFailure extends Failure {
  const ServerFailure(this.statusCode);
  final int statusCode;
  @override
  String toString() => 'ServerFailure($statusCode)';
}

/// Erreurs de Firebase Auth traduites (AUTH-14).
enum AuthErrorCode { invalidCredentials, emailAlreadyInUse, weakPassword, invalidEmail, tooManyRequests, cancelled }

/// Échec de connexion ou d'inscription.
final class AuthFailure extends Failure {
  const AuthFailure(this.code);
  final AuthErrorCode code;
  @override
  String toString() => 'AuthFailure($code)';
}

/// Erreur imprévue (bug, réponse illisible…).
final class UnknownFailure extends Failure {
  const UnknownFailure([this.cause]);
  final Object? cause;
  @override
  String toString() => 'UnknownFailure($cause)';
}
