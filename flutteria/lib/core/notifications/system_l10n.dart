import 'dart:ui' show PlatformDispatcher;

import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/preferences.dart';

/// Textes traduits SANS `BuildContext` : noms des canaux, notification
/// « post publié » envoyée depuis l'arrière-plan.
///
/// Même règle que l'app (décision 1) : la langue choisie dans les Paramètres,
/// sinon celle du téléphone si FR/EN, sinon FR.
AppLocalizations systemL10n(String? storedLanguage) =>
    lookupAppLocalizations(resolveLocale(storedLanguage, PlatformDispatcher.instance.locales));

/// Variante pour l'arrière-plan : relit la langue dans les préférences.
Future<AppLocalizations> systemL10nFromPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  return systemL10n(prefs.getString('language'));
}
