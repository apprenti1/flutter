import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/system_integration.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/preferences.dart';
import 'features/create/data/create_post_sync.dart';
import 'l10n/gen/app_localizations.dart';

/// Racine de l'app : thème (palette + mode), langue et routeur.
///
/// Seul ce widget se reconstruit quand une préférence change (PREF-09).
class SpotShareApp extends ConsumerWidget {
  const SpotShareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider);
    final router = ref.watch(routerProvider);
    // Démarre la synchronisation hors ligne (OFF-07), avec le handler des
    // posts enregistré dès le lancement (pas seulement à l'écran de création).
    ref.watch(createPostSyncProvider);
    // Push, widget d'écran d'accueil et tâches de fond (Android, iOS).
    ref.watch(systemIntegrationProvider);
    return MaterialApp.router(
      title: 'SpotShare',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(prefs.palette, Brightness.light),
      darkTheme: buildAppTheme(prefs.palette, Brightness.dark),
      themeMode: prefs.themeMode,
      themeAnimationDuration: const Duration(milliseconds: 250),
      // Langue choisie, sinon celle du téléphone si FR/EN, sinon FR (décision 1).
      locale: prefs.languageCode == null ? null : Locale(prefs.languageCode!),
      localeListResolutionCallback: (locales, supported) =>
          resolveLocale(prefs.languageCode, locales ?? const []),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
