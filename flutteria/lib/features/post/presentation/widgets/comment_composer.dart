import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../data/providers.dart';
import '../providers/interaction_providers.dart';
import 'guarded_action.dart';

/// Texte et focus du champ de commentaire, partagés avec la liste
/// (« Répondre » préremplit `@pseudo `).
class CommentDraft {
  final text = TextEditingController();
  final focus = FocusNode();

  void reply(String handle) {
    text.text = '@$handle ';
    text.selection = TextSelection.collapsed(offset: text.text.length);
    focus.requestFocus();
  }

  void dispose() {
    text.dispose();
    focus.dispose();
  }
}

/// Champ « Ajouter un commentaire… » + Publier (COM-07) : désactivé si le
/// texte trimé est vide ou dépasse 500 caractères, vidé après l'envoi.
/// [compact] : version desktop sous la carte, sans avatar ni emojis.
class CommentComposer extends ConsumerStatefulWidget {
  const CommentComposer({super.key, required this.postId, this.draft, this.compact = false});

  final String postId;
  final CommentDraft? draft;
  final bool compact;

  @override
  ConsumerState<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends ConsumerState<CommentComposer> {
  CommentDraft? _own;
  CommentDraft get _draft => widget.draft ?? (_own ??= CommentDraft());
  final _sending = ValueNotifier(false);

  static const emojis = ['❤️', '🙌', '🔥', '👏', '😍', '😮'];

  @override
  void dispose() {
    _own?.dispose();
    _sending.dispose();
    super.dispose();
  }

  bool _valid(String text) {
    final t = text.trim();
    return t.isNotEmpty && t.length <= 500;
  }

  Future<void> _send() async {
    final text = _draft.text.text;
    if (!_valid(text) || _sending.value) return;
    _sending.value = true;
    final id = await guarded(context, () => ref.read(postActionsProvider).addComment(widget.postId, text));
    _sending.value = false;
    if (id != null) _draft.text.clear();
  }

  void _insertEmoji(String emoji) {
    final c = _draft.text;
    c.text = '${c.text}$emoji';
    c.selection = TextSelection.collapsed(offset: c.text.length);
  }

  @override
  Widget build(BuildContext context) {
    final field = _Field(draft: _draft, compact: widget.compact, onSubmit: _send);
    final button = ListenableBuilder(
      listenable: Listenable.merge([_draft.text, _sending]),
      builder: (context, _) => TextButton(
        onPressed: _valid(_draft.text.text) && !_sending.value ? _send : null,
        child: Text(context.l10n.commonPublish, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
    if (widget.compact) return Row(children: [Expanded(child: field), button]);
    final me = ref.watch(currentUserProvider).value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (final e in emojis)
              InkResponse(
                onTap: () => _insertEmoji(e),
                child: Padding(padding: const EdgeInsets.all(8), child: Text(e, style: const TextStyle(fontSize: 22))),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 4, 8),
          child: Row(
            children: [
              AppAvatar(url: me?.avatarUrl, size: 32),
              const SizedBox(width: 8),
              Expanded(child: field),
              button,
            ],
          ),
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.draft, required this.compact, required this.onSubmit});

  final CommentDraft draft;
  final bool compact;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: colors.line),
    );
    return TextField(
      controller: draft.text,
      focusNode: draft.focus,
      maxLength: 500,
      minLines: 1,
      maxLines: 4,
      textInputAction: TextInputAction.send,
      onSubmitted: (_) => onSubmit(),
      decoration: InputDecoration(
        hintText: context.l10n.commentAdd,
        counterText: '',
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: compact ? 0 : 16, vertical: 12),
        border: compact ? InputBorder.none : border,
        enabledBorder: compact ? InputBorder.none : border,
        focusedBorder: compact ? InputBorder.none : border.copyWith(borderSide: BorderSide(color: colors.muted)),
      ),
    );
  }
}
