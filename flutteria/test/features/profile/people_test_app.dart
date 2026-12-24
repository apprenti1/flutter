import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutteria/core/theme/app_theme.dart';
import 'package:flutteria/core/theme/preferences.dart';
import 'package:flutteria/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Petite app de test de la zone D : même thème et même langue que `app.dart`
/// (lus dans `preferencesProvider`), pour vérifier les changements en direct.
class PeopleTestApp extends ConsumerWidget {
  const PeopleTestApp({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider);
    return MaterialApp(
      theme: buildAppTheme(prefs.palette, Brightness.light),
      darkTheme: buildAppTheme(prefs.palette, Brightness.dark),
      themeMode: prefs.themeMode,
      locale: Locale(prefs.languageCode ?? 'fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );
  }
}
