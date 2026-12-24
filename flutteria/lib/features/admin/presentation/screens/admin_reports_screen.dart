import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/error_view.dart';
import '../../domain/admin_rules.dart';
import '../providers/admin_filters.dart';
import '../providers/admin_providers.dart';
import '../widgets/common/admin_ui.dart';
import '../widgets/reports/report_detail.dart';
import '../widgets/reports/report_group_list.dart';

/// Signalements regroupés par cible (BO-06, MOD-11 à MOD-14) : liste à
/// gauche, détail de la cible choisie à droite (empilés sur petit écran).
class AdminReportsScreen extends ConsumerWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final groups = ref.watch(reportGroupsProvider);
    return AdminPage(
      children: [
        AdminPageHeader(title: l10n.adminRepTitle, subtitle: l10n.adminRepSubtitle),
        groups.when(
          loading: () => const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator())),
          error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(adminReportsProvider)),
          data: (all) => _ReportsLayout(groups: all),
        ),
      ],
    );
  }
}

class _ReportsLayout extends ConsumerWidget {
  const _ReportsLayout({required this.groups});
  final List<ReportGroup> groups;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(reportsFilterProvider);
    final visible = filterGroups(groups, filter.tab, filter.type);
    // Sans sélection valide, on montre le premier groupe de la liste.
    final selected = visible.where((g) => g.key == filter.selectedKey).firstOrNull ?? visible.firstOrNull;
    final list = ReportGroupList(groups: groups, visible: visible, selectedKey: selected?.key);
    final detail = AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: selected == null
          ? AdminCard(
              key: const ValueKey('none'),
              padding: EdgeInsets.zero,
              child: AdminEmpty(icon: Icons.outlined_flag, title: emptyTitle(context.l10n, filter.tab), hint: context.l10n.adminRepEmptyHint),
            )
          : ReportDetail(key: ValueKey(selected.key), group: selected),
    );
    return LayoutBuilder(
      builder: (context, c) => c.maxWidth >= 900
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [SizedBox(width: 360, child: list), const SizedBox(width: 24), Expanded(child: detail)],
            )
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [list, const SizedBox(height: 24), detail]),
    );
  }
}
