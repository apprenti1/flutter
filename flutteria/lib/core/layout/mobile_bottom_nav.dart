import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../router/routes.dart';
import '../theme/spot_colors.dart';
import '../widgets/count_badge.dart';
import 'nav_items.dart';

/// Barre du bas à 5 onglets (NAV-02). En Immersif elle passe en sombre.
class MobileBottomNav extends StatelessWidget {
  const MobileBottomNav({super.key, required this.current, required this.onSelect});

  final AppTab current;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final dark = current == AppTab.immersive;
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: dark ? Colors.black : colors.bg,
        border: Border(top: BorderSide(color: dark ? Colors.white12 : colors.line, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              for (final tab in AppTab.values)
                Expanded(
                  child: _NavButton(tab: tab, selected: tab == current, dark: dark, onTap: () => onSelect(tab)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends ConsumerWidget {
  const _NavButton({required this.tab, required this.selected, required this.dark, required this.onTap});

  final AppTab tab;
  final bool selected;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = tabInfo(context, tab);
    final colors = context.colors;
    final active = dark ? Colors.white : colors.fg;
    final inactive = dark ? Colors.white60 : colors.muted;
    final color = selected ? active : inactive;
    final unread = tab == AppTab.messages ? ref.watch(unreadConversationsCountProvider) : 0;
    return InkResponse(
      onTap: onTap,
      child: Semantics(
        selected: selected,
        button: true,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CountBadge(
              count: unread,
              child: Icon(selected ? info.activeIcon : info.icon, size: 26, color: selected ? active : (dark ? inactive : colors.fg)),
            ),
            const SizedBox(height: 1),
            Text(
              info.label,
              maxLines: 1,
              style: TextStyle(fontSize: 11, color: color, fontWeight: selected ? FontWeight.w700 : FontWeight.w400),
            ),
          ],
        ),
      ),
    );
  }
}
