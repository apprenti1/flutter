import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/spot_colors.dart';

/// État vide : icône, message et action facultative.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, this.icon = Icons.inbox_outlined, this.message, this.action});

  final IconData icon;
  final String? message;

  /// Bouton facultatif (ex. « Publier ici »).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: context.colors.muted),
            const SizedBox(height: 12),
            Text(
              message ?? context.l10n.commonEmpty,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.colors.muted),
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
