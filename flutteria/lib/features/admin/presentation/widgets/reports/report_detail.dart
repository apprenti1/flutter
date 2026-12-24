// Détail d'un groupe de signalements : aperçu de la cible, seuil de
// masquage automatique, actions, liste des signalements.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/utils/time_ago.dart';
import '../../../../../core/widgets/app_avatar.dart';
import '../../../../../data/providers.dart';
import '../../../../../domain/entities/entities.dart';
import '../../../domain/admin_rules.dart';
import '../../providers/admin_providers.dart';
import '../admin_openers.dart';
import '../common/admin_format.dart';
import '../common/admin_ui.dart';
import '../common/moderation_flows.dart';
import 'report_target.dart';
import 'target_preview.dart';

class ReportDetail extends ConsumerWidget {
  const ReportDetail({super.key, required this.group});
  final ReportGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final g = group;
    final target = ref.watch(reportTargetProvider((g.targetType, g.targetId, g.postId)));
    return AdminCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DetailHeader(group: g, title: target.title(l10n)),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [
                _Section(title: l10n.adminRepPreview, child: TargetPreview(target: target)),
                if (g.targetType == ReportTargetType.post && target.exists) _ThresholdBar(group: g),
                if (target.exists) _Section(title: l10n.adminRepActions, child: _Actions(group: g, target: target)),
                _Section(title: l10n.adminRepReports, child: _ReportList(reports: g.reports)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.group, required this.title});
  final ReportGroup group;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
      child: Row(
        children: [
          CircleAvatar(radius: 20, backgroundColor: colors.surface2, child: Icon(targetTypeIcon(group.targetType), color: colors.fg)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  targetTypeLabel(l10n, group.targetType).toUpperCase(),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: colors.muted),
                ),
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ],
            ),
          ),
          ToneChip(label: l10n.adminRepCount(group.reports.length), tone: group.isOpen ? Tone.danger : Tone.muted, icon: Icons.flag),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      const SizedBox(height: 8),
      child,
    ],
  );
}

/// « 2 signaleurs sur 3 avant masquage automatique » (MOD-10).
class _ThresholdBar extends ConsumerWidget {
  const _ThresholdBar({required this.group});
  final ReportGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final max = ref.watch(moderationSettingsProvider).value?.autoHideThreshold ?? 3;
    final n = group.openReporters;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(max == 0 ? l10n.adminRepThresholdOff : l10n.adminRepThreshold(n, max), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          if (max > 0) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: (n / max).clamp(0, 1).toDouble(),
                minHeight: 8,
                backgroundColor: colors.surface2,
                color: n >= max ? colors.like : colors.star,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Actions selon le type de cible (maquette `reportActions`).
class _Actions extends ConsumerWidget {
  const _Actions({required this.group, required this.target});
  final ReportGroup group;
  final ReportTarget target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final me = ref.watch(currentUidProvider);
    final users = ref.watch(adminUsersByIdProvider);
    final buttons = <Widget>[];
    switch (group.targetType) {
      case ReportTargetType.post:
        final post = target.post!;
        final author = users[post.authorId];
        buttons.add(post.hidden
            ? AdminButton(label: l10n.adminActShowPost, icon: Icons.visibility_outlined, onPressed: () => togglePostHidden(context, ref, post))
            : AdminButton(label: l10n.adminActHidePost, icon: Icons.visibility_off_outlined, kind: AdminButtonKind.primary, onPressed: () => togglePostHidden(context, ref, post)));
        if (author != null && !author.isSuspended && author.uid != me) {
          buttons.add(AdminButton(label: l10n.adminActSuspendAuthor, icon: Icons.block, kind: AdminButtonKind.danger, onPressed: () => suspendFlow(context, ref, author)));
        }
      case ReportTargetType.comment:
        buttons.add(AdminButton(
          label: l10n.adminActDeleteComment,
          icon: Icons.delete_outline,
          kind: AdminButtonKind.danger,
          onPressed: () => deleteCommentFlow(context, ref, target.comment!),
        ));
      case ReportTargetType.spot:
        buttons.add(AdminButton(label: l10n.adminActMerge, icon: Icons.merge, kind: AdminButtonKind.primary, onPressed: () => openMergeDialog(context, group.targetId)));
        buttons.add(AdminButton(label: l10n.adminActEditSpot, icon: Icons.edit_outlined, onPressed: () => openSpotEditor(context, group.targetId)));
      case ReportTargetType.user:
        final user = target.user!;
        if (user.uid != me) {
          buttons.add(user.isSuspended
              ? AdminButton(label: l10n.adminActReactivate, icon: Icons.person_add_alt, onPressed: () => reactivateFlow(context, ref, user))
              : AdminButton(label: l10n.adminActSuspend, icon: Icons.block, kind: AdminButtonKind.danger, onPressed: () => suspendFlow(context, ref, user)));
        }
    }
    if (group.isOpen) {
      buttons.add(AdminButton(label: l10n.adminActDismiss, icon: Icons.archive_outlined, onPressed: () => dismissFlow(context, ref, group)));
    }
    return Wrap(spacing: 8, runSpacing: 8, children: buttons);
  }
}

class _ReportList extends ConsumerWidget {
  const _ReportList({required this.reports});
  final List<Report> reports;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: colors.line)),
      child: Column(
        children: [
          for (var i = 0; i < reports.length; i++) ...[
            if (i > 0) Divider(height: 1, color: colors.line),
            _ReportTile(report: reports[i]),
          ],
        ],
      ),
    );
  }
}

