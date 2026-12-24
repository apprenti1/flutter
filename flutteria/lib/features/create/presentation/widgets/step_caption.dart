import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/offline/offline_providers.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../data/providers.dart';
import '../../../../domain/usecases/usecases.dart';
import '../create_actions.dart';
import '../providers/create_providers.dart';
import 'media_preview.dart';
import 'new_spot_form.dart';
import 'step_spot.dart';

/// Étape 4 : légende (≤ 2200, compteur en direct), aperçu des #hashtags et
/// @mentions, récapitulatif, puis « Publier ».
class StepCaption extends ConsumerWidget {
  const StepCaption({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const OfflineNote(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: const SizedBox(width: 80, height: 100, child: FirstMediaPreview(fit: BoxFit.cover)),
            ),
            const SizedBox(width: 12),
            const Expanded(child: CaptionField()),
          ],
        ),
        const _TagsPreview(),
        const SizedBox(height: 16),
        const _Summary(),
        const SizedBox(height: 16),
        const _PublishButton(),
      ],
    );
  }
}

/// Champ de légende avec compteur « n/2 200 » et erreur au-delà.
class CaptionField extends ConsumerWidget {
  const CaptionField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final caption = ref.watch(createPostProvider.select((s) => s.caption));
    final l10n = context.l10n;
    final fmt = NumberFormat.decimalPattern(context.languageCode);
    final n = textLength(caption);
    final tooLong = captionTooLong(caption);
    final like = context.colors.like;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(l10n.createCaption, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const Spacer(),
            Text(
              '${fmt.format(n)}/${fmt.format(maxCaption)}',
              key: const Key('create-caption-counter'),
              style: TextStyle(fontSize: 12.5, color: tooLong ? like : context.colors.muted),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          key: const Key('create-caption'),
          initialValue: caption,
          minLines: 5,
          maxLines: 8,
          onChanged: ref.read(createPostProvider.notifier).setCaption,
          decoration: InputDecoration(
            hintText: l10n.createCaptionPlaceholder,
            enabledBorder: tooLong
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: like),
                  )
                : null,
          ),
        ),
        FieldErrorText(tooLong ? l10n.createCaptionMax : null),
      ],
    );
  }
}

/// Aperçu des #hashtags et @mentions reconnus dans la légende.
class _TagsPreview extends ConsumerWidget {
  const _TagsPreview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final caption = ref.watch(createPostProvider.select((s) => s.caption));
    final words = [for (final h in extractHashtags(caption)) '#$h', for (final m in extractMentions(caption)) '@$m'];
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.createCaptionHint, style: TextStyle(fontSize: 12, color: colors.muted)),
          if (words.isNotEmpty) const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final w in words)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    w,
                    style: TextStyle(color: colors.primary, fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Récapitulatif : le spot (→ étape 3) et les médias (→ étape 1).
class _Summary extends ConsumerWidget {
  const _Summary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(createPostProvider);
    final spots = ref.watch(spotsByIdProvider);
    final notifier = ref.read(createPostProvider.notifier);
    final l10n = context.l10n;
    final colors = context.colors;
    final isNew = state.spotMode == SpotMode.newSpot;
    final spotTitle = isNew ? state.newSpot.title.trim() : (spots[state.selectedSpotId]?.title ?? '');
    final photos = state.media.where((m) => !m.isVideo).length;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _SummaryRow(
            icon: Icons.location_on_outlined,
            label: isNew ? l10n.createNewSpotLabel : l10n.createSelectedSpot,
            value: spotTitle,
            onTap: () => notifier.goTo(3),
          ),
          Divider(height: 1, color: colors.line),
          _SummaryRow(
            icon: Icons.photo_library_outlined,
            label: l10n.createStepMedia,
            value: l10n.createMediaSummary(photos, state.media.length - photos),
            onTap: () => notifier.goTo(1),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.icon, required this.label, required this.value, required this.onTap});

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: colors.primary),
      title: Text(label, style: TextStyle(fontSize: 12, color: colors.muted)),
      subtitle: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: colors.fg),
      ),
      trailing: Icon(Icons.chevron_right, color: colors.muted),
    );
  }
}

/// Grand bouton « Publier » (ou « Publier hors ligne ») + message d'état.
class _PublishButton extends ConsumerWidget {
  const _PublishButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final valid = ref.watch(canLeaveStepProvider);
    final busy = ref.watch(createPostProvider.select((s) => s.publish is PublishInProgress));
    final online = ref.watch(isOnlineProvider);
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      children: [
        FilledButton.icon(
          key: const Key('create-publish'),
          onPressed: valid && !busy ? () => publish(context, ref) : null,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: busy
                ? SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: colors.onPrimary),
                  )
                : Icon(online ? Icons.send : Icons.cloud_off_outlined, size: 18),
          ),
          label: Text(busy ? l10n.createPublishing : (online ? l10n.commonPublish : l10n.createPublishOffline)),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 8),
        Text(valid ? l10n.createReady : l10n.createCaptionMax, style: TextStyle(fontSize: 12.5, color: colors.muted)),
      ],
    );
  }
}
