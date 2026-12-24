// Contrat de la zone G · Back-office : ce fichier doit exporter [AdminShell] et
// les 8 pages ci-dessous (mêmes noms, mêmes constructeurs).
// Écrans provisoires de la fondation.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/zone_placeholder.dart';

/// Cadre du back-office (barre latérale admin + barre du haut) autour de [child].
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.child});

  final Widget child;

  static const _pages = [
    (Routes.admin, Icons.dashboard_outlined, 'Dashboard'),
    (Routes.adminSuggestions, Icons.edit_note, 'Suggestions'),
    (Routes.adminReports, Icons.flag_outlined, 'Reports'),
    (Routes.adminSpots, Icons.place_outlined, 'Spots'),
    (Routes.adminPosts, Icons.photo_library_outlined, 'Posts'),
    (Routes.adminUsers, Icons.people_outline, 'Users'),
    (Routes.adminAudit, Icons.history, 'Audit'),
    (Routes.adminSettings, Icons.tune, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navAdmin),
        actions: [
          TextButton(onPressed: () => context.go(Routes.home), child: Text(context.l10n.navBackToApp)),
        ],
      ),
      body: Row(
        children: [
          SizedBox(
            width: 220,
            child: ListView(
              children: [
                for (final (path, icon, label) in _pages)
                  ListTile(leading: Icon(icon), title: Text(label), onTap: () => context.go(path)),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) => const ZonePlaceholder(title: 'Dashboard', zone: 'G');
}

class AdminSuggestionsScreen extends StatelessWidget {
  const AdminSuggestionsScreen({super.key});
  @override
  Widget build(BuildContext context) => const ZonePlaceholder(title: 'Suggestions', zone: 'G');
}

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});
  @override
  Widget build(BuildContext context) => const ZonePlaceholder(title: 'Reports', zone: 'G');
}

class AdminSpotsScreen extends StatelessWidget {
  const AdminSpotsScreen({super.key});
  @override
  Widget build(BuildContext context) => const ZonePlaceholder(title: 'Spots', zone: 'G');
}

class AdminPostsScreen extends StatelessWidget {
  const AdminPostsScreen({super.key});
  @override
  Widget build(BuildContext context) => const ZonePlaceholder(title: 'Posts', zone: 'G');
}

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});
  @override
  Widget build(BuildContext context) => const ZonePlaceholder(title: 'Users', zone: 'G');
}

class AdminAuditScreen extends StatelessWidget {
  const AdminAuditScreen({super.key});
  @override
  Widget build(BuildContext context) => const ZonePlaceholder(title: 'Audit', zone: 'G');
}

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => const ZonePlaceholder(title: 'Settings', zone: 'G');
}
