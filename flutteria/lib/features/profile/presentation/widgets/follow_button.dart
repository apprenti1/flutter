import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../data/providers.dart';
import '../providers/follow_providers.dart';

/// Bouton « S'abonner » / « Abonné » (FOLLOW-04).
///
/// C'est un `ConsumerWidget` à part : quand on appuie, seul ce bouton (et le
/// compteur d'abonnés, qui écoute le même contrôleur) se reconstruit, pas la
/// page entière.
class FollowButton extends ConsumerWidget {
  const FollowButton({super.key, required this.uid, this.expanded = false});

  final String uid;

  /// Grand bouton du profil (pleine largeur, hauteur 36) ou petit bouton de liste.
  final bool expanded;

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final name = ref.read(userProvider(uid)).value?.label ?? '';
    try {
      final result = await ref.read(followControllerProvider(uid).notifier).toggle(
        following: ref.read(isFollowingProvider(uid)).value ?? false,
        count: ref.read(followerCountProvider(uid)),
      );
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(result.following ? l10n.followDone(name) : l10n.followUndone(name))));
    } catch (error) {
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // On ne se montre pas sur son propre profil.
    if (ref.watch(currentUidProvider) == uid) return const SizedBox.shrink();
    final following = ref.watch(isFollowingProvider(uid)).value ?? false;
    final colors = context.colors;
    final l10n = context.l10n;
    return SizedBox(
      height: expanded ? 36 : 32,
      child: FilledButton(
        key: const ValueKey('follow-button'),
        style: FilledButton.styleFrom(
          backgroundColor: following ? colors.surface2 : colors.primary,
          foregroundColor: following ? colors.fg : colors.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: TextStyle(fontSize: expanded ? 14 : 13, fontWeight: FontWeight.w600),
        ),
        onPressed: () => _toggle(context, ref),
        // Fondu entre les deux libellés.
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            following ? l10n.commonFollowing : l10n.commonFollow,
            key: ValueKey(following),
          ),
        ),
      ),
    );
  }
}
