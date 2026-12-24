import '../../domain/usecases/validators.dart';
import '../../l10n/gen/app_localizations.dart';

/// Message traduit d'une erreur de champ (AUTH-05), `null` si pas d'erreur.
///
/// Usage dans un `TextFormField` :
/// `validator: (v) => fieldErrorMessage(context.l10n, SpotValidators.title(v ?? ''))`.
String? fieldErrorMessage(AppLocalizations l10n, FieldError? error) {
  if (error == null) return null;
  final limit = error.limit ?? 0;
  return switch (error.code) {
    FieldErrorCode.required => l10n.authErrorRequired,
    FieldErrorCode.invalidEmail => l10n.authErrorInvalidEmail,
    FieldErrorCode.passwordTooShort => l10n.authErrorPasswordTooShort,
    FieldErrorCode.passwordsDoNotMatch => l10n.authErrorPasswordsDoNotMatch,
    FieldErrorCode.tooShort => l10n.errorFieldTooShort(limit),
    FieldErrorCode.tooLong => l10n.errorFieldTooLong(limit),
    FieldErrorCode.invalidHandle => l10n.errorInvalidHandle,
    FieldErrorCode.tooManyTags => l10n.errorTooManyTags(limit),
    FieldErrorCode.tagTooLong => l10n.errorTagTooLong(limit),
    FieldErrorCode.invalidLocation => l10n.errorInvalidLocation,
  };
}
