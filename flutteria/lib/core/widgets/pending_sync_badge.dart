import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/spot_colors.dart';

/// Badge « En attente de synchro » (OFF-10). [compact] : icône seule (vignettes).
class PendingSyncBadge extends StatelessWidget {
  const PendingSyncBadge({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.corePendingSync;
    return Tooltip(
      message: label,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 4 : 8, vertical: 4),
        decoration: BoxDecoration(
          color: context.colors.star.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_upload_outlined, size: 14, color: Colors.black),
            if (!compact) ...[
              const SizedBox(width: 4),
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.black, fontWeight: FontWeight.w600)),
            ],
          ],
        ),
      ),
    );
  }
}
