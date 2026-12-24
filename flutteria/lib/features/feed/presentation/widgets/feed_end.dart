import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';

/// Fin du fil : « Vous êtes à jour » dans un anneau dégradé.
class FeedCaughtUp extends StatelessWidget {
  const FeedCaughtUp({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 32),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: colors.ringGradient),
            child: DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, color: colors.bg),
              child: Icon(Icons.check, size: 32, color: colors.primary),
            ),
          ),
          const SizedBox(height: 12),
          Text(context.l10n.feedCaughtUp, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          Text(context.l10n.feedCaughtUpHint, textAlign: TextAlign.center, style: TextStyle(color: colors.muted)),
        ],
      ),
    );
  }
}
