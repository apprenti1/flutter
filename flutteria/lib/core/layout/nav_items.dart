import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../router/routes.dart';

/// Icône (inactive, active) et libellé de chaque onglet, communs au mobile et au desktop.
({IconData icon, IconData activeIcon, String label}) tabInfo(BuildContext context, AppTab tab) {
  final l10n = context.l10n;
  return switch (tab) {
    AppTab.home => (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: l10n.navHome),
    AppTab.search => (icon: Icons.search, activeIcon: Icons.search, label: l10n.navSearch),
    AppTab.immersive => (icon: Icons.movie_outlined, activeIcon: Icons.movie, label: l10n.navImmersive),
    AppTab.map => (icon: Icons.map_outlined, activeIcon: Icons.map, label: l10n.navMap),
    AppTab.messages => (
      icon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_rounded,
      label: l10n.navMessages,
    ),
  };
}
