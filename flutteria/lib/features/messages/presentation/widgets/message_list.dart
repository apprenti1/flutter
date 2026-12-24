import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/message_rules.dart';
import '../providers/messages_providers.dart';
import 'conversation_avatar.dart';
import 'message_bubble.dart';
import 'message_format.dart';

/// Messages d'une conversation, en temps réel (MSG-11).
///
/// Liste **inversée** : l'élément 0 est le message le plus récent, collé en
/// bas ; la liste démarre donc toujours en bas sans calcul de défilement.
class MessageList extends ConsumerWidget {
  const MessageList({super.key, required this.conversation, required this.desktop});

  final Conversation conversation;
  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = conversation.id;
    return AsyncValueView<List<Message>>(
      value: ref.watch(messagesProvider(id)),
      onRetry: () => ref.invalidate(messagesProvider(id)),
      data: (messages) {
        final uid = ref.watch(currentUidProvider) ?? '';
        final users = ref.watch(usersByIdProvider);
        final hasMore = messages.length >= ref.watch(messagesLimitProvider(id));
        final seen = _seenLabel(context.l10n, messages, uid);
        return ListView.builder(
          reverse: true,
          padding: EdgeInsets.symmetric(horizontal: desktop ? 20 : 12, vertical: 12),
          itemCount: messages.length + 1,
          itemBuilder: (context, i) {
            // Dernier élément (tout en haut) : « plus anciens » ou présentation.
            if (i == messages.length) {
              return hasMore
                  ? _LoadOlderButton(conversationId: id)
                  : ConversationIntro(conversation: conversation);
            }
            final m = messages[i];
            final previous = i + 1 < messages.length ? messages[i + 1] : null;
            final next = i > 0 ? messages[i - 1] : null;
            final row = MessageRow(
              key: ValueKey(m.id),
              message: m,
              mine: m.from == uid,
              sender: users[m.from],
              showSender: isGroupConversation(conversation) && m.from != uid && startsRun(m, previous),
              // Avatar sur le dernier message d'une série (aligné en bas).
              showAvatar: next == null || startsRun(next, m),
              showTime: !desktop,
              seenLabel: seen != null && seen.$1 == m.id ? seen.$2 : null,
            );
            if (!desktop || !startsNewTimeBlock(m, previous) || m.createdAt == null) return row;
            return Column(children: [_DateSeparator(date: m.createdAt!), row]);
          },
        );
      },
    );
  }

  /// (id de mon dernier message, texte « Vu » / « Vu par n » / « Envoyé »).
  (String, String)? _seenLabel(AppLocalizations l10n, List<Message> messages, String uid) {
    final mine = myLastMessage(messages, uid);
    if (mine == null) return null;
    final label = switch (seenStatus(conversation, mine, uid)) {
      SeenByOther() => l10n.chatSeen,
      SeenByMany(:final count) => l10n.chatSeenBy(count),
      // « Envoyé » seulement si c'est le tout dernier message.
      SeenNobody() => messages.first.id == mine.id ? l10n.chatSent : null,
    };
    return label == null ? null : (mine.id, label);
  }
}

/// En haut de la conversation : grand avatar, nom, membres ou « Sur SpotShare ».
class ConversationIntro extends ConsumerWidget {
  const ConversationIntro({super.key, required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUidProvider) ?? '';
    final users = ref.watch(usersByIdProvider);
    final subtitle = isGroupConversation(conversation)
        ? conversation.participants.map((p) => users[p]?.label ?? p).join(', ')
        : context.l10n.convOnSpotShare;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          ConversationAvatar(conversation: conversation, size: 80),
          const SizedBox(height: 8),
          Text(conversationTitle(conversation, users, uid),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: context.colors.muted)),
        ],
      ),
    );
  }
}

class _LoadOlderButton extends ConsumerWidget {
  const _LoadOlderButton({required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: TextButton.icon(
        onPressed: () => ref.read(messagesLimitProvider(conversationId).notifier).loadMore(),
        icon: const Icon(Icons.expand_less),
        label: Text(context.l10n.chatLoadOlder),
      ),
    );
  }
}

class _DateSeparator extends StatelessWidget {
  const _DateSeparator({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(dateSeparator(context.l10n, date),
          style: TextStyle(fontSize: 12, color: context.colors.muted)),
    );
  }
}
