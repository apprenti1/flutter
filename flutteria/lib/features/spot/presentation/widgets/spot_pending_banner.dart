import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../providers/spot_providers.dart';

/// « Votre proposition de modification est en attente… » (maquette
/// `edit.pending_banner`). Rien si je n'ai pas de proposition en attente.
class SpotPendingBanner extends ConsumerWidget {
  const SpotPendingBanner({super.key, required this.spotId, this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 0)});

  final String spotId;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(myPendingSuggestionProvider(spotId)).value ?? false;
    final colors = context.colors;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: !pending
          ? const SizedBox.shrink()
          : Padding(
              key: const ValueKey('pending-suggestion'),
              padding: padding,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: colors.surface2, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.hourglass_empty, size: 19, color: colors.fg),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(context.l10n.suggestionPendingBanner, style: const TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
