import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'palettes.dart';

/// SharedPreferences chargé dans `main()` avant `runApp` (lecture synchrone,
/// pas de flash du mauvais thème, PREF-08). Remplacé dans `ProviderScope`.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider doit être remplacé dans main()'),
);

/// Préférences locales : mode, palette et langue (décisions 1 et 2).
@immutable
class AppPreferences {
  const AppPreferences({
    this.themeMode = ThemeMode.system,
    this.palette = AppPalette.sunset,
    this.languageCode,
  });

  final ThemeMode themeMode;
  final AppPalette palette;

  /// `fr`, `en`, ou `null` pour suivre le téléphone.
  final String? languageCode;

  AppPreferences copyWith({
    ThemeMode? themeMode,
    AppPalette? palette,
    String? Function()? languageCode,
  }) => AppPreferences(
    themeMode: themeMode ?? this.themeMode,
    palette: palette ?? this.palette,
    // Fonction pour pouvoir remettre la langue à null (« suivre le téléphone »).
    languageCode: languageCode != null ? languageCode() : this.languageCode,
  );
}

/// Langue effective (décision 1) : la langue choisie si elle est valide, sinon
/// celle du téléphone si FR ou EN, sinon FR.
Locale resolveLocale(String? stored, List<Locale> deviceLocales) {
  if (stored == 'fr' || stored == 'en') return Locale(stored!);
  for (final l in deviceLocales) {
    if (l.languageCode == 'fr' || l.languageCode == 'en') return Locale(l.languageCode);
  }
  return const Locale('fr');
}

class PreferencesController extends Notifier<AppPreferences> {
  static const _kMode = 'themeMode';
  static const _kPalette = 'palette';
  static const _kLanguage = 'language';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppPreferences build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final lang = prefs.getString(_kLanguage);
    return AppPreferences(
      // Valeur invalide → system (PREF-03) / sunset (PREF-10) / téléphone (PREF-07).
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == prefs.getString(_kMode),
        orElse: () => ThemeMode.system,
      ),
      palette: AppPalette.fromName(prefs.getString(_kPalette)),
      languageCode: (lang == 'fr' || lang == 'en') ? lang : null,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setString(_kMode, mode.name);
  }

  Future<void> setPalette(AppPalette palette) async {
    state = state.copyWith(palette: palette);
    await _prefs.setString(_kPalette, palette.name);
  }

  /// `null` = suivre le téléphone : la clé est supprimée (PREF-05).
  Future<void> setLanguage(String? code) async {
    state = state.copyWith(languageCode: () => code);
    if (code == null) {
      await _prefs.remove(_kLanguage);
    } else {
      await _prefs.setString(_kLanguage, code);
    }
  }
}

final preferencesProvider = NotifierProvider<PreferencesController, AppPreferences>(
  PreferencesController.new,
);
