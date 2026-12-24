import 'package:material_ui/material_ui.dart';

/// Largeurs de mise en page (PLAN §1.5).
class Breakpoints {
  const Breakpoints._();

  /// À partir de 900 px : barre latérale (desktop / tablette paysage).
  static const double desktop = 900;

  /// À partir de 1200 px : colonne de droite sur l'accueil.
  static const double wide = 1200;

  /// Largeur maximale du contenu central (fil, formulaires) sur desktop.
  static const double contentMaxWidth = 630;
}

extension BreakpointsContext on BuildContext {
  bool get isDesktop => MediaQuery.sizeOf(this).width >= Breakpoints.desktop;
  bool get isWide => MediaQuery.sizeOf(this).width >= Breakpoints.wide;
}
