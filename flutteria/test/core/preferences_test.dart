import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/theme/palettes.dart';
import 'package:flutteria/core/theme/preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> containerWith(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('valeurs par défaut (PREF-02, PREF-10)', () async {
    final c = await containerWith({});
    final p = c.read(preferencesProvider);
    expect(p.themeMode, ThemeMode.system);
    expect(p.palette, AppPalette.sunset);
    expect(p.languageCode, isNull);
  });

  test('valeurs invalides ignorées (PREF-03, PREF-07)', () async {
    final c = await containerWith({'themeMode': 'blue', 'palette': 'rainbow', 'language': 'de'});
    final p = c.read(preferencesProvider);
    expect(p.themeMode, ThemeMode.system);
    expect(p.palette, AppPalette.sunset);
    expect(p.languageCode, isNull);
  });

  test('persistance (PREF-01, PREF-05)', () async {
    final c = await containerWith({});
    final ctrl = c.read(preferencesProvider.notifier);
    await ctrl.setThemeMode(ThemeMode.dark);
    await ctrl.setPalette(AppPalette.grape);
    await ctrl.setLanguage('en');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('themeMode'), 'dark');
    expect(prefs.getString('palette'), 'grape');
    expect(prefs.getString('language'), 'en');
    await ctrl.setLanguage(null);
    expect(prefs.containsKey('language'), isFalse);
    expect(c.read(preferencesProvider).languageCode, isNull);
  });

  test('langue effective (décision 1)', () {
    expect(resolveLocale('en', const [Locale('fr')]), const Locale('en'));
    expect(resolveLocale(null, const [Locale('de'), Locale('en')]), const Locale('en'));
    expect(resolveLocale(null, const [Locale('de')]), const Locale('fr'));
    expect(resolveLocale('de', const []), const Locale('fr'));
  });
}
