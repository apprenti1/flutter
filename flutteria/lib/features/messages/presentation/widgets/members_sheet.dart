import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/adaptive_sheet.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/message_rules.dart';
import '../providers/messages_providers.dart';

/// Ouvre la feuille des membres d'un groupe (maquette `openMembersSheet`).
Future<void> openMembersSheet(BuildContext context, WidgetRef ref, Conversation conversation) {
  final uid = ref.read(currentUidProvider) ?? '';
  final title = conversationTitle(conversation, ref.read(usersByIdProvider), uid);
  return showAdaptiveSheet<void>(
    context,
    title: title,
    builder: (_) => MembersSheet(conversation: conversation),
  );
}

/// Liste des participants (tap → profil) et bouton « Quitter le groupe ».
class MembersSheet extends ConsumerWidget {
  const MembersSheet({super.key, required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final uid = ref.watch(currentUidProvider);
    final users = ref.watch(usersByIdProvider);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Text(l10n.convMembers(conversation.participants.length),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: context.colors.muted)),
        const SizedBox(height: 8),
        for (final p in conversation.participants)
          _MemberTile(user: users[p], uid: p, isMe: p == uid),
        if (isGroupConversation(conversation)) ...[
          const Divider(height: 24),
          _LeaveButton(conversation: conversation),
        ],
      ],
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.user, required this.uid, required this.isMe});

  final AppUser? user;
  final String uid;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: context.colors.muted, fontWeight: FontWeight.w400);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: AppAvatar(url: user?.avatarUrl, size: 44),
      title: Text.rich(TextSpan(children: [
        TextSpan(text: user?.label ?? uid),
        if (isMe) TextSpan(text: ' (${context.l10n.convYouShort})', style: muted),
      ]), style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(user?.displayName ?? '', style: muted),
      onTap: () {
        Navigator.of(context).pop();
        context.openUser(uid);
      },
    );
  }
}

class _LeaveButton extends ConsumerWidget {
  const _LeaveButton({required this.conversation});

  final Conversation conversation;

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final uid = ref.read(currentUidProvider) ?? '';
    final name = conversationTitle(conversation, ref.read(usersByIdProvider), uid);
    final ok = await showConfirmDialog(context,
        title: l10n.convLeaveConfirmTitle(name),
        body: l10n.convLeaveConfirmBody,
        confirmLabel: l10n.convLeave,
        destructive: true);
    if (!ok || !context.mounted) return;
    try {
      await ref.read(leaveConversationProvider)(conversation.id);
      if (!context.mounted) return;
      // On garde le routeur et la messagerie avant de fermer la feuille.
      final router = GoRouter.of(context);
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.convLeft)));
      router.go(Routes.messages);
    } catch (error) {
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = context.colors.like;
    return TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: color),
      onPressed: () => _leave(context, ref),
      icon: const Icon(Icons.logout),
      label: Text(context.l10n.convLeave),
    );
  }
}
