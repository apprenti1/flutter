// Contrat de la zone D · Personnes : ce fichier doit exporter [ProfileScreen].
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/zone_placeholder.dart';

/// Profil (`.../user/:uid`) : le sien (avatar de la barre du haut) ou celui d'un autre.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) =>
      ZonePlaceholder(title: context.l10n.navProfile, zone: 'D', detail: uid);
}
