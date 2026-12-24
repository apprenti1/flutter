// Carte d'une proposition de modification (BO-05) : spot, auteur, motif,
// diff champ par champ, puis Approuver / Refuser (ou qui a tranché).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/utils/time_ago.dart';
import '../../../../../core/widgets/app_avatar.dart';
import '../../../../../core/widgets/category_chip.dart';
import '../../../../../core/widgets/network_media.dart';
import '../../../../../data/providers.dart';
import '../../../../../domain/entities/entities.dart';
import '../../../domain/admin_rules.dart';
import '../../providers/admin_actions.dart';
import '../../providers/admin_providers.dart';
import '../admin_openers.dart';
import '../common/admin_feedback.dart';
import '../common/admin_format.dart';
import '../common/admin_ui.dart';
import 'diff_row.dart';

class SuggestionCard extends ConsumerWidget {
  const SuggestionCard({super.key, required this.suggestion});
  final EditSuggestion suggestion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final s = suggestion;
    final spot = ref.watch(spotsByIdProvider)[s.spotId];
    final overdue = isOverdue(s, ref.watch(adminClockProvider)());
    return AdminCard(
      padding: EdgeInsets.zero,
      borderColor: overdue ? colors.like.withValues(alpha: 0.6) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(suggestion: s, spot: spot, overdue: overdue),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ReasonQuote(reason: s.reason),
                if (spot == null) ...[const SizedBox(height: 12), _Alert(text: l10n.adminSugSpotGone)],
                const SizedBox(height: 16),
                for (final e in s.changes.entries)
                  DiffRow(field: e.key, change: e.value, spot: spot, pending: s.status == SuggestionStatus.pending),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(color: colors.surface, border: Border(top: BorderSide(color: colors.line))),
            child: s.status == SuggestionStatus.pending ? _PendingActions(suggestion: s, spot: spot) : _Reviewed(suggestion: s),
          ),
        ],
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.suggestion, required this.spot, required this.overdue});
  final EditSuggestion suggestion;
  final Spot? spot;
  final bool overdue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final s = suggestion;
    final author = userOrUnknown(context, ref.watch(adminUsersByIdProvider), s.authorId);
    final status = switch (s.status) {
      SuggestionStatus.pending => ToneChip(label: l10n.adminSugTabPending, tone: Tone.warn, icon: Icons.hourglass_empty),
      SuggestionStatus.approved => ToneChip(label: l10n.adminSugTabApproved, tone: Tone.ok, icon: Icons.check),
      SuggestionStatus.rejected => ToneChip(label: l10n.adminSugTabRejected, tone: Tone.danger, icon: Icons.close),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          _SpotTitle(suggestion: s, spot: spot),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => openUserDrawer(context, author.uid),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppAvatar(url: author.avatarUrl, size: 30),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(author.displayName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      Text('@${author.handle} · ${timeAgo(l10n, s.createdAt)}', style: TextStyle(fontSize: 12, color: colors.muted)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (overdue)
            Tooltip(
              message: l10n.adminSugOverdueHint,
              child: ToneChip(label: l10n.adminSugOverdue, tone: Tone.danger, icon: Icons.schedule),
            ),
          status,
        ],
      ),
    );
  }
}

class _SpotTitle extends StatelessWidget {
  const _SpotTitle({required this.suggestion, required this.spot});
  final EditSuggestion suggestion;
  final Spot? spot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final spot = this.spot;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 220, maxWidth: 460),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: NetworkMedia(
              url: spot?.coverUrl,
              width: 48,
              height: 48,
              fallbackIcon: spot == null ? Icons.delete_outline : categoryIcon(spot.category),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                spot == null
                    ? Text(suggestion.spotId, style: const TextStyle(fontWeight: FontWeight.w700, decoration: TextDecoration.lineThrough))
                    : InkWell(
                        onTap: () => openSpotEditor(context, spot.id),
                        child: Text(spot.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      ),
                Text(
                  [if (spot != null) categoryLabel(l10n, spot.category), l10n.adminSugFields(suggestion.changes.length)].join(' · '),
                  style: TextStyle(fontSize: 12, color: colors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReasonQuote extends StatelessWidget {
  const _ReasonQuote({required this.reason});
  final String reason;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.chat_outlined, size: 18, color: colors.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '${l10n.adminSugReason} : ', style: const TextStyle(fontWeight: FontWeight.w600)),
                  reason.isEmpty
                      ? TextSpan(text: l10n.adminSugNoReason, style: TextStyle(fontStyle: FontStyle.italic, color: colors.muted))
                      : TextSpan(text: reason),
                ],
              ),
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _Alert extends StatelessWidget {
  const _Alert({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final like = context.colors.like;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: like.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: like, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(color: like, fontSize: 14))),
        ],
      ),
    );
  }
}

