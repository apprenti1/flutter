// Contrat de la zone D · Personnes : ce fichier doit exporter [NotificationsScreen].
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/zone_placeholder.dart';

/// Notifications (`.../notifications`).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      ZonePlaceholder(title: context.l10n.navNotifications, zone: 'D');
}
