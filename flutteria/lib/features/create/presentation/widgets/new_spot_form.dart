import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/create_providers.dart';
import 'location_block.dart';
import 'step_spot.dart';
import 'tag_input.dart';

/// Formulaire « Créer un nouveau spot », validé en temps réel : chaque champ
/// ne reconstruit que lui-même (providers + `select`).
class NewSpotFormView extends ConsumerWidget {
  const NewSpotFormView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const OfflineNote(),
        Row(
          children: [
            Icon(Icons.add_circle, color: context.colors.primary, size: 20),
            const SizedBox(width: 6),
            Expanded(
              child: Text(l10n.createNewSpot, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
            Flexible(
              child: TextButton(
                onPressed: ref.read(createPostProvider.notifier).cancelNewSpot,
                child: Text(l10n.createChooseExisting, textAlign: TextAlign.end),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const _TitleField(),
        const SizedBox(height: 16),
        const _CategoryPicker(),
        const SizedBox(height: 16),
        FieldLabel(text: l10n.createFieldPosition, required: true),
        const SizedBox(height: 6),
        const LocationBlock(),
        const DuplicateBlock(),
        const SizedBox(height: 16),
        const TagInput(),
        const SizedBox(height: 16),
        const _DescriptionField(),
        const SizedBox(height: 12),
        const _SpotHint(),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// Libellé d'un champ, « * » rouge si obligatoire, compteur à droite.
class FieldLabel extends StatelessWidget {
  const FieldLabel({super.key, required this.text, this.required = false, this.counter});

  final String text;
  final bool required;
  final String? counter;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        if (required)
          Text(
            ' *',
            style: TextStyle(color: colors.like, fontWeight: FontWeight.w600),
          ),
        const Spacer(),
        if (counter != null) Text(counter!, style: TextStyle(fontSize: 12.5, color: colors.muted)),
      ],
    );
  }
}

/// Ligne d'erreur rouge sous un champ (vide = rien).
class FieldErrorText extends StatelessWidget {
  const FieldErrorText(this.message, {super.key});
  final String? message;

  @override
  Widget build(BuildContext context) {
    final like = context.colors.like;
    return AnimatedSize(
      duration: const Duration(milliseconds: 150),
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(Icons.error, size: 14, color: like),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(message!, style: TextStyle(fontSize: 12.5, color: like)),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Nom du spot : 3 à 80 caractères, compteur et erreur en direct.
class _TitleField extends ConsumerWidget {
  const _TitleField();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = ref.watch(createPostProvider.select((s) => s.newSpot.title));
    final show = ref.watch(createPostProvider.select((s) => s.newSpot.titleTouched || s.triedNext));
    final issues = ref.watch(newSpotIssuesProvider);
    final l10n = context.l10n;
    String? error;
    if (show && issues.contains(NewSpotIssue.titleTooShort)) error = l10n.createErrorTitleMin;
    if (show && issues.contains(NewSpotIssue.titleTooLong)) error = l10n.createErrorTitleMax;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(text: l10n.createSpotName, required: true, counter: '${textLength(title.trim())}/$maxTitle'),
        const SizedBox(height: 6),
        TextFormField(
          key: const Key('create-spot-title'),
          initialValue: title,
          onChanged: ref.read(createPostProvider.notifier).setTitle,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: l10n.createTitlePlaceholder,
            enabledBorder: error == null
                ? null
                : OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: context.colors.like),
                  ),
          ),
        ),
        FieldErrorText(error),
      ],
    );
  }
}

/// Six catégories en grille de 3 (boutons radio).
class _CategoryPicker extends ConsumerWidget {
  const _CategoryPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(createPostProvider.select((s) => s.newSpot.category));
    final show = ref.watch(createPostProvider.select((s) => s.triedNext));
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(text: l10n.createFieldCategory, required: true),
        const SizedBox(height: 6),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.6,
          children: [
            for (final c in Category.values)
              _CategoryButton(
                category: c,
                selected: c == selected,
                onTap: () => ref.read(createPostProvider.notifier).setCategory(c),
              ),
          ],
        ),
        FieldErrorText(show && selected == null ? l10n.createErrorCategory : null),
      ],
    );
  }
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton({required this.category, required this.selected, required this.onTap});

  final Category category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = selected ? colors.onPrimary : colors.fg;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? colors.primary : colors.bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? colors.primary : colors.line),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(categoryIcon(category), size: 16, color: fg),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  categoryLabel(context.l10n, category),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Description facultative, 2000 caractères au plus.
class _DescriptionField extends ConsumerWidget {
  const _DescriptionField();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.watch(createPostProvider.select((s) => s.newSpot.description));
    final l10n = context.l10n;
    final fmt = NumberFormat.decimalPattern(context.languageCode);
    final tooLong = textLength(text) > maxDescription;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(
          text: l10n.createFieldDescription,
          counter: '${fmt.format(textLength(text))}/${fmt.format(maxDescription)}',
        ),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: text,
          minLines: 3,
          maxLines: 6,
          onChanged: ref.read(createPostProvider.notifier).setDescription,
          decoration: InputDecoration(hintText: l10n.createDescPlaceholder),
        ),
        FieldErrorText(tooLong ? l10n.createErrorDescMax : null),
      ],
    );
  }
}

/// « À compléter : nom, catégorie… » ou « Spot prêt ».
class _SpotHint extends ConsumerWidget {
  const _SpotHint();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issues = ref.watch(newSpotIssuesProvider);
    final l10n = context.l10n;
    final missing = <String>{
      for (final issue in issues)
        switch (issue) {
          NewSpotIssue.titleTooShort || NewSpotIssue.titleTooLong => l10n.createReqTitle,
          NewSpotIssue.category => l10n.createReqCategory,
          NewSpotIssue.location => l10n.createReqLocation,
          NewSpotIssue.descriptionTooLong => l10n.createReqDescription,
          NewSpotIssue.duplicate => l10n.createReqDuplicate,
        },
    };
    return Text(
      missing.isEmpty ? l10n.createSpotReady : l10n.createMissing(missing.join(', ')),
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 12.5, color: context.colors.muted),
    );
  }
}
