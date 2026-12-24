import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';

export '../../l10n/gen/app_localizations.dart';

/// Raccourci : `context.l10n.navHome` au lieu de `AppLocalizations.of(context).navHome`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Code de la langue affichée (`fr` ou `en`), pour formater les nombres.
  String get languageCode => Localizations.localeOf(this).languageCode;
}
