import '../../l10n/gen/app_localizations.dart';
import 'failure.dart';

/// Message traduit pour n'importe quelle erreur (API-07, MEDIA-15).
///
/// Le `switch` est exhaustif sur la classe scellée [Failure] ; une erreur
/// qui n'est pas une `Failure` donne `errorUnknown`.
String failureMessage(AppLocalizations l10n, Object error) {
  if (error is! Failure) return l10n.errorUnknown;
  return switch (error) {
    NetworkFailure() => l10n.errorNetwork,
    UnauthorizedFailure() => l10n.errorUnauthorized,
    ForbiddenFailure() => l10n.errorForbidden,
    SuspendedFailure() => l10n.errorSuspended,
    NotFoundFailure() => l10n.errorNotFound,
    ValidationFailure(:final message) =>
      // 422 de durée vidéo (MEDIA-03) : message dédié.
      message.contains('60 s') ? l10n.errorVideoTooLong : l10n.errorValidation(message),
    ConflictFailure(:final message) => l10n.errorConflict(message),
    ServerFailure(statusCode: 413) => l10n.errorFileTooLarge,
    ServerFailure(statusCode: 415) => l10n.errorUnsupportedFormat,
    ServerFailure(:final statusCode) => l10n.errorServer(statusCode),
    AuthFailure(:final code) => switch (code) {
      AuthErrorCode.invalidCredentials => l10n.authErrorInvalidCredentials,
      AuthErrorCode.emailAlreadyInUse => l10n.authErrorEmailAlreadyInUse,
      AuthErrorCode.weakPassword => l10n.authErrorWeakPassword,
      AuthErrorCode.invalidEmail => l10n.authErrorInvalidEmail,
      AuthErrorCode.tooManyRequests => l10n.authErrorTooManyRequests,
      AuthErrorCode.cancelled => l10n.authErrorCancelled,
    },
    UnknownFailure() => l10n.errorUnknown,
  };
}
