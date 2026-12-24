// Contrat de la zone A · Fil & posts : ce fichier doit exporter [PostDetailScreen].
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/zone_placeholder.dart';

/// Détail d'un post (`.../post/:postId`).
class PostDetailScreen extends StatelessWidget {
  const PostDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context) => ZonePlaceholder(title: 'Post', zone: 'A', detail: postId);
}
