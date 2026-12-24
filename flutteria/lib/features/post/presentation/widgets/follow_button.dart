import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../data/providers.dart';
import '../providers/interaction_providers.dart';
import 'guarded_action.dart';

/// Style du bouton S'abonner : plein (fil, détail) ou contour blanc (Immersif).
enum FollowStyle { filled, outline }

/// « S'abonner » / « Abonné » ; rien pour soi-même. Seul ce bouton se
/// reconstruit quand l'abonnement change.
class FollowButton extends ConsumerWidget {
  const FollowButton({super.key, required this.uid, required this.label, this.style = FollowStyle.filled});

  final String uid;

  /// Pseudo affiché dans le toast.
  final String label;
  final FollowStyle style;

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final following = await guarded(context, () => ref.read(postActionsProvider).toggleFollow(uid));
    if (following == null || !context.mounted) return;
    showInfoSnackBar(context, following ? l10n.feedFollowed(label) : l10n.feedUnfollowed(label));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(currentUidProvider) == uid) return const SizedBox.shrink();
    final following = ref.watch(followViewProvider(uid));
    final colors = context.colors;
    final text = Text(
      following ? context.l10n.commonFollowing : context.l10n.commonFollow,
      key: ValueKey(following),
      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
    );
    final child = AnimatedSwitcher(duration: const Duration(milliseconds: 180), child: text);
    if (style == FollowStyle.outline) {
      return OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white70),
          visualDensity: VisualDensity.compact,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () => _toggle(context, ref),
        child: child,
      );
    }
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: following ? colors.surface2 : colors.primary,
        foregroundColor: following ? colors.fg : colors.onPrimary,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: () => _toggle(context, ref),
      child: child,
    );
  }
}
