import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../data/providers.dart';
import '../widgets/conversation_list.dart';
import '../widgets/new_conversation.dart';
import 'messages_desktop_layout.dart';

/// Onglet Messages (`/messages`, MSG-06).
/// Mobile : la liste seule ; desktop (≥ 900 px) : liste + volet vide.
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (context.isDesktop) return const MessagesDesktopLayout(selectedId: null);
    return Scaffold(
      body: Column(
        children: [
          const _MobileHeader(),
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: ConversationSearchField(),
          ),
          Expanded(child: ConversationList(onOpen: context.openConversation)),
        ],
      ),
    );
  }
}

/// « Messages  3 non lu(s) » + bouton Nouveau message.
class _MobileHeader extends ConsumerWidget {
  const _MobileHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unread = ref.watch(unreadConversationsCountProvider);
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          const SizedBox(width: 16),
          Text(l10n.navMessages, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              unread > 0 ? l10n.messagesUnreadCount(unread) : '',
              key: ValueKey(unread),
              style: TextStyle(fontSize: 13, color: context.colors.muted),
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: l10n.messagesNew,
            onPressed: () => openNewConversation(context),
            icon: const Icon(Icons.rate_review_outlined, size: 24),
          ),
        ],
      ),
    );
  }
}
