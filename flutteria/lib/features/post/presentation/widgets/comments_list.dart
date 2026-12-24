import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/utils/time_ago.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/permissions.dart';
import '../providers/interaction_providers.dart';
import '../providers/post_providers.dart';
import 'guarded_action.dart';
import 'report_sheet.dart';

/// Commentaires d'un post en temps réel (COM-06), avec les trois états
/// explicites (FEED-05). [scrollable] : liste défilante (feuille) ou
/// colonne simple (page Post, déjà dans un défilement).
class CommentsList extends ConsumerWidget {
  const CommentsList({super.key, required this.postId, required this.onReply, this.scrollable = false});

  final String postId;
  final ValueChanged<String> onReply;
  final bool scrollable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comments = ref.watch(commentsProvider(postId));
    return comments.when(
      loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
      error: (error, _) => ErrorView(error: error, onRetry: () => ref.invalidate(commentsProvider(postId))),
      data: (list) {
        if (list.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(context.l10n.commentNone, textAlign: TextAlign.center, style: TextStyle(color: context.colors.muted)),
          );
        }
        final tiles = [for (final c in list) CommentTile(key: ValueKey(c.id), comment: c, onReply: onReply)];
        if (!scrollable) return Column(children: tiles);
        return ListView(shrinkWrap: true, padding: const EdgeInsets.symmetric(vertical: 8), children: tiles);
      },
    );
  }
}

/// Un commentaire : avatar, pseudo, heure, texte ; Répondre, Signaler
/// (pas le sien) et Supprimer (auteur du commentaire, du post ou modérateur, COM-11).
class CommentTile extends ConsumerWidget {
  const CommentTile({super.key, required this.comment, required this.onReply});

  final Comment comment;
  final ValueChanged<String> onReply;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(context, title: l10n.commentDeleteTitle, confirmLabel: l10n.commentDelete, destructive: true);
    if (!ok || !context.mounted) return;
    final done = await guarded(context, () async {
      await ref.read(postActionsProvider).deleteComment(comment.postId, comment.id);
      return true;
    });
    if (done == true && context.mounted) showInfoSnackBar(context, l10n.commentDeleted);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final author = ref.watch(usersByIdProvider.select((m) => m[comment.authorId]));
    final me = ref.watch(currentUserProvider).value;
    final postAuthorId = ref.watch(postByIdProvider(comment.postId).select((p) => p?.authorId)) ?? '';
    final handle = author?.label ?? comment.authorName;
    final canDelete = canDeleteComment(me, commentAuthorId: comment.authorId, postAuthorId: postAuthorId);
    final link = TextStyle(fontSize: 12, color: colors.muted, fontWeight: FontWeight.w600);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppAvatar(url: author?.avatarUrl ?? comment.authorAvatarUrl, size: 34, onTap: () => context.openUser(comment.authorId)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(TextSpan(children: [
                  TextSpan(text: handle, style: const TextStyle(fontWeight: FontWeight.w600)),
                  TextSpan(text: '  ${timeAgo(l10n, comment.createdAt)}', style: TextStyle(fontSize: 12, color: colors.muted)),
                ])),
                const SizedBox(height: 2),
                Text(comment.text),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 16,
                  children: [
                    GestureDetector(onTap: () => onReply(handle), child: Text(l10n.commentReply, style: link)),
                    if (me?.uid != comment.authorId)
                      GestureDetector(
                        onTap: () => openReportSheet(context, type: ReportTargetType.comment, targetId: comment.id, postId: comment.postId),
                        child: Text(l10n.commonReport, style: link),
                      ),
                    if (canDelete)
                      GestureDetector(onTap: () => _delete(context, ref), child: Text(l10n.commentDelete, style: link)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
