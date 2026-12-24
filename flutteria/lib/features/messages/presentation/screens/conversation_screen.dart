import 'package:material_ui/material_ui.dart';

import '../../../../core/layout/breakpoints.dart';
import '../widgets/chat_view.dart';
import 'messages_desktop_layout.dart';

/// Conversation (`/messages/:convId`).
/// Mobile : la conversation seule ; desktop : deux volets avec elle ouverte.
class ConversationScreen extends StatelessWidget {
  const ConversationScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context) {
    if (context.isDesktop) return MessagesDesktopLayout(selectedId: conversationId);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ChatView(conversationId: conversationId, desktop: false),
      ),
    );
  }
}
