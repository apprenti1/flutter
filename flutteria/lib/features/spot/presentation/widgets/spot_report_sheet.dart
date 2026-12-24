import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/adaptive_sheet.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';

/// Ouvre la feuille « Signaler ce spot » (bottom sheet mobile, dialogue desktop).
Future<void> showSpotReportSheet(BuildContext context, String spotId) => showAdaptiveSheet<void>(
  context,
  title: context.l10n.spotReportTitle,
  builder: (_) => SpotReportForm(spotId: spotId),
);

/// Envoi d'un signalement : `AsyncValue` explicite (null → loading → data/error).
class SpotReportSubmitter extends AsyncNotifier<ReportResult?> {
  @override
  Future<ReportResult?> build() async => null;

  Future<void> send(ReportDraft draft) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(reportRepositoryProvider).report(draft));
  }
}

final spotReportSubmitterProvider =
    AsyncNotifierProvider.autoDispose<SpotReportSubmitter, ReportResult?>(SpotReportSubmitter.new);

String reportReasonLabel(AppLocalizations l10n, ReportReason reason) => switch (reason) {
  ReportReason.spam => l10n.spotReportSpam,
  ReportReason.inappropriate => l10n.coreReportReasonInappropriate,
  ReportReason.wrongInfo => l10n.coreReportReasonWrongInfo,
  ReportReason.duplicate => l10n.spotReportDuplicate,
  ReportReason.other => l10n.coreReportReasonOther,
};

/// Formulaire : un motif obligatoire (5 choix, « Doublon » compris pour un
/// spot), des détails facultatifs (500 caractères), puis l'envoi.
class SpotReportForm extends ConsumerStatefulWidget {
  const SpotReportForm({super.key, required this.spotId});

  final String spotId;

  @override
  ConsumerState<SpotReportForm> createState() => _SpotReportFormState();
}

class _SpotReportFormState extends ConsumerState<SpotReportForm> {
  // État local du formulaire (motif choisi, texte) : il ne concerne que ce widget.
  ReportReason? _reason;
  final _details = TextEditingController();

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  void _send() {
    final reason = _reason;
    if (reason == null) return;
    ref.read(spotReportSubmitterProvider.notifier).send(ReportDraft(
      targetType: ReportTargetType.spot,
      targetId: widget.spotId,
      reason: reason,
      details: _details.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final sending = ref.watch(spotReportSubmitterProvider).isLoading;
    ref.listen(spotReportSubmitterProvider, (_, next) {
      if (next.hasError) showErrorSnackBar(context, next.error!);
      if (next.value != null) {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop();
        messenger.showSnackBar(SnackBar(content: Text(l10n.spotReportedToast)));
      }
    });
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      children: [
        Text(l10n.spotReportQuestion, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        _ReasonList(selected: _reason, onSelected: (r) => setState(() => _reason = r)),
        const SizedBox(height: 14),
        Text(l10n.spotReportDetails, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: _details,
          maxLength: 500,
          maxLines: 3,
          decoration: InputDecoration(hintText: l10n.spotReportDetailsHint),
        ),
        const SizedBox(height: 8),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: colors.like, minimumSize: const Size.fromHeight(48)),
          onPressed: _reason == null || sending ? null : _send,
          child: sending
              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l10n.spotReportSend),
        ),
      ],
    );
  }
}

class _ReasonList extends StatelessWidget {
  const _ReasonList({required this.selected, required this.onSelected});

  final ReportReason? selected;
  final ValueChanged<ReportReason> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(border: Border.all(color: colors.line), borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: RadioGroup<ReportReason>(
        groupValue: selected,
        onChanged: (r) => r == null ? null : onSelected(r),
        child: Column(
          children: [
            for (final r in ReportReason.values) ...[
              if (r != ReportReason.values.first) Divider(height: 1, color: colors.line),
              RadioListTile<ReportReason>(
                value: r,
                controlAffinity: ListTileControlAffinity.trailing,
                title: Text(reportReasonLabel(context.l10n, r), style: const TextStyle(fontSize: 14.5)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
