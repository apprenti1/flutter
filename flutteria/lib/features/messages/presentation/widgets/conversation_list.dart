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
import 'message_format.dart';

/// Liste des conversations filtrée par la recherche (MSG-06).
/// [selectedId] surligne la conversation ouverte (volet de gauche desktop).
class ConversationList extends ConsumerWidget {
  const ConversationList({super.key, required this.onOpen, this.selectedId, this.compact = false});

  final ValueChanged<String> onOpen;
  final String? selectedId;

  /// Desktop : avatars et textes plus petits, sans Hero (deux volets sur la même page).
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(filteredConversationsProvider);
    final hasQuery = ref.watch(conversationQueryProvider.select((q) => q.trim().isNotEmpty));
    return AsyncValueView<List<Conversation>>(
      value: value,
      onRetry: () => ref.invalidate(myConversationsProvider),
      data: (list) {
        if (list.isEmpty) {
          return EmptyState(
            icon: Icons.chat_bubble_outline,
            message: hasQuery ? context.l10n.messagesNoResult : context.l10n.messagesEmptyList,
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 24),
          itemCount: list.length,
          itemBuilder: (context, i) => ConversationTile(
            key: ValueKey(list[i].id),
            conversation: list[i],
            selected: list[i].id == selectedId,
            compact: compact,
            onTap: () => onOpen(list[i].id),
          ),
        );
      },
    );
  }
}

/// Une ligne : avatar, nom, aperçu · heure, pastille si non lue (gras).
class ConversationTile extends ConsumerWidget {
  const ConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
    this.selected = false,
    this.compact = false,
  });

  final Conversation conversation;
  final VoidCallback onTap;
  final bool selected;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final uid = ref.watch(currentUidProvider) ?? '';
    final users = ref.watch(usersByIdProvider);
    final unread = conversation.isUnreadFor(uid);
    final avatar = ConversationAvatar(conversation: conversation, size: compact ? 52 : 56);
    return Material(
      color: selected ? colors.surface2 : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 20 : 16, vertical: 10),
          child: Row(
            children: [
              // Hero vers l'en-tête de la conversation (mobile seulement : sur
              // desktop la liste et la conversation sont sur la même page).
              compact ? avatar : Hero(tag: 'conv-avatar-${conversation.id}', child: avatar),
              const SizedBox(width: 12),
              Expanded(
                child: _TileTexts(
                  title: conversationTitle(conversation, users, uid),
                  preview: conversationPreview(context.l10n, conversation, users, uid),
                  time: shortTime(context.l10n, conversation.lastMessage?.createdAt),
                  unread: unread,
                  compact: compact,
                ),
              ),
              // La pastille apparaît / disparaît en fondu à la lecture.
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: unread
                    ? Container(
                        key: const ValueKey('dot'),
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.only(left: 8),
                        decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
                      )
                    : const SizedBox(key: ValueKey('none'), width: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TileTexts extends StatelessWidget {
  const _TileTexts({
    required this.title,
    required this.preview,
    required this.time,
    required this.unread,
    required this.compact,
  });

  final String title;
  final String preview;
  final String time;
  final bool unread;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final titleSize = compact ? 14.0 : 15.0;
    final previewSize = compact ? 12.0 : 13.5;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: titleSize, fontWeight: unread ? FontWeight.w700 : FontWeight.w500),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Flexible(
              child: Text(
                preview,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: previewSize,
                  color: unread ? colors.fg : colors.muted,
                  fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            if (time.isNotEmpty)
              Text(' · $time', style: TextStyle(fontSize: previewSize, color: colors.muted)),
          ],
        ),
      ],
    );
  }
}

/// Champ de recherche gris arrondi de la liste.
class ConversationSearchField extends ConsumerWidget {
  const ConversationSearchField({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SearchPill(
      hint: context.l10n.messagesSearchHint,
      compact: compact,
      // Garde la recherche en passant de la liste seule aux deux volets (desktop).
      initialValue: ref.read(conversationQueryProvider),
      onChanged: ref.read(conversationQueryProvider.notifier).set,
    );
  }
}

/// Champ de recherche « pilule » (liste des conversations, choix des personnes).
class SearchPill extends StatelessWidget {
  const SearchPill({
    super.key,
    required this.hint,
    required this.onChanged,
    this.compact = false,
    this.initialValue,
  });

  final String hint;
  final String? initialValue;
  final ValueChanged<String> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: TextStyle(fontSize: compact ? 14 : 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: colors.muted),
        prefixIcon: Icon(Icons.search, color: colors.muted, size: compact ? 18 : 22),
        filled: true,
        fillColor: colors.surface2,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: compact ? 10 : 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}
