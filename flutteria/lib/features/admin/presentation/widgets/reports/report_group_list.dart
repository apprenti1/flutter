// Colonne de gauche des signalements (BO-06) : onglets Ouverts / Traités /
// Tous, filtre par type de cible, une ligne par cible regroupée.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/utils/time_ago.dart';
import '../../../../../domain/entities/entities.dart';
import '../../../domain/admin_rules.dart';
import '../../providers/admin_filters.dart';
import '../common/admin_format.dart';
import '../common/admin_ui.dart';
import 'report_target.dart';

class ReportGroupList extends ConsumerWidget {
  const ReportGroupList({super.key, required this.groups, required this.visible, required this.selectedKey});

  /// Tous les groupes (compteurs des onglets).
  final List<ReportGroup> groups;

  /// Groupes de l'onglet et du type choisis.
  final List<ReportGroup> visible;
  final String? selectedKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(reportsFilterProvider);
    final notifier = ref.read(reportsFilterProvider.notifier);
    int count(ReportTab tab) => groups.where((g) => groupInTab(g, tab)).length;
    return AdminCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminSegmented<ReportTab>(
            expand: true,
            items: [
              SegmentItem(ReportTab.open, l10n.adminRepTabOpen, count: count(ReportTab.open)),
              SegmentItem(ReportTab.closed, l10n.adminRepTabClosed, count: count(ReportTab.closed)),
              SegmentItem(ReportTab.all, l10n.adminRepTabAll, count: count(ReportTab.all)),
            ],
            value: filter.tab,
            onChanged: notifier.setTab,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final type in [null, ...ReportTargetType.values])
                _TypeChip(label: targetTypeLabel(l10n, type), selected: filter.type == type, onTap: () => notifier.setType(type)),
            ],
          ),
          const SizedBox(height: 12),
          if (visible.isEmpty)
            AdminEmpty(icon: Icons.verified_user_outlined, title: emptyTitle(l10n, filter.tab), hint: l10n.adminRepEmptyHint)
          else
            for (final g in visible)
              _GroupTile(key: ValueKey(g.key), group: g, selected: g.key == selectedKey, onTap: () => notifier.select(g.key)),
        ],
      ),
    );
  }
}

String emptyTitle(AppLocalizations l10n, ReportTab tab) => switch (tab) {
  ReportTab.open => l10n.adminRepEmptyOpen,
  ReportTab.closed => l10n.adminRepEmptyClosed,
  ReportTab.all => l10n.adminRepEmptyAll,
};

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? colors.fg : colors.surface2,
        borderRadius: BorderRadius.circular(99),
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? colors.bg : colors.fg)),
          ),
        ),
      ),
    );
  }
}

class _GroupTile extends ConsumerWidget {
  const _GroupTile({super.key, required this.group, required this.selected, required this.onTap});
  final ReportGroup group;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final g = group;
    final target = ref.watch(reportTargetProvider((g.targetType, g.targetId, g.postId)));
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? colors.primary.withValues(alpha: 0.1) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? colors.primary : Colors.transparent),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: g.isOpen ? colors.like.withValues(alpha: 0.1) : colors.surface2,
                  child: Icon(targetTypeIcon(g.targetType), size: 18, color: g.isOpen ? colors.like : colors.muted),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            targetTypeLabel(l10n, g.targetType).toUpperCase(),
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: colors.muted),
                          ),
                          if (!target.exists)
                            Text(' · ${l10n.adminDeleted}', style: TextStyle(fontSize: 11, color: colors.like)),
                          const Spacer(),
                          Text(timeAgo(l10n, g.lastAt), style: TextStyle(fontSize: 12, color: colors.muted)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        target.title(l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          decoration: target.exists ? null : TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _Reasons(group: g),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Reasons extends StatelessWidget {
  const _Reasons({required this.group});
  final ReportGroup group;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final open = group.openCount;
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [for (final r in group.reasons) ToneChip(label: reasonLabel(l10n, r), tone: Tone.muted)],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: open > 0 ? colors.like : colors.surface2, borderRadius: BorderRadius.circular(99)),
          child: Text(
            open > 0 ? l10n.adminRepOpenCount(open) : l10n.adminRepCount(group.reports.length),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: open > 0 ? colors.bg : colors.muted),
          ),
        ),
      ],
    );
  }
}
