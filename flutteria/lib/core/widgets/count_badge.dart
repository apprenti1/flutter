import 'package:material_ui/material_ui.dart';

import '../theme/spot_colors.dart';

/// Pastille rouge du nombre de non lus, « 99+ » au-delà (NAV-06).
/// Ne s'affiche pas si [count] vaut 0.
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: count > 0,
      backgroundColor: context.colors.like,
      textColor: Colors.white,
      offset: const Offset(8, -6),
      label: Text(count > 99 ? '99+' : '$count', style: const TextStyle(fontWeight: FontWeight.w700)),
      child: child,
    );
  }
}
