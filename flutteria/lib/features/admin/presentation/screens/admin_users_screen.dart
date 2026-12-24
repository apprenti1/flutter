import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/admin_rules.dart';
import '../providers/admin_filters.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_openers.dart';
import '../widgets/common/admin_fields.dart';
import '../widgets/common/admin_format.dart';
import '../widgets/common/admin_table.dart';
import '../widgets/common/admin_ui.dart';
import '../widgets/users/role_control.dart';

/// Utilisateurs (BO-09) : rôle (admin seulement), statut, suspension avec
/// motif, réactivation, fiche détaillée.
class AdminUsersScreen extends ConsumerWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final users = ref.watch(allUsersProvider);
    final list = users.value ?? const <AppUser>[];
    return AdminPage(
      children: [
        AdminPageHeader(title: l10n.adminUsersTitle, subtitle: l10n.adminUsersSubtitle(list.length, list.where((u) => u.isSuspended).length)),
        if (!ref.watch(adminIsAdminProvider)) const _LockedBanner(),
        const _UsersToolbar(),
        const SizedBox(height: 16),
        users.when(
          loading: () => const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator())),
          error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(allUsersProvider)),
          data: (all) => _UsersTable(users: all),
        ),
      ],
    );
  }
}

/// Modérateur : les rôles sont réservés aux admins (ROLE-04).
class _LockedBanner extends StatelessWidget {
  const _LockedBanner();

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(color: context.colors.star.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
    child: Row(
      children: [
        const Icon(Icons.lock_outline, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(context.l10n.adminRoleLocked, style: const TextStyle(fontSize: 14))),
      ],
    ),
  );
}

class _UsersToolbar extends ConsumerWidget {
  const _UsersToolbar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(tableQueryProvider('users'));
    final notifier = ref.read(tableQueryProvider('users').notifier);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        AdminSearchField(hint: l10n.adminUsersSearch, value: query.q, onChanged: notifier.setQuery),
        AdminDropdown<String>(
          value: query.filter('role'),
          label: l10n.adminColRole,
          items: [('all', l10n.adminRoleAll), for (final r in UserRole.values) (r.name, roleLabel(l10n, r))],
          onChanged: (v) => notifier.setFilter('role', v),
        ),
        AdminDropdown<String>(
          value: query.filter('status'),
          label: l10n.adminColStatus,
          items: [('all', l10n.adminStatusAll), ('active', l10n.adminStatusActive), ('suspended', l10n.adminStatusSuspended)],
          onChanged: (v) => notifier.setFilter('status', v),
        ),
      ],
    );
  }
}

class _UsersTable extends ConsumerWidget {
  const _UsersTable({required this.users});
  final List<AppUser> users;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(tableQueryProvider('users'));
    final notifier = ref.read(tableQueryProvider('users').notifier);
    final reports = ref.watch(adminReportsProvider).value ?? const <Report>[];
    final postsById = ref.watch(adminPostsByIdProvider);
    final postCounts = <String, int>{};
    for (final p in postsById.values) {
      postCounts.update(p.authorId, (n) => n + 1, ifAbsent: () => 1);
    }
    final against = {for (final u in users) u.uid: reportsAgainstUser(u.uid, reports, postsById)};
    final role = query.filter('role'), status = query.filter('status');
    final filtered = users.where(
      (u) => (role == 'all' || u.role.name == role) &&
          (status == 'all' || (status == 'suspended') == u.isSuspended) &&
          matchesQuery(query.q, [u.displayName, u.handle]),
    );
    if (filtered.isEmpty) return AdminFilteredEmpty(onReset: notifier.reset);
    Comparable<Object?> key(AppUser u) => switch (query.sortKey) {
      'user' => u.displayName,
      'role' => u.role.index,
      'status' => u.status.name,
      'posts' => postCounts[u.uid] ?? 0,
      'reports' => against[u.uid]!.length,
      _ => u.createdAt ?? DateTime(0),
    } as Comparable<Object?>;
    final slice = paginate(sortedBy(filtered, key, ascending: query.ascending), query.page);
    return AdminTable(
      columns: [
        AdminColumn(l10n.adminColUser, flex: 3, sortKey: 'user'),
        AdminColumn(l10n.adminColRole, width: 170, sortKey: 'role', numeric: true),
        AdminColumn(l10n.adminColStatus, width: 120, sortKey: 'status'),
        AdminColumn(l10n.adminColPosts, width: 80, sortKey: 'posts', numeric: true, end: true),
        AdminColumn(l10n.adminColReports, width: 150, sortKey: 'reports', numeric: true, end: true),
        AdminColumn(l10n.adminColJoined, width: 130, sortKey: 'joined', numeric: true),
        AdminColumn(l10n.adminColActions, width: 110, end: true),
      ],
      rows: [
        for (final u in slice.rows)
          AdminRow(
            onTap: () => openUserDrawer(context, u.uid),
            cells: [
              _UserCell(user: u),
              RoleControl(user: u),
              StatusBadge(u.status),
              Text('${postCounts[u.uid] ?? 0}'),
              _ReportsCell(reports: against[u.uid]!),
              Text(adminDate(context, u.createdAt)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SuspendButton(user: u),
                  AdminIconButton(icon: Icons.chevron_right, tooltip: l10n.adminActDetails, onPressed: () => openUserDrawer(context, u.uid)),
                ],
              ),
            ],
          ),
      ],
      sortKey: query.sortKey,
      ascending: query.ascending,
      onSort: (k, numeric) => notifier.sortBy(k, numeric: numeric),
      slice: slice,
      onPage: notifier.setPage,
    );
  }
}

class _UserCell extends StatelessWidget {
  const _UserCell({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Opacity(opacity: user.isSuspended ? 0.5 : 1, child: AppAvatar(url: user.avatarUrl, size: 36)),
      const SizedBox(width: 12),
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(user.displayName, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('@${user.handle}', overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: context.colors.muted)),
          ],
        ),
      ),
    ],
  );
}

class _ReportsCell extends StatelessWidget {
  const _ReportsCell({required this.reports});
  final List<Report> reports;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final open = reports.where((r) => r.status == ReportStatus.open).length;
    if (reports.isEmpty) return Text('0', style: TextStyle(color: colors.muted));
    return Text.rich(
      TextSpan(
        text: '${reports.length}',
        style: TextStyle(fontWeight: FontWeight.w600, color: open > 0 ? colors.like : null),
        children: [
          if (open > 0) TextSpan(text: ' (${context.l10n.adminRepOpenCount(open)})', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: colors.like)),
        ],
      ),
    );
  }
}
