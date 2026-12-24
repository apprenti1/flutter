import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/adaptive_sheet.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../domain/usecases/format.dart';
import '../providers/post_providers.dart';
import 'comment_composer.dart';
import 'comments_list.dart';

/// Feuille des commentaires (Immersif) : liste en temps réel + champ d'ajout.
Future<void> openCommentsSheet(BuildContext context, String postId) =>
    showAdaptiveSheet<void>(context, builder: (_) => CommentsSheet(postId: postId));

class CommentsSheet extends StatefulWidget {
  const CommentsSheet({super.key, required this.postId});

  final String postId;

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final _draft = CommentDraft();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CommentsTitle(postId: widget.postId),
        Divider(height: 1, color: context.colors.line),
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 160),
            child: CommentsList(postId: widget.postId, onReply: _draft.reply, scrollable: true),
          ),
        ),
        Divider(height: 1, color: context.colors.line),
        SafeArea(top: false, child: CommentComposer(postId: widget.postId, draft: _draft)),
      ],
    );
  }
}

/// « Commentaires (3) », mis à jour en direct.
class CommentsTitle extends ConsumerWidget {
  const CommentsTitle({super.key, required this.postId, this.center = true});

  final String postId;
  final bool center;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(postByIdProvider(postId).select((p) => p?.commentCount ?? 0));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Text(
        context.l10n.postCommentsTitle(formatCount(n, context.languageCode)),
        textAlign: center ? TextAlign.center : TextAlign.start,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }
}
