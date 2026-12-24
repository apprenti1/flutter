import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../create_actions.dart';
import '../providers/create_providers.dart';

/// Libellé d'une étape (1 à 4).
String stepLabel(BuildContext context, int step) {
  final l10n = context.l10n;
  return switch (step) {
    1 => l10n.createStepMedia,
    2 => l10n.createStepAnnotate,
    3 => l10n.createStepSpot,
    _ => l10n.createStepCaption,
  };
}

/// En-tête : croix ou retour, « Nouveau post · Étape n/4 », Suivant ou Publier.
class CreateHeader extends ConsumerWidget {
  const CreateHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(createPostProvider.select((s) => s.step));
    final l10n = context.l10n;
    final colors = context.colors;
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.line)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: step == 1 ? l10n.commonCancel : l10n.commonBack,
            icon: Icon(step == 1 ? Icons.close : Icons.arrow_back_ios_new, size: step == 1 ? 26 : 22),
            onPressed: () => closeOrBack(context, ref),
          ),
          Expanded(child: _HeaderTitle(step: step)),
          SizedBox(width: 96, child: _HeaderAction(step: step)),
        ],
      ),
    );
  }
}

class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle({required this.step});
  final int step;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(l10n.createTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        Text(
          '${l10n.createStepOf(step)} · ${stepLabel(context, step)}',
          style: TextStyle(fontSize: 11.5, color: context.colors.muted),
        ),
      ],
    );
  }
}

/// « Suivant » (étapes 1 à 3) ou « Publier » (étape 4), grisé si l'étape
/// n'est pas valide. Seul ce bouton se reconstruit à chaque frappe.
class _HeaderAction extends ConsumerWidget {
  const _HeaderAction({required this.step});
  final int step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final valid = ref.watch(canLeaveStepProvider);
    final busy = ref.watch(createPostProvider.select((s) => s.publish is PublishInProgress));
    final l10n = context.l10n;
    final isLast = step == 4;
    // Étape 3 : on laisse cliquer pour afficher toutes les erreurs du formulaire.
    final enabled = !busy && (valid || step == 3);
    return TextButton(
      onPressed: enabled ? () => isLast ? publish(context, ref) : goNext(ref) : null,
      child: Text(
        isLast ? l10n.commonPublish : l10n.commonNext,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: context.colors.primary.withValues(alpha: valid && !busy ? 1 : 0.35),
        ),
      ),
    );
  }
}

/// Barre de progression en 4 segments (animée quand l'étape change).
class StepProgress extends ConsumerWidget {
  const StepProgress({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(createPostProvider.select((s) => s.step));
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          for (var i = 1; i <= 4; i++) ...[
            if (i > 1) const SizedBox(width: 4),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 3,
                decoration: BoxDecoration(
                  color: i <= step ? colors.primary : colors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
