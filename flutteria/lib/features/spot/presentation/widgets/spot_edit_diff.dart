import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/spot_edit_controller.dart';

/// Libellé traduit d'un champ du diff.
String spotFieldLabel(AppLocalizations l10n, SpotField field) => switch (field) {
  SpotField.title => l10n.suggestionFieldTitle,
  SpotField.category => l10n.suggestionFieldCategory,
  SpotField.address => l10n.suggestionFieldAddress,
  SpotField.location => l10n.suggestionFieldLocation,
  SpotField.tags => l10n.suggestionFieldTags,
  SpotField.description => l10n.suggestionFieldDescription,
};

/// Valeur lisible d'un champ (catégorie traduite, tags en #, coordonnées).
String spotFieldValue(AppLocalizations l10n, Object value) => switch (value) {
  final Category c => categoryLabel(l10n, c),
  final GeoPosition p => '${p.lat.toStringAsFixed(5)}, ${p.lng.toStringAsFixed(5)}',
  final List<String> tags => tags.isEmpty ? '—' : tags.map((t) => '#$t').join(' '),
  final String s => s.isEmpty ? '—' : s,
  _ => value.toString(),
};

/// Diff champ par champ : avant (barré) → après, ou « Aucune modification ».
/// Il apparaît en fondu dès qu'un champ change (AnimatedSwitcher).
class SpotEditDiff extends ConsumerWidget {
  const SpotEditDiff({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final changes = spotChanges(spot, ref.watch(spotEditControllerProvider(spot)));
    final Widget child = changes.isEmpty
        ? Padding(
            key: const ValueKey('no-change'),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l10n.suggestionNoChange, textAlign: TextAlign.center,
                style: TextStyle(color: colors.muted, fontSize: 12.5)),
          )
        : Container(
            key: const ValueKey('diff'),
            width: double.infinity,
            decoration: BoxDecoration(border: Border.all(color: colors.line), borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                  child: Row(children: [
                    Icon(Icons.compare_arrows, size: 16, color: colors.primary),
                    const SizedBox(width: 6),
                    Text(l10n.suggestionDiffTitle(changes.length),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  ]),
                ),
                for (final c in changes) _DiffRow(change: c),
              ],
            ),
          );
    return AnimatedSwitcher(duration: const Duration(milliseconds: 200), child: child);
  }
}

class _DiffRow extends StatelessWidget {
  const _DiffRow({required this.change});

  final SpotFieldChange change;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.line))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(spotFieldLabel(l10n, change.field).toUpperCase(),
              style: TextStyle(fontSize: 11, color: colors.muted, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
          Text(spotFieldValue(l10n, change.from),
              style: TextStyle(color: colors.muted, decoration: TextDecoration.lineThrough, fontSize: 13)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.arrow_forward, size: 14, color: colors.primary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(spotFieldValue(l10n, change.to),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bouton d'envoi : actif seulement si au moins un champ change et que tout
/// est valide (raison comprise pour une proposition), avec un indice dessous.
class SpotEditSubmitButton extends ConsumerWidget {
  const SpotEditSubmitButton({super.key, required this.spot, required this.canEdit, this.compact = false});

  final Spot spot;
  final bool canEdit;

  /// Desktop : petit bouton « Enregistrer » dans l'en-tête de la modale.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = ref.watch(spotEditControllerProvider(spot));
    final sending = ref.watch(spotEditSubmitterProvider).isLoading;
    final changes = spotChanges(spot, draft);
    final valid = changes.isNotEmpty && validateDraft(draft, isProposal: !canEdit).isValid;
    void submit() => ref.read(spotEditSubmitterProvider.notifier).submit(spot, draft, canEdit: canEdit);
    final label = canEdit ? (compact ? l10n.commonSave : l10n.suggestionSave) : l10n.suggestionSend;
    final button = FilledButton.icon(
      key: const ValueKey('edit-submit'),
      style: compact ? null : FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      onPressed: valid && !sending ? submit : null,
      icon: sending
          ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
          : Icon(canEdit ? Icons.check : Icons.send, size: 18),
      label: Text(label),
    );
    if (compact) return button;
    final hint = changes.isEmpty
        ? l10n.suggestionNoChangeHint
        : (valid ? (canEdit ? l10n.suggestionReadyDirect : l10n.suggestionReadyPropose) : l10n.suggestionFixErrors);
    return Column(
      children: [
        button,
        const SizedBox(height: 6),
        Text(hint, style: TextStyle(color: context.colors.muted, fontSize: 12.5)),
      ],
    );
  }
}
