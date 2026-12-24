// Contrat de la zone D · Personnes : ce fichier doit exporter [SearchScreen].
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/zone_placeholder.dart';

/// Onglet Rechercher (`/search`).
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) => ZonePlaceholder(title: context.l10n.navSearch, zone: 'D');
}
