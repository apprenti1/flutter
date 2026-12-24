// Contrat de la zone C · Création : ce fichier doit exporter [CreatePostScreen].
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/zone_placeholder.dart';

/// Assistant de création en 4 étapes (`/create`, `/create?spotId=…`), plein écran.
/// [initialSpotId] : spot présélectionné par « Publier ici » (POST-18).
class CreatePostScreen extends StatelessWidget {
  const CreatePostScreen({super.key, this.initialSpotId});

  final String? initialSpotId;

  @override
  Widget build(BuildContext context) =>
      ZonePlaceholder(title: context.l10n.navCreate, zone: 'C', detail: initialSpotId);
}
