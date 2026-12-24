import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../providers/create_providers.dart';
import 'new_spot_form.dart';

/// Tags du nouveau spot : puces supprimables + champ. Entrée, espace ou
/// virgule ajoute le tag (normalisé : minuscules, sans #, 30 caractères).
///
/// Petit StatefulWidget : il possède seulement le `TextEditingController`
/// (vidé après chaque ajout) ; les tags eux-mêmes sont dans le Notifier.
class TagInput extends ConsumerStatefulWidget {
  const TagInput({super.key});

  @override
  ConsumerState<TagInput> createState() => _TagInputState();
}

class _TagInputState extends ConsumerState<TagInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    // Un séparateur tapé : on ajoute ce qui précède.
    if (text.contains(RegExp(r'[\s,]'))) {
      final notifier = ref.read(createPostProvider.notifier);
      for (final part in text.split(RegExp(r'[\s,]+'))) {
        notifier.addTag(part);
      }
      _controller.clear();
    }
  }

  void _submit(String text) {
    ref.read(createPostProvider.notifier).addTag(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final tags = ref.watch(createPostProvider.select((s) => s.newSpot.tags));
    final issue = ref.watch(createPostProvider.select((s) => s.newSpot.tagIssue));
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(text: l10n.createFieldTags, counter: '${tags.length}/$maxTags'),
        const SizedBox(height: 6),
        if (tags.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Wrap(spacing: 6, runSpacing: 6, children: [for (final tag in tags) _TagChip(tag: tag)]),
          ),
        TextField(
          key: const Key('create-tag-input'),
          controller: _controller,
          onChanged: _onChanged,
          onSubmitted: _submit,
          enabled: tags.length < maxTags,
          autocorrect: false,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(hintText: l10n.createTagsPlaceholder, prefixText: '#'),
        ),
        const SizedBox(height: 4),
        Text(l10n.createTagsHint, style: TextStyle(fontSize: 12, color: colors.muted)),
        FieldErrorText(switch (issue) {
          TagIssue.duplicate => l10n.createTagDuplicate,
          TagIssue.tooMany => l10n.createTagsMax,
          null => null,
        }),
      ],
    );
  }
}

class _TagChip extends ConsumerWidget {
  const _TagChip({required this.tag});
  final String tag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primary = context.colors.primary;
    return InputChip(
      label: Text('#$tag'),
      labelStyle: TextStyle(color: primary, fontWeight: FontWeight.w600, fontSize: 13),
      backgroundColor: primary.withValues(alpha: 0.1),
      side: BorderSide.none,
      shape: const StadiumBorder(),
      deleteIconColor: primary,
      deleteButtonTooltipMessage: context.l10n.createRemoveTag(tag),
      onDeleted: () => ref.read(createPostProvider.notifier).removeTag(tag),
    );
  }
}
