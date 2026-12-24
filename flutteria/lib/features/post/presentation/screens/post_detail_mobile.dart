import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/pending_sync_badge.dart';
import '../../../../data/providers.dart';
import '../providers/post_providers.dart';
import '../widgets/comment_composer.dart';
import '../widgets/comments_list.dart';
import '../widgets/comments_sheet.dart';
import '../widgets/post_card.dart';
import '../widgets/post_menu_sheet.dart';

/// Page Post sur mobile (maquette `pages.post`) : en-tête « PUBLICATION /
/// nom du spot », la carte du post, les commentaires et le champ d'ajout.
class PostDetailMobile extends StatefulWidget {
  const PostDetailMobile({super.key, required this.postId, this.focusComments = false});

  final String postId;
  final bool focusComments;

  @override
  State<PostDetailMobile> createState() => _PostDetailMobileState();
}

class _PostDetailMobileState extends State<PostDetailMobile> {
  final _draft = CommentDraft();
  final _commentsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Bouton 💬 du fil : on descend jusqu'aux commentaires (après la transition Hero).
    if (widget.focusComments) {
      Future.delayed(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        _scrollToComments();
      });
    }
  }

  void _scrollToComments() {
    final target = _commentsKey.currentContext;
    if (target != null) Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 300));
    _draft.focus.requestFocus();
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final line = Divider(height: 1, color: context.colors.line);
    return Scaffold(
      appBar: _DetailAppBar(postId: widget.postId),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                PostCard(postId: widget.postId, detail: true, onComment: _scrollToComments),
                line,
                Padding(
                  key: _commentsKey,
                  padding: const EdgeInsets.only(top: 12),
                  child: CommentsTitle(postId: widget.postId, center: false),
                ),
                CommentsList(postId: widget.postId, onReply: _draft.reply),
                const SizedBox(height: 16),
              ],
            ),
          ),
          line,
          SafeArea(top: false, child: CommentComposer(postId: widget.postId, draft: _draft)),
        ],
      ),
    );
  }
}

class _DetailAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const _DetailAppBar({required this.postId});

  final String postId;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spotId = ref.watch(postByIdProvider(postId).select((p) => p?.spotId));
    final hidden = ref.watch(postByIdProvider(postId).select((p) => p?.hidden ?? false));
    final title = ref.watch(spotsByIdProvider.select((m) => m[spotId]?.title)) ?? '';
    final colors = context.colors;
    return AppBar(
      backgroundColor: colors.bg,
      centerTitle: true,
      shape: Border(bottom: BorderSide(color: colors.line)),
      title: Column(
        children: [
          Text(context.l10n.postTitle.toUpperCase(), style: TextStyle(fontSize: 11, letterSpacing: 0.8, color: colors.muted)),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ],
      ),
      actions: [
        if (hidden)
          Tooltip(message: context.l10n.coreHiddenByModeration, child: Icon(Icons.visibility_off_outlined, color: colors.muted)),
        if (ref.watch(postByIdProvider(postId).select((p) => p?.pendingSync ?? false))) const PendingSyncBadge(compact: true),
        IconButton(
          tooltip: context.l10n.feedMoreOptions,
          icon: const Icon(Icons.more_horiz),
          onPressed: () => openPostMenu(context, postId, onDetail: true),
        ),
      ],
    );
  }
}
