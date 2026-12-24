// Contrat de la zone E · Messages : ce fichier exporte [MessagesScreen] et
// [ConversationScreen] (lus par le routeur), plus des raccourcis utiles aux
// autres zones (ouvrir un 1-à-1 depuis un profil, nouvelle conversation).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/navigation.dart';
import '../../../core/widgets/error_view.dart';
import '../../../data/providers.dart';

export 'screens/conversation_screen.dart';
export 'screens/messages_screen.dart';
export 'widgets/new_conversation.dart' show openNewConversation;

/// « Message » depuis un profil (MSG-12) : ouvre le 1-à-1 existant ou le
/// crée (`POST /conversations` renvoie l'id `dm_…`), puis bascule sur Messages.
Future<void> openDirectConversation(BuildContext context, WidgetRef ref, String uid) async {
  try {
    final id = await ref.read(conversationRepositoryProvider).create([uid]);
    if (context.mounted) context.openConversation(id);
  } catch (error) {
    if (context.mounted) showErrorSnackBar(context, error);
  }
}
