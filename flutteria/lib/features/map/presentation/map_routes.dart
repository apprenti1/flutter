// Contrat de la zone B · Spots & carte : ce fichier doit exporter [MapScreen].
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/zone_placeholder.dart';

/// Onglet Carte (`/map`).
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) => ZonePlaceholder(title: context.l10n.navMap, zone: 'B');
}
