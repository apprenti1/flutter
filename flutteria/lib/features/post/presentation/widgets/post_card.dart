import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/category_chip.dart';
import '../../../../core/widgets/media_carousel.dart';
import '../../../../data/providers.dart';
import '../providers/post_providers.dart';
import 'caption_text.dart';
import 'comment_composer.dart';
import 'guarded_action.dart';
import 'lightbox.dart';
import 'post_action_buttons.dart';
import 'post_header.dart';
import 'post_media.dart';
import 'post_navigation.dart';
import 'post_texts.dart';
import 'share_sheet.dart';

/// Carte d'un post (accueil et page Post), FEED-10.
///
/// Elle ne lit que l'id du spot : un J'aime, une note ou un nouveau
/// commentaire ne reconstruisent que leur propre widget (FEED-04).
/// Le seul état local est la page du carrousel, partagée avec les points.
class PostCard extends ConsumerStatefulWidget {
  const PostCard({super.key, required this.postId, this.detail = false, this.onComment});

  final String postId;

  /// Page Post : tap sur une photo = plein écran, pas de menu dans la carte.
  final bool detail;

  /// Bouton « commenter » (page Post : donne le focus au champ).
  final VoidCallback? onComment;

  @override
  ConsumerState<PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<PostCard> {
  final _page = ValueNotifier(0);

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _onTapMedia(int index) {
    if (widget.detail) {
      openLightbox(context, widget.postId, index);
    } else {
      context.openPost(widget.postId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.postId;
    final spotId = ref.watch(postByIdProvider(id).select((p) => p?.spotId));
    if (spotId == null) return const SizedBox.shrink();
    final desktop = context.isDesktop;
    final media = PostMedia(postId: id, page: _page, heroTag: postHeroTag(id), onTapMedia: _onTapMedia);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PostHeader(postId: id, showMenu: !widget.detail, showTime: desktop),
          AspectRatio(
            aspectRatio: 4 / 5,
            child: desktop
                ? DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(border: Border.all(color: context.colors.line), borderRadius: BorderRadius.circular(4)),
                    child: ClipRRect(borderRadius: BorderRadius.circular(4), child: media),
                  )
                : media,
          ),
          _ActionsRow(postId: id, spotId: spotId, page: _page, onComment: widget.onComment),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: desktop ? 0 : 14),
            child: _CardBody(postId: id, spotId: spotId, desktop: desktop, detail: widget.detail, onComment: widget.onComment),
          ),
        ],
      ),
    );
  }
}

/// ♥ · 💬 · ✈ · points du carrousel · signet.
class _ActionsRow extends ConsumerWidget {
  const _ActionsRow({required this.postId, required this.spotId, required this.page, this.onComment});

  final String postId;
  final String spotId;
  final ValueNotifier<int> page;
  final VoidCallback? onComment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(postMediaProvider(postId).select((m) => m.items.length));
    final l10n = context.l10n;
    return SizedBox(
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            children: [
              const SizedBox(width: 4),
              LikeButton(postId: postId),
              PlainActionButton(
                icon: Icons.chat_bubble_outline,
                mirror: true,
                tooltip: l10n.commonComment,
                onTap: onComment ?? () => openPostComments(context, postId),
              ),
              PlainActionButton(
                icon: Icons.send_outlined,
                tooltip: l10n.commonShare,
                onTap: () => openShareSheet(context, postId: postId),
              ),
              const Spacer(),
              BookmarkButton(spotId: spotId),
              const SizedBox(width: 4),
            ],
          ),
          ValueListenableBuilder(
            valueListenable: page,
            builder: (context, index, _) => CarouselDots(count: count, index: index),
          ),
        ],
      ),
    );
  }
}

/// Compteur, note rapide, légende, spot, commentaires et date.
class _CardBody extends ConsumerWidget {
  const _CardBody({required this.postId, required this.spotId, required this.desktop, required this.detail, this.onComment});

  final String postId;
  final String spotId;
  final bool desktop;
  final bool detail;
  final VoidCallback? onComment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(spotsByIdProvider.select((m) => m[spotId]?.category));
    const gap = SizedBox(height: 5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LikeCountText(postId: postId, onTap: detail ? null : () => context.openPost(postId)),
        gap,
        QuickRateRow(spotId: spotId),
        gap,
        CaptionText(postId: postId),
        if (!desktop) ...[
          gap,
          SpotLink(spotId: spotId, trailing: category == null ? null : categoryLabel(context.l10n, category)),
        ],
        gap,
        CommentsLink(postId: postId, onTap: onComment ?? () => openPostComments(context, postId)),
        if (!desktop) ...[gap, PostTimeAgo(postId: postId)],
        if (desktop && !detail) CommentComposer(postId: postId, compact: true),
      ],
    );
  }
}
