import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../offline/offline_providers.dart';
import '../theme/spot_colors.dart';

/// Bandeau hors ligne avec le nombre d'envois en attente (OFF-10).
/// Ne prend aucune place quand on est en ligne.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(isOnlineProvider);
    final pending = ref.watch(pendingOpsProvider).value?.where((op) => !op.isFailed).length ?? 0;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: online
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              color: context.colors.surface2,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.cloud_off, size: 18, color: context.colors.muted),
                  const SizedBox(width: 8),
                  Expanded(child: Text(context.l10n.offlineBanner, style: const TextStyle(fontSize: 13))),
                  if (pending > 0)
                    Text(
                      context.l10n.offlinePending(pending),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                ],
              ),
            ),
    );
  }
}
