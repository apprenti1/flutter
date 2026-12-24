import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:flutteria/core/errors/failure_message.dart';
import 'package:flutteria/l10n/gen/app_localizations_en.dart';
import 'package:flutteria/l10n/gen/app_localizations_fr.dart';

void main() {
  final fr = AppLocalizationsFr();
  final en = AppLocalizationsEn();

  test('chaque Failure a un message traduit (API-07)', () {
    const failures = <Failure>[
      NetworkFailure(), UnauthorizedFailure(), ForbiddenFailure(), SuspendedFailure(),
      NotFoundFailure(), ValidationFailure('x'), ConflictFailure('y'), ServerFailure(500),
      AuthFailure(AuthErrorCode.invalidCredentials), UnknownFailure(),
    ];
    for (final f in failures) {
      expect(failureMessage(fr, f), isNotEmpty);
      expect(failureMessage(en, f), isNot(failureMessage(fr, f)), reason: '$f');
    }
  });

  test('cas particuliers (API-14, MEDIA-15)', () {
    expect(failureMessage(fr, const SuspendedFailure()), 'Votre compte est suspendu');
    expect(failureMessage(fr, const ServerFailure(413)), 'Fichier trop lourd');
    expect(failureMessage(fr, const ServerFailure(415)), 'Format non supporté');
    expect(failureMessage(fr, const ValidationFailure('Vidéo trop longue (60 s maximum)')),
        'Vidéo trop longue (60 s maximum)');
    expect(failureMessage(fr, StateError('x')), fr.errorUnknown);
  });
}