/// Voir le spot, Refuser (motif obligatoire), Approuver.
class _PendingActions extends ConsumerWidget {
  const _PendingActions({required this.suggestion, required this.spot});
  final EditSuggestion suggestion;
  final Spot? spot;

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final author = userOrUnknown(context, ref.read(adminUsersByIdProvider), suggestion.authorId);
    final reason = await showAdminConfirm(
      context,
      title: l10n.adminSugRejectTitle,
      body: l10n.adminSugRejectBody(author.handle, spot?.title ?? suggestion.spotId),
      icon: Icons.cancel_outlined,
      destructive: true,
      confirmLabel: l10n.adminSugReject,
      reason: ReasonSpec(
        label: l10n.adminSugRejectLabel,
        presets: [l10n.adminPresetInaccurate, l10n.adminPresetUnclear, l10n.adminPresetSpam, l10n.adminPresetAlready],
      ),
    );
    if (reason == null || !context.mounted) return;
    await runAdminAction(
      context,
      () => ref.read(adminActionsProvider).rejectSuggestion(suggestion, reason),
      success: () => l10n.adminSugToastRejected(author.handle),
      icon: Icons.cancel_outlined,
    );
  }

  Future<void> _approve(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final author = userOrUnknown(context, ref.read(adminUsersByIdProvider), suggestion.authorId);
    return runAdminAction(
      context,
      () => ref.read(adminActionsProvider).approveSuggestion(suggestion),
      success: () => l10n.adminSugToastApproved(spot?.title ?? '', author.handle),
      icon: Icons.done_all,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 8,
      children: [
        if (spot != null)
          AdminButton(label: l10n.adminSugViewSpot, icon: Icons.place_outlined, onPressed: () => openSpotEditor(context, spot!.id)),
        AdminButton(
          label: l10n.adminSugReject,
          icon: Icons.close,
          kind: AdminButtonKind.danger,
          onPressed: () => _reject(context, ref),
        ),
        if (spot != null)
          AdminButton(
            label: l10n.adminSugApprove,
            icon: Icons.check,
            kind: AdminButtonKind.primary,
            onPressed: () => _approve(context, ref),
          ),
      ],
    );
  }
}

/// « Approuvée par Léa il y a 2 h » (+ motif du refus).
class _Reviewed extends ConsumerWidget {
  const _Reviewed({required this.suggestion});
  final EditSuggestion suggestion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final s = suggestion;
    final reviewer = s.reviewedBy == null ? null : ref.watch(adminUsersByIdProvider)[s.reviewedBy];
    final name = reviewer?.displayName ?? '?';
    final time = s.reviewedAt != null ? timeAgo(l10n, s.reviewedAt) : adminDate(context, s.createdAt);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 6,
      children: [
        if (reviewer != null) AppAvatar(url: reviewer.avatarUrl, size: 22),
        Text(
          s.status == SuggestionStatus.approved ? l10n.adminSugApprovedBy(name, time) : l10n.adminSugRejectedBy(name, time),
          style: TextStyle(fontSize: 14, color: colors.muted),
        ),
        if ((s.rejectReason ?? '').isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: colors.surface2, borderRadius: BorderRadius.circular(8)),
            child: Text(l10n.adminSugRejectReason(s.rejectReason!), style: const TextStyle(fontSize: 14)),
          ),
      ],
    );
  }
}
