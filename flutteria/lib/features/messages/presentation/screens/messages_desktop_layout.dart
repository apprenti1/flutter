import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../data/providers.dart';
import '../widgets/chat_view.dart';
import '../widgets/conversation_list.dart';
import '../widgets/new_conversation.dart';

/// Desktop (≥ 900 px) : deux volets, la liste à gauche et la conversation
/// [selectedId] à droite (maquette desktop `renderConvPane` + `renderChatPane`).
class MessagesDesktopLayout extends StatelessWidget {
  const MessagesDesktopLayout({super.key, required this.selectedId});

  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final line = context.colors.line;
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 360, child: _ConversationPane(selectedId: selectedId)),
          VerticalDivider(width: 1, color: line),
          Expanded(
            // Changer de conversation : fondu enchaîné du volet de droite.
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: selectedId == null
                  ? const _EmptyChatPane()
                  : ChatView(key: ValueKey(selectedId), conversationId: selectedId!, desktop: true),
            ),
          ),
        ],
      ),
    );
  }
}

/// Volet de gauche : mon pseudo, Nouveau message, recherche, liste.
class _ConversationPane extends ConsumerWidget {
  const _ConversationPane({required this.selectedId});

  final String? selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final handle = ref.watch(currentUserProvider.select((u) => u.value?.label ?? ''));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 12, 12),
          child: Row(
            children: [
              Expanded(child: Text(handle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
              IconButton(
                tooltip: l10n.messagesNew,
                onPressed: () => openNewConversation(context),
                icon: const Icon(Icons.rate_review_outlined),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: ConversationSearchField(compact: true),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
          child: Text(l10n.messagesListTitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        ),
        Expanded(
          child: ConversationList(
            compact: true,
            selectedId: selectedId,
            // Même chemin que sur mobile : `/messages/<id>` (lien partageable).
            onOpen: (id) => context.go(Routes.conversation(id)),
          ),
        ),
      ],
    );
  }
}

/// Aucune conversation choisie : « Vos messages » + Envoyer un message.
class _EmptyChatPane extends StatelessWidget {
  const _EmptyChatPane();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: colors.fg, width: 2)),
              child: const Icon(Icons.send_outlined, size: 44),
            ),
            const SizedBox(height: 12),
            Text(l10n.messagesEmptyPaneTitle, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 8),
            Text(l10n.messagesEmptyPaneText,
                textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: colors.muted)),
            const SizedBox(height: 12),
            FilledButton(onPressed: () => openNewConversation(context), child: Text(l10n.messagesSendMessage)),
          ],
        ),
      ),
    );
  }
}
