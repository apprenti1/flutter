import '../entities/entities.dart';

/// Code d'erreur d'un champ de formulaire, traduit par la présentation
/// (`fieldErrorMessage` dans core/errors).
enum FieldErrorCode {
  required,
  tooShort,
  tooLong,
  invalidEmail,
  passwordTooShort,
  passwordsDoNotMatch,
  invalidHandle,
  tooManyTags,
  tagTooLong,
  invalidLocation,
}

/// Erreur de champ : un code et, si utile, la borne (ex. 80 caractères).
class FieldError {
  const FieldError(this.code, [this.limit]);
  final FieldErrorCode code;
  final int? limit;

  @override
  bool operator ==(Object other) =>
      other is FieldError && other.code == code && other.limit == limit;
  @override
  int get hashCode => Object.hash(code, limit);
  @override
  String toString() => 'FieldError($code, $limit)';
}

/// Longueur en caractères visibles (un emoji compte pour 1, comme côté serveur).
int _len(String s) => s.runes.length;

FieldError? _length(String value, {int min = 0, required int max}) {
  final n = _len(value.trim());
  if (min > 0 && n == 0) return const FieldError(FieldErrorCode.required);
  if (n < min) return FieldError(FieldErrorCode.tooShort, min);
  if (n > max) return FieldError(FieldErrorCode.tooLong, max);
  return null;
}

/// Mêmes bornes que le serveur (SPOT-03 à SPOT-08, décision 7).
class SpotValidators {
  const SpotValidators._();

  static FieldError? title(String v) => _length(v, min: 3, max: 80);
  static FieldError? description(String v) => _length(v, max: 2000);
  static FieldError? address(String v) => _length(v, max: 200);

  static FieldError? location(GeoPosition? p) =>
      p == null || !p.isValid ? const FieldError(FieldErrorCode.invalidLocation) : null;

  /// Tags trimés, en minuscules, sans vide ni doublon (SPOT-08).
  static List<String> normalizeTags(Iterable<String> tags) {
    final result = <String>[];
    for (final raw in tags) {
      final tag = raw.trim().toLowerCase().replaceFirst(RegExp(r'^#'), '');
      if (tag.isNotEmpty && !result.contains(tag)) result.add(tag);
    }
    return result;
  }

  /// 10 tags au plus, 30 caractères chacun, après normalisation.
  static FieldError? tags(Iterable<String> tags) {
    final normalized = normalizeTags(tags);
    if (normalized.length > 10) return const FieldError(FieldErrorCode.tooManyTags, 10);
    if (normalized.any((t) => _len(t) > 30)) {
      return const FieldError(FieldErrorCode.tagTooLong, 30);
    }
    return null;
  }
}

/// Légende, commentaire, message, raison (POST-04, COM-08, MSG-03, MOD-01).
class TextValidators {
  const TextValidators._();

  static FieldError? caption(String v) => _length(v, max: 2200);
  static FieldError? comment(String v) => _length(v, min: 1, max: 500);
  static FieldError? message(String v) => _length(v, min: 1, max: 1000);
  static FieldError? reason(String v) => _length(v, min: 1, max: 500);
  static FieldError? reportDetails(String v) => _length(v, max: 500);
  static FieldError? groupName(String v) => _length(v, min: 1, max: 50);
}

/// Profil (PROF-04, PROF-05, PROF-14).
class ProfileValidators {
  const ProfileValidators._();

  static final _handle = RegExp(r'^[a-z0-9._]{3,30}$');

  static FieldError? displayName(String v) => _length(v, min: 1, max: 50);
  static FieldError? bio(String v) => _length(v, max: 300);

  static String normalizeHandle(String v) => v.trim().toLowerCase();

  static FieldError? handle(String v) => _handle.hasMatch(normalizeHandle(v))
      ? null
      : const FieldError(FieldErrorCode.invalidHandle);
}

/// Connexion et inscription (AUTH-01 à AUTH-04).
class AuthValidators {
  const AuthValidators._();

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static FieldError? email(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return const FieldError(FieldErrorCode.required);
    if (!_email.hasMatch(value)) return const FieldError(FieldErrorCode.invalidEmail);
    return null;
  }

  /// Mot de passe non trimé, 6 caractères minimum.
  static FieldError? password(String? v) {
    final value = v ?? '';
    if (value.isEmpty) return const FieldError(FieldErrorCode.required);
    if (value.length < 6) return const FieldError(FieldErrorCode.passwordTooShort, 6);
    return null;
  }

  static FieldError? confirmPassword(String? v, String password) {
    if (v == null || v.isEmpty) return const FieldError(FieldErrorCode.required);
    if (v != password) return const FieldError(FieldErrorCode.passwordsDoNotMatch);
    return null;
  }

  static FieldError? displayName(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return const FieldError(FieldErrorCode.required);
    if (_len(value) > 50) return const FieldError(FieldErrorCode.tooLong, 50);
    return null;
  }
}
