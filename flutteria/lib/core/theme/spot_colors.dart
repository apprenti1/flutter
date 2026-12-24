import 'package:material_ui/material_ui.dart';

import 'palettes.dart';

/// Couleurs neutres de la maquette (`themes.css`), exposées comme une
/// extension du thème : `context.colors.muted`, `context.colors.like`…
@immutable
class SpotColors extends ThemeExtension<SpotColors> {
  const SpotColors({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.fg,
    required this.muted,
    required this.line,
    required this.like,
    required this.star,
    required this.primary,
    required this.onPrimary,
    required this.ring,
  });

  final Color bg;
  final Color surface;
  final Color surface2;
  final Color fg;
  final Color muted;
  final Color line;

  /// Cœur J'aime et pastilles.
  final Color like;

  /// Étoiles de note.
  final Color star;
  final Color primary;
  final Color onPrimary;

  /// Dégradé des anneaux d'avatar et de catégorie.
  final List<Color> ring;

  LinearGradient get ringGradient => LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: ring,
  );

  /// Neutres selon la palette et le mode (vinyl et ocean ont leurs propres sombres).
  factory SpotColors.of(AppPalette palette, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    var bg = dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
    var surface = dark ? const Color(0xFF121212) : const Color(0xFFFAFAFA);
    var surface2 = dark ? const Color(0xFF262626) : const Color(0xFFEFEFEF);
    var line = dark ? const Color(0xFF262626) : const Color(0xFFDBDBDB);
    if (dark && palette == AppPalette.vinyl) {
      bg = const Color(0xFF121212);
      surface = const Color(0xFF181818);
      surface2 = const Color(0xFF282828);
      line = const Color(0xFF282828);
    } else if (dark && palette == AppPalette.ocean) {
      bg = const Color(0xFF15202B);
      surface = const Color(0xFF192734);
      surface2 = const Color(0xFF22303F);
      line = const Color(0xFF38444D);
    }
    return SpotColors(
      bg: bg,
      surface: surface,
      surface2: surface2,
      fg: dark ? const Color(0xFFF5F5F5) : const Color(0xFF000000),
      muted: dark ? const Color(0xFFA8A8A8) : const Color(0xFF737373),
      line: line,
      like: const Color(0xFFFF3040),
      star: const Color(0xFFFFB800),
      primary: palette.primary(brightness),
      onPrimary: palette.onPrimary,
      ring: palette.ring,
    );
  }

  @override
  SpotColors copyWith({Color? bg, Color? fg, Color? primary}) => SpotColors(
    bg: bg ?? this.bg,
    surface: surface,
    surface2: surface2,
    fg: fg ?? this.fg,
    muted: muted,
    line: line,
    like: like,
    star: star,
    primary: primary ?? this.primary,
    onPrimary: onPrimary,
    ring: ring,
  );

  @override
  SpotColors lerp(SpotColors? other, double t) {
    if (other == null) return this;
    return SpotColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      fg: Color.lerp(fg, other.fg, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      line: Color.lerp(line, other.line, t)!,
      like: Color.lerp(like, other.like, t)!,
      star: Color.lerp(star, other.star, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      ring: t < 0.5 ? ring : other.ring,
    );
  }
}

/// Raccourci : `context.colors.muted`.
extension SpotColorsContext on BuildContext {
  SpotColors get colors => Theme.of(this).extension<SpotColors>()!;
}
