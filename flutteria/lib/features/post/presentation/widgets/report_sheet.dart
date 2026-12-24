import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/adaptive_sheet.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/interaction_providers.dart';
import 'guarded_action.dart';

/// Feuille « Signaler » (MOD-08) pour un post, un commentaire, un spot ou
/// un utilisateur. Utilisable par les autres zones :
/// `openReportSheet(context, type: ReportTargetType.spot, targetId: spot.id)`.
Future<void> openReportSheet(
  BuildContext context, {
  required ReportTargetType type,
  required String targetId,
  String? postId,
}) => showAdaptiveSheet<void>(
  context,
  builder: (_) => ReportSheet(type: type, targetId: targetId, postId: postId),
);

/// Motifs proposés : « Doublon » seulement pour un spot (maquette).
List<ReportReason> reasonsFor(ReportTargetType type) => [
  for (final r in ReportReason.values)
    if (r != ReportReason.duplicate || type == ReportTargetType.spot) r,
];

String reportReasonLabel(AppLocalizations l10n, ReportReason r) => switch (r) {
  ReportReason.spam => l10n.feedReportReasonSpam,
  ReportReason.inappropriate => l10n.feedReportReasonInappropriate,
  ReportReason.wrongInfo => l10n.feedReportReasonWrongInfo,
  ReportReason.duplicate => l10n.feedReportReasonDuplicate,
  ReportReason.other => l10n.feedReportReasonOther,
};

String _title(AppLocalizations l10n, ReportTargetType type) => switch (type) {
  ReportTargetType.post => l10n.feedReportTitlePost,
  ReportTargetType.comment => l10n.feedReportTitleComment,
  ReportTargetType.spot => l10n.feedReportTitleSpot,
  ReportTargetType.user => l10n.feedReportTitleUser,
};

class ReportSheet extends ConsumerStatefulWidget {
  const ReportSheet({super.key, required this.type, required this.targetId, this.postId});

  final ReportTargetType type;
  final String targetId;
  final String? postId;

  @override
  ConsumerState<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<ReportSheet> {
  final _reason = ValueNotifier<ReportReason?>(null);
  final _details = TextEditingController();
  final _sending = ValueNotifier(false);

  @override
  void dispose() {
    _reason.dispose();
    _details.dispose();
    _sending.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final reason = _reason.value;
    if (reason == null) return;
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    _sending.value = true;
    final draft = ReportDraft(
      targetType: widget.type,
      targetId: widget.targetId,
      postId: widget.postId,
      reason: reason,
      details: _details.text.trim(),
    );
    final result = await guarded(context, () => ref.read(postActionsProvider).report(draft));
    if (!mounted) return;
    _sending.value = false;
    if (result == null) return;
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(result.autoHidden ? l10n.feedReportAutoHidden : l10n.feedReportSent)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_title(l10n, widget.type), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(l10n.feedReportHint, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: colors.muted)),
          const SizedBox(height: 12),
          _ReasonList(type: widget.type, selected: _reason),
          const SizedBox(height: 12),
          Text(l10n.feedReportDetails, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextField(
            controller: _details,
            maxLength: 500,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(hintText: l10n.feedReportDetailsHint, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          ListenableBuilder(
            listenable: Listenable.merge([_reason, _sending]),
            builder: (context, _) => FilledButton(
              style: FilledButton.styleFrom(backgroundColor: colors.like, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(48)),
              onPressed: _reason.value == null || _sending.value ? null : _send,
              child: Text(l10n.feedReportSend),
            ),
          ),
        ],
      ),
    );
  }
}

/// Liste des motifs façon boutons radio dans un cadre arrondi.
class _ReasonList extends StatelessWidget {
  const _ReasonList({required this.type, required this.selected});

  final ReportTargetType type;
  final ValueNotifier<ReportReason?> selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(border: Border.all(color: colors.line), borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: ValueListenableBuilder(
        valueListenable: selected,
        builder: (context, current, _) => RadioGroup<ReportReason>(
          groupValue: current,
          onChanged: (r) => selected.value = r,
          child: Column(
            children: [
              for (final r in reasonsFor(type)) ...[
                if (r != reasonsFor(type).first) Divider(height: 1, color: colors.line),
                RadioListTile<ReportReason>(
                  value: r,
                  controlAffinity: ListTileControlAffinity.trailing,
                  title: Text(reportReasonLabel(context.l10n, r)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

