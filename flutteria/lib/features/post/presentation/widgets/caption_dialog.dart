import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/interaction_providers.dart';
import 'guarded_action.dart';

/// Modifier la légende de son post (POST-08 : la légende seulement, 2200 max).
Future<void> editCaption(BuildContext context, PostActions actions, Post post) async {
  final l10n = context.l10n;
  final caption = await showDialog<String>(
    context: context,
    builder: (_) => _CaptionDialog(initial: post.caption),
  );
  if (caption == null || caption.trim() == post.caption || !context.mounted) return;
  final done = await guarded(context, () async {
    await actions.updateCaption(post.id, caption);
    return true;
  });
  if (done == true && context.mounted) showInfoSnackBar(context, l10n.postCaptionUpdated);
}

class _CaptionDialog extends StatefulWidget {
  const _CaptionDialog({required this.initial});

  final String initial;

  @override
  State<_CaptionDialog> createState() => _CaptionDialogState();
}

class _CaptionDialogState extends State<_CaptionDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.postMenuEditCaption),
      content: TextField(
        controller: _text,
        autofocus: true,
        maxLength: 2200,
        minLines: 2,
        maxLines: 6,
        decoration: InputDecoration(hintText: l10n.postCaptionHint),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        FilledButton(onPressed: () => Navigator.of(context).pop(_text.text), child: Text(l10n.commonSave)),
      ],
    );
  }
}
