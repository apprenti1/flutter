// Contrat de la zone B · Spots & carte : ce fichier doit exporter [SpotScreen].
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/zone_placeholder.dart';

/// Page Spot (`.../spot/:spotId`).
class SpotScreen extends StatelessWidget {
  const SpotScreen({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context) => ZonePlaceholder(title: 'Spot', zone: 'B', detail: spotId);
}
