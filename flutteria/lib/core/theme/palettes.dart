import 'package:material_ui/material_ui.dart';

/// Les 5 palettes de la maquette (`core.js` THEMES et `themes.css`).
///
/// Une palette fixe la couleur d'action (`primary`) et le dégradé des anneaux
/// (avatars, catégories). Les neutres clairs/sombres viennent de [SpotColors].
enum AppPalette {
  sunset(
    primaryLight: Color(0xFF0095F6),
    primaryDark: Color(0xFF0095F6),
    onPrimary: Colors.white,
    ring: [Color(0xFFF09433), Color(0xFFE6683C), Color(0xFFDC2743), Color(0xFFCC2366), Color(0xFFBC1888)],
    swatch: [Color(0xFFF09433), Color(0xFFDC2743), Color(0xFF0095F6)],
  ),
  vinyl(
    primaryLight: Color(0xFF1ED760),
    primaryDark: Color(0xFF1ED760),
    onPrimary: Colors.black,
    ring: [Color(0xFF1ED760), Color(0xFF169C46), Color(0xFF1ED760)],
    swatch: [Color(0xFF1ED760), Color(0xFF121212), Color(0xFFFFFFFF)],
  ),
  ghost(
    // En clair, jaune plus soutenu pour rester lisible sur blanc (themes.css).
    primaryLight: Color(0xFFEAC800),
    primaryDark: Color(0xFFFFFC00),
    onPrimary: Colors.black,
    ring: [Color(0xFFFFFC00), Color(0xFFFFD000), Color(0xFFFF9F00)],
    swatch: [Color(0xFFFFFC00), Color(0xFF000000), Color(0xFFFF9F00)],
  ),
  ocean(
    primaryLight: Color(0xFF1D9BF0),
    primaryDark: Color(0xFF1D9BF0),
    onPrimary: Colors.white,
    ring: [Color(0xFF1D9BF0), Color(0xFF00C2FF), Color(0xFF6AD8FF)],
    swatch: [Color(0xFF1D9BF0), Color(0xFF15202B), Color(0xFF6AD8FF)],
  ),
  grape(
    primaryLight: Color(0xFF8B5CF6),
    primaryDark: Color(0xFF8B5CF6),
    onPrimary: Colors.white,
    ring: [Color(0xFF8B5CF6), Color(0xFFD946EF), Color(0xFFF472B6)],
    swatch: [Color(0xFF8B5CF6), Color(0xFFD946EF), Color(0xFFF472B6)],
  );

  const AppPalette({
    required this.primaryLight,
    required this.primaryDark,
    required this.onPrimary,
    required this.ring,
    required this.swatch,
  });

  final Color primaryLight;
  final Color primaryDark;
  final Color onPrimary;

  /// Couleurs du dégradé à 45° des anneaux (`--ring`).
  final List<Color> ring;

  /// 3 pastilles d'aperçu dans les Paramètres.
  final List<Color> swatch;

  /// Nom affiché (identique en FR et EN dans la maquette).
  String get label => name[0].toUpperCase() + name.substring(1);

  Color primary(Brightness b) => b == Brightness.dark ? primaryDark : primaryLight;

  /// Valeur stockée inconnue → sunset (PREF-10).
  static AppPalette fromName(String? value) =>
      values.firstWhere((p) => p.name == value, orElse: () => AppPalette.sunset);
}
