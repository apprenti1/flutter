import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/message_rules.dart';
import '../providers/messages_providers.dart';
import 'chat_composer.dart';
import 'conversation_avatar.dart';
import 'members_sheet.dart';
import 'message_list.dart';

/// Une conversation complète : en-tête, messages, saisie.
/// Mobile : page seule ; desktop : volet de droite.
class ChatView extends ConsumerWidget {
  const ChatView({super.key, required this.conversationId, required this.desktop});

  final String conversationId;
  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Tant que la conversation est affichée, elle est marquée lue (MSG-09).
    ref.watch(autoMarkReadProvider(conversationId));
    // Les règles refusent la lecture d'une conversation dont on n'est pas
    // membre (ou inexistante) : le SDK web reste alors en chargement. Si ma
    // liste est chargée et ne la contient pas, on affiche « introuvable ».
    final mine = ref.watch(myConversationsProvider);
    final isMember = !mine.hasValue || mine.value!.any((c) => c.id == conversationId);
    if (!isMember) return _NotFound(desktop: desktop);
    return AsyncValueView<Conversation?>(
      value: ref.watch(conversationProvider(conversationId)),
      onRetry: () => ref.invalidate(conversationProvider(conversationId)),
      data: (conversation) {
        if (conversation == null) return _NotFound(desktop: desktop);
        return Column(
          children: [
            ChatHeader(conversation: conversation, desktop: desktop),
            Expanded(child: MessageList(conversation: conversation, desktop: desktop)),
            ChatComposer(conversationId: conversationId, desktop: desktop),
          ],
        );
      },
    );
  }
}

/// En-tête : retour (mobile), avatar + nom + sous-titre, bouton (i).
/// Tap : profil de l'autre (1-à-1) ou feuille des membres (groupe).
class ChatHeader extends ConsumerWidget {
  const ChatHeader({super.key, required this.conversation, required this.desktop});

  final Conversation conversation;
  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final uid = ref.watch(currentUidProvider) ?? '';
    final users = ref.watch(usersByIdProvider);
    final group = isGroupConversation(conversation);
    final other = conversation.otherParticipant(uid) ?? uid;
    final subtitle = group ? l10n.convMembers(conversation.participants.length) : '@${users[other]?.handle ?? ''}';
    void onInfo() => group ? openMembersSheet(context, ref, conversation) : context.openUser(other);
    final avatar = ConversationAvatar(conversation: conversation, size: desktop ? 44 : 36);
    return Container(
      height: desktop ? 76 : 56,
      padding: EdgeInsets.symmetric(horizontal: desktop ? 16 : 4),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.colors.line))),
      child: Row(
        children: [
          if (!desktop) BackButton(onPressed: () => context.pop()),
          Expanded(
            child: InkWell(
              onTap: onInfo,
              child: Row(
                children: [
                  desktop ? avatar : Hero(tag: 'conv-avatar-${conversation.id}', child: avatar),
                  const SizedBox(width: 10),
                  Expanded(child: _HeaderTexts(title: conversationTitle(conversation, users, uid), subtitle: subtitle)),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: group ? l10n.convInfo : l10n.convViewProfile,
            onPressed: onInfo,
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
    );
  }
}

class _HeaderTexts extends StatelessWidget {
  const _HeaderTexts({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600)),
        Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: context.colors.muted)),
      ],
    );
  }
}

/// Conversation absente, ou dont on ne fait plus partie (groupe quitté).
class _NotFound extends StatelessWidget {
  const _NotFound({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (!desktop) const _BackOnlyHeader(),
      Expanded(child: EmptyState(icon: Icons.chat_bubble_outline, message: context.l10n.convNotFound)),
    ],
  );
}

class _BackOnlyHeader extends StatelessWidget {
  const _BackOnlyHeader();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: BackButton(onPressed: () => context.pop()),
  );
}
