// Contrat de la zone A · Fil & posts : ce fichier doit exporter [ImmersiveScreen].
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/zone_placeholder.dart';

/// Onglet Immersif (`/immersive`), plein écran sombre (pas de barre du haut).
class ImmersiveScreen extends StatelessWidget {
  const ImmersiveScreen({super.key});

  @override
  Widget build(BuildContext context) => ZonePlaceholder(title: context.l10n.navImmersive, zone: 'A');
}
