import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../providers/admin_providers.dart';
import '../widgets/common/admin_ui.dart';
import '../widgets/dashboard/dashboard_cards.dart';
import '../widgets/dashboard/kpi_grid.dart';

/// Tableau de bord (BO-02, BO-03) : indicateurs, activité 14 jours,
/// « À traiter », catégories, top des spots, dernières actions.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RefreshIndicator(
      onRefresh: () => ref.refresh(adminStatsProvider.future),
      child: AdminPage(
        children: [
          AdminPageHeader(
            title: l10n.adminDashTitle,
            subtitle: l10n.adminDashSubtitle,
            trailing: [
              AdminButton(
                label: l10n.adminRefresh,
                icon: Icons.refresh,
                onPressed: () => ref.invalidate(adminStatsProvider),
              ),
            ],
          ),
          const KpiGrid(),
          const SizedBox(height: 24),
          const _TwoColumns(flexLeft: 2, left: ActivityCard(), right: WorkCard()),
          const SizedBox(height: 24),
          const _TwoColumns(left: TopSpotsCard(), right: RecentAuditCard()),
        ],
      ),
    );
  }
}

/// Deux cartes côte à côte sur grand écran, l'une sous l'autre sinon.
class _TwoColumns extends StatelessWidget {
  const _TwoColumns({required this.left, required this.right, this.flexLeft = 1});

  final Widget left;
  final Widget right;
  final int flexLeft;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 1100) {
          return Column(children: [left, const SizedBox(height: 24), right]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: flexLeft, child: left),
            const SizedBox(width: 24),
            Expanded(child: right),
          ],
        );
      },
    );
  }
}
