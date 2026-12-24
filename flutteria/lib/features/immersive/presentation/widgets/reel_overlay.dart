import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/utils/distance_text.dart';
import '../../../../core/utils/time_ago.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/category_chip.dart';
import '../../../../core/widgets/pending_sync_badge.dart';
import '../../../../data/providers.dart';
import '../../../post/presentation/providers/post_providers.dart';
import '../../../post/presentation/widgets/comments_sheet.dart';
import '../../../post/presentation/widgets/follow_button.dart';
import '../../../post/presentation/widgets/post_action_buttons.dart';
import '../../../post/presentation/widgets/share_sheet.dart';

const _shadow = [Shadow(blurRadius: 6, color: Colors.black54)];

/// Colonne d'actions à droite (FEED-09) : J'aime, commentaires, partage,
/// signet du spot, avatar de l'auteur. [round] : boutons ronds (desktop).
class ReelActions extends ConsumerWidget {
  const ReelActions({super.key, required this.postId, this.round = false});

  final String postId;
  final bool round;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spotId = ref.watch(postByIdProvider(postId).select((p) => p?.spotId)) ?? '';
    final comments = ref.watch(postByIdProvider(postId).select((p) => p?.commentCount ?? 0));
    final author = ref.watch(authorOfPostProvider(postId));
    final style = round ? ActionStyle.round : ActionStyle.reel;
    final l10n = context.l10n;
    const gap = SizedBox(height: 16);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LikeButton(postId: postId, style: style),
        gap,
        PlainActionButton(
          icon: Icons.chat_bubble_outline,
          mirror: true,
          style: style,
          tooltip: l10n.commonComment,
          label: formatShort(context, comments),
          onTap: () => openCommentsSheet(context, postId),
        ),
        gap,
        PlainActionButton(
          icon: Icons.send_outlined,
          style: style,
          tooltip: l10n.commonShare,
          label: l10n.commonShare,
          onTap: () => openShareSheet(context, postId: postId),
        ),
        gap,
        BookmarkButton(spotId: spotId, style: style),
        gap,
        if (author != null) AppAvatar(url: author.avatarUrl, size: round ? 40 : 44, ring: true, onTap: () => context.openUser(author.uid)),
      ],
    );
  }
}

/// Bas de l'écran : auteur + S'abonner, nom du spot cliquable, catégorie ·
/// distance · date, légende sur 2 lignes.
class ReelInfo extends ConsumerWidget {
  const ReelInfo({super.key, required this.postId, this.compact = false});

  final String postId;

  /// Desktop : spot dans une pastille, sans la ligne catégorie.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final post = ref.watch(postByIdProvider(postId));
    final author = ref.watch(authorOfPostProvider(postId));
    final spot = ref.watch(spotsByIdProvider.select((m) => m[post?.spotId]));
    final km = post == null ? null : ref.watch(spotDistanceKmProvider(post.spotId));
    if (post == null || author == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    const white = TextStyle(color: Colors.white, shadows: _shadow);
    return DefaultTextStyle.merge(
      style: white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            if (compact) ...[AppAvatar(url: author.avatarUrl, size: 30), const SizedBox(width: 8)],
            GestureDetector(
              onTap: () => context.openUser(author.uid),
              child: Text(author.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            ),
            if (post.pendingSync) ...[const SizedBox(width: 6), const PendingSyncBadge(compact: true)],
            const SizedBox(width: 8),
            FollowButton(uid: author.uid, label: author.label, style: FollowStyle.outline),
          ]),
          const SizedBox(height: 8),
          if (spot != null) _SpotButton(spotId: spot.id, title: spot.title, pill: compact, distance: km == null ? null : distanceText(l10n, km)),
          if (spot != null && !compact) ...[
            const SizedBox(height: 6),
            Row(children: [
              Icon(categoryIcon(spot.category), size: 15, color: Colors.white70),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  [categoryLabel(l10n, spot.category), if (km != null) distanceText(l10n, km), timeAgo(l10n, post.createdAt)].join(' · '),
                  style: const TextStyle(fontSize: 12.5, color: Colors.white70),
                ),
              ),
            ]),
          ],
          if (post.caption.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(post.caption, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, height: 1.3)),
          ],
        ],
      ),
    );
  }
}

/// « 📍 Rooftop du Perchoir › » (mobile) ou pastille translucide (desktop).
class _SpotButton extends StatelessWidget {
  const _SpotButton({required this.spotId, required this.title, required this.pill, this.distance});

  final String spotId;
  final String title;
  final bool pill;
  final String? distance;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.location_on, size: pill ? 16 : 20, color: pill ? Colors.white : context.colors.primary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: pill ? 13.5 : 17, fontWeight: FontWeight.w700, color: Colors.white, shadows: _shadow),
          ),
        ),
        if (pill && distance != null) Text(' · $distance', style: const TextStyle(fontSize: 13, color: Colors.white70)),
        if (!pill) const Icon(Icons.chevron_right, color: Colors.white, size: 20),
      ],
    );
    return GestureDetector(
      onTap: () => context.openSpot(spotId),
      child: pill
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(999)),
              child: content,
            )
          : content,
    );
  }
}
