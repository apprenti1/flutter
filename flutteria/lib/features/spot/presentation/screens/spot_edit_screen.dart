import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/spot_edit_controller.dart';
import '../widgets/spot_edit_diff.dart';
import '../widgets/spot_edit_form.dart';

/// Ouvre le formulaire de modification : page sur mobile, modale avec la
/// carte à droite sur desktop (maquettes `editSpot` et `renderSpotEdit`).
Future<void> openSpotEditor(BuildContext context, Spot spot, {required bool canEdit}) {
  if (context.isDesktop) {
    return showDialog<void>(
      context: context,
      builder: (_) => SpotEditDialog(spot: spot, canEdit: canEdit),
    );
  }
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => SpotEditPage(spot: spot, canEdit: canEdit)),
  );
}

/// Écoute l'envoi : succès → fermer + toast ; l'erreur s'affiche dans le formulaire.
void _listenSubmit(BuildContext context, WidgetRef ref) {
  final l10n = context.l10n;
  ref.listen(spotEditSubmitterProvider, (_, next) {
    final outcome = next.value;
    if (next.isLoading || outcome == null) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    final text = outcome == SpotEditOutcome.saved ? l10n.suggestionSavedToast : l10n.suggestionSentToast;
    messenger.showSnackBar(SnackBar(content: Text(text)));
  });
}

/// Le créateur du spot ou un modérateur ? (texte du bandeau)
bool _isAuthor(WidgetRef ref, Spot spot) => ref.watch(currentUidProvider) == spot.authorId;

/// Version mobile : une page avec tous les champs les uns sous les autres.
class SpotEditPage extends ConsumerWidget {
  const SpotEditPage({super.key, required this.spot, required this.canEdit});

  final Spot spot;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    _listenSubmit(context, ref);
    final l10n = context.l10n;
    final colors = context.colors;
    final error = ref.watch(spotEditSubmitterProvider).error;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        shape: Border(bottom: BorderSide(color: colors.line)),
        title: Column(
          children: [
            Text(spot.title.toUpperCase(), style: TextStyle(fontSize: 11, color: colors.muted, letterSpacing: 1)),
            Text(canEdit ? l10n.suggestionEditTitle : l10n.suggestionProposeTitle,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SpotEditIntro(canEdit: canEdit, isAuthor: _isAuthor(ref, spot)),
            const SizedBox(height: 16),
            EditTitleField(spot: spot),
            const SizedBox(height: 16),
            EditCategoryPicker(spot: spot),
            const SizedBox(height: 16),
            EditLocationPicker(spot: spot),
            const SizedBox(height: 8),
            EditTextFields(spot: spot),
            const SizedBox(height: 16),
            SpotEditDiff(spot: spot),
            if (!canEdit) ...[const SizedBox(height: 16), EditReasonField(spot: spot)],
            const SizedBox(height: 16),
            SpotEditSubmitButton(spot: spot, canEdit: canEdit),
            if (error != null) EditSubmitError(error: error),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

/// Version desktop : modale avec Annuler / titre / Enregistrer, le
/// formulaire à gauche et la carte à droite.
class SpotEditDialog extends ConsumerWidget {
  const SpotEditDialog({super.key, required this.spot, required this.canEdit});

  final Spot spot;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    _listenSubmit(context, ref);
    final colors = context.colors;
    final size = MediaQuery.sizeOf(context);
    final error = ref.watch(spotEditSubmitterProvider).error;
    return Dialog(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 980,
        height: size.height * 0.88,
        child: Column(
          children: [
            _DialogHeader(spot: spot, canEdit: canEdit),
            Divider(height: 1, color: colors.line),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 420,
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        SpotEditIntro(canEdit: canEdit, isAuthor: _isAuthor(ref, spot)),
                        const SizedBox(height: 16),
                        EditTitleField(spot: spot),
                        const SizedBox(height: 16),
                        EditCategoryPicker(spot: spot),
                        const SizedBox(height: 16),
                        EditTextFields(spot: spot),
                        const SizedBox(height: 16),
                        SpotEditDiff(spot: spot),
                        if (!canEdit) ...[const SizedBox(height: 16), EditReasonField(spot: spot)],
                        if (error != null) EditSubmitError(error: error),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: EditLocationPicker(spot: spot, height: size.height * 0.88 - 140),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({required this.spot, required this.canEdit});

  final Spot spot;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
          Expanded(
            child: Text(
              canEdit ? l10n.suggestionEditTitle : l10n.suggestionProposeTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
          ),
          SpotEditSubmitButton(spot: spot, canEdit: canEdit, compact: true),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}
