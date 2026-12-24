import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/utils/distance_text.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/category_chip.dart';
import '../../../../core/widgets/network_media.dart';
import '../../../../core/widgets/pending_sync_badge.dart';
import '../../../../core/widgets/rating_stars.dart';
import '../../../../data/providers.dart';
import '../../../../domain/usecases/format.dart';
import '../providers/post_providers.dart';
import '../widgets/caption_text.dart';
import '../widgets/comment_composer.dart';
import '../widgets/comments_list.dart';
import '../widgets/follow_button.dart';
import '../widgets/post_action_buttons.dart';
import '../widgets/post_header.dart';
import '../widgets/post_menu_sheet.dart';
import '../widgets/post_texts.dart';
import '../widgets/share_sheet.dart';

/// Colonne de droite du détail desktop : auteur, légende, carte du spot,
/// commentaires, actions et champ d'ajout.
class PostDetailPanel extends StatelessWidget {
  const PostDetailPanel({super.key, required this.postId, required this.draft});

  final String postId;
  final CommentDraft draft;

  @override
  Widget build(BuildContext context) {
    final line = Divider(height: 1, color: context.colors.line);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PanelHeader(postId: postId),
        line,
        Expanded(
          child: ListView(
            children: [
              Padding(padding: const EdgeInsets.all(16), child: _CaptionSection(postId: postId)),
              line,
              Padding(padding: const EdgeInsets.all(16), child: _SpotCard(postId: postId)),
              line,
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(context.l10n.commentTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              CommentsList(postId: postId, onReply: draft.reply),
            ],
          ),
        ),
        line,
        _Footer(postId: postId, draft: draft),
      ],
    );
  }
}

class _PanelHeader extends ConsumerWidget {
  const _PanelHeader({required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final author = ref.watch(authorOfPostProvider(postId));
    final spotId = ref.watch(postByIdProvider(postId).select((p) => p?.spotId));
    final pending = ref.watch(postByIdProvider(postId).select((p) => p?.pendingSync ?? false));
    if (author == null || spotId == null) return const SizedBox(height: 64);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
      child: Row(
        children: [
          AppAvatar(url: author.avatarUrl, size: 32, ring: true, onTap: () => context.openUser(author.uid)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Flexible(child: Text(author.label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
                  if (pending) ...[const SizedBox(width: 6), const PendingSyncBadge(compact: true)],
                ]),
                SpotLink(spotId: spotId, fontSize: 12),
              ],
            ),
          ),
          FollowButton(uid: author.uid, label: author.label),
          IconButton(
            tooltip: context.l10n.feedMoreOptions,
            icon: const Icon(Icons.more_horiz),
            onPressed: () => openPostMenu(context, postId, onDetail: true),
          ),
        ],
      ),
    );
  }
}

class _CaptionSection extends ConsumerWidget {
  const _CaptionSection({required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final author = ref.watch(authorOfPostProvider(postId));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppAvatar(url: author?.avatarUrl, size: 32),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CaptionText(postId: postId, maxChars: 2200),
              const SizedBox(height: 4),
              PostTimeAgo(postId: postId),
            ],
          ),
        ),
      ],
    );
  }
}

/// Carte cliquable du spot : couverture, catégorie, distance, posts, note.
class _SpotCard extends ConsumerWidget {
  const _SpotCard({required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spotId = ref.watch(postByIdProvider(postId).select((p) => p?.spotId));
    final spot = ref.watch(spotsByIdProvider.select((m) => m[spotId]));
    if (spot == null) return const SizedBox.shrink();
    final km = ref.watch(spotDistanceKmProvider(spot.id));
    final colors = context.colors;
    final l10n = context.l10n;
    final muted = TextStyle(fontSize: 12, color: colors.muted);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.openSpot(spot.id),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(border: Border.all(color: colors.line), borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox.square(dimension: 56, child: NetworkMedia(url: spot.coverUrl, fallbackIcon: categoryIcon(spot.category))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(spot.title, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                    [categoryLabel(l10n, spot.category), if (km != null) distanceText(l10n, km), l10n.postPostsCount(spot.postCount)].join(' · '),
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                  Row(children: [
                    RatingStars(value: spot.ratingAverage, size: 14),
                    const SizedBox(width: 4),
                    Text('${formatRating(spot.ratingAverage, context.languageCode)} · ${l10n.coreRatingCount(spot.ratingCount, formatCount(spot.ratingCount, context.languageCode))}', style: muted),
                  ]),
                ],
              ),
            ),
            Text(l10n.postSeeSpot, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: colors.primary)),
          ],
        ),
      ),
    );
  }
}

class _Footer extends ConsumerWidget {
  const _Footer({required this.postId, required this.draft});

  final String postId;
  final CommentDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spotId = ref.watch(postByIdProvider(postId).select((p) => p?.spotId)) ?? '';
    final date = ref.watch(postByIdProvider(postId).select((p) => p?.createdAt));
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            LikeButton(postId: postId),
            PlainActionButton(icon: Icons.chat_bubble_outline, mirror: true, tooltip: l10n.commonComment, onTap: draft.focus.requestFocus),
            PlainActionButton(icon: Icons.send_outlined, tooltip: l10n.commonShare, onTap: () => openShareSheet(context, postId: postId)),
            const Spacer(),
            BookmarkButton(spotId: spotId),
          ]),
          Padding(padding: const EdgeInsets.only(left: 4), child: LikeCountText(postId: postId)),
          if (date != null)
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 2),
              child: Text(DateFormat.yMMMMd(l10n.localeName).format(date), style: TextStyle(fontSize: 12, color: context.colors.muted)),
            ),
          const Divider(height: 16),
          CommentComposer(postId: postId, draft: draft, compact: true),
        ],
      ),
    );
  }
}