class _ReportTile extends ConsumerWidget {
  const _ReportTile({required this.report});
  final Report report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final users = ref.watch(adminUsersByIdProvider);
    final r = report;
    final reporter = userOrUnknown(context, users, r.reporterId);
    final by = r.resolvedBy == null ? null : userOrUnknown(context, users, r.resolvedBy);
    final resolution = resolutionLabel(l10n, r.resolution);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppAvatar(url: reporter.avatarUrl, size: 32, onTap: () => openUserDrawer(context, reporter.uid)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text.rich(
                  TextSpan(
                    text: '${reporter.displayName} ',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    children: [
                      TextSpan(
                        text: '@${reporter.handle} · ${timeAgo(l10n, r.createdAt)}',
                        style: TextStyle(fontWeight: FontWeight.w400, fontSize: 12, color: colors.muted),
                      ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ToneChip(label: reasonLabel(l10n, r.reason)),
                    Text(
                      r.details.isEmpty ? l10n.adminRepNoDetails : r.details,
                      style: TextStyle(fontSize: 14, fontStyle: r.details.isEmpty ? FontStyle.italic : null, color: r.details.isEmpty ? colors.muted : null),
                    ),
                  ],
                ),
                if (by != null)
                  Text(
                    [l10n.adminRepClosedBy(by.displayName, timeAgo(l10n, r.resolvedAt)), ?resolution].join(' · '),
                    style: TextStyle(fontSize: 12, color: colors.muted),
                  ),
              ],
            ),
          ),
          ReportStatusBadge(r.status),
        ],
      ),
    );
  }
}

/// Libellé de la décision qui a fermé un signalement (`resolution` = action).
String? resolutionLabel(AppLocalizations l10n, String? resolution) => switch (resolution) {
  null || '' => null,
  'hide_post' || 'hidden' => l10n.adminResolutionHidden,
  'unhide_post' || 'shown' => l10n.adminResolutionShown,
  'delete_comment' || 'delete_post' || 'delete_spot' || 'deleted' => l10n.adminResolutionDeleted,
  'suspend_user' || 'suspended' => l10n.adminResolutionSuspended,
  'merge_spots' || 'merged' => l10n.adminResolutionMerged,
  'dismiss_report' || 'dismissed' => l10n.adminResolutionDismissed,
  'auto_hide_post' => l10n.adminResolutionAutoHidden,
  'edit_spot' => l10n.adminResolutionEdited,
  _ => resolution,
};
