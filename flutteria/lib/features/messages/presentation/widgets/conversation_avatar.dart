import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/message_rules.dart';
import '../providers/messages_providers.dart';

/// Avatar d'une conversation : celui de l'autre personne (1-à-1) ou deux
/// avatars superposés (groupe), comme `convAvatar` de la maquette.
class ConversationAvatar extends ConsumerWidget {
  const ConversationAvatar({super.key, required this.conversation, this.size = 56});

  final Conversation conversation;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUidProvider);
    final users = ref.watch(usersByIdProvider);
    final others = conversation.participants.where((p) => p != uid).toList();
    if (!isGroupConversation(conversation) || others.length < 2) {
      final other = others.isEmpty ? uid : others.first;
      return AppAvatar(url: users[other]?.avatarUrl, size: size);
    }
    final small = size * 0.7;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Positioned(top: 0, left: 0, child: AppAvatar(url: users[others[0]]?.avatarUrl, size: small)),
          Positioned(
            bottom: 0,
            right: 0,
            // Liseré de la couleur du fond, comme `border-2 border-bg`.
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.bg, width: 2),
              ),
              child: AppAvatar(url: users[others[1]]?.avatarUrl, size: small - 4),
            ),
          ),
        ],
      ),
    );
  }
}
