import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/utils/time_ago.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../domain/usecases/format.dart';
import '../providers/interaction_providers.dart';
import '../providers/post_providers.dart';
import 'guarded_action.dart';

/// « 702 J'aime » : se reconstruit seul avec le bouton ♥ (FEED-04).
class LikeCountText extends ConsumerWidget {
  const LikeCountText({super.key, required this.postId, this.onTap});

  final String postId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(likeViewProvider(postId).select((v) => v.count));
    final text = context.l10n.coreLikeCount(count, formatCount(count, context.languageCode));
    return GestureDetector(
      onTap: onTap,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Text(text, key: ValueKey(count), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      ),
    );
  }
}

/// Note rapide du SPOT du post depuis le fil (exigence du sujet).
class QuickRateRow extends ConsumerWidget {
  const QuickRateRow({super.key, required this.spotId});

  final String spotId;

  Future<void> _rate(BuildContext context, WidgetRef ref, int value) async {
    final l10n = context.l10n;
    final ok = await guarded(context, () async {
      await ref.read(postActionsProvider).rate(spotId, value);
      return true;
    });
    if (ok == true && context.mounted) showInfoSnackBar(context, l10n.feedRated(value));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(myRatingViewProvider(spotId));
    final colors = context.colors;
    final l10n = context.l10n;
    return Row(
      children: [
        for (var k = 1; k <= 5; k++)
          Semantics(
            label: l10n.feedRateStars(k),
            selected: mine == k,
            button: true,
            child: InkResponse(
              radius: 18,
              onTap: () => _rate(context, ref, k),
              child: SizedBox.square(
                dimension: 30,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                  child: Icon(
                    k <= mine ? Icons.star_rounded : Icons.star_outline_rounded,
                    key: ValueKey(k <= mine),
                    size: 22,
                    color: k <= mine ? colors.star : colors.muted,
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            mine > 0 ? l10n.feedYouRated(mine) : l10n.feedTapToRate,
            style: TextStyle(fontSize: 12.5, color: colors.muted),
          ),
        ),
      ],
    );
  }
}

/// « Voir les 3 commentaires » (masqué s'il n'y en a pas).
class CommentsLink extends ConsumerWidget {
  const CommentsLink({super.key, required this.postId, required this.onTap});

  final String postId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(postByIdProvider(postId).select((p) => p?.commentCount ?? 0));
    if (n == 0) return const SizedBox.shrink();
    final l10n = context.l10n;
    final label = n == 1 ? l10n.feedViewOneComment : l10n.feedViewAllComments(formatCount(n, context.languageCode));
    return GestureDetector(
      onTap: onTap,
      child: Text(label, style: TextStyle(color: context.colors.muted, fontSize: 14)),
    );
  }
}

/// Heure relative du post (« il y a 4 h »).
class PostTimeAgo extends ConsumerWidget {
  const PostTimeAgo({super.key, required this.postId, this.style});

  final String postId;
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(postByIdProvider(postId).select((p) => p?.createdAt));
    return Text(timeAgo(context.l10n, date), style: style ?? TextStyle(fontSize: 11.5, color: context.colors.muted));
  }
}
