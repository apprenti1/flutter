// Contrat de la zone E · Messages : ce fichier doit exporter [MessagesScreen]
// et [ConversationScreen].
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/zone_placeholder.dart';

/// Onglet Messages (`/messages`) : liste des conversations.
/// Sur desktop, la zone E peut afficher les deux volets dans cet écran.
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) => ZonePlaceholder(title: context.l10n.navMessages, zone: 'E');
}

/// Conversation (`/messages/:convId`).
class ConversationScreen extends StatelessWidget {
  const ConversationScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context) =>
      ZonePlaceholder(title: context.l10n.navMessages, zone: 'E', detail: conversationId);
}
