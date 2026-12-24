// Contrat de la zone A · Fil & posts : ce fichier doit exporter [FeedScreen].
// Écran provisoire de la fondation, à remplacer par l'agent de la zone.
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/zone_placeholder.dart';

/// Onglet Accueil (`/`).
class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) => ZonePlaceholder(title: context.l10n.navHome, zone: 'A');
}
