import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/interaction_providers.dart';
import 'guarded_action.dart';

/// Une destination : conversation existante ou personne sans conversation.
class _Recipient {
  const _Recipient({required this.key, required this.label, this.avatarUrl, this.conversationId, this.userId, this.group = false});

  final String key;
  final String label;
  final String? avatarUrl;
  final String? conversationId;
  final String? userId;
  final bool group;
}

/// Conversations récentes (8), puis les personnes sans conversation 1-à-1
/// (maquette `openShareSheet`). Toucher une destination envoie le message
/// `postId`/`spotId` (SHARE-06) ; la toucher à nouveau ouvre la conversation.
class ShareTargetsRow extends ConsumerStatefulWidget {
  const ShareTargetsRow({super.key, this.postId, this.spotId});

  final String? postId;
  final String? spotId;

  @override
  ConsumerState<ShareTargetsRow> createState() => _ShareTargetsRowState();
}

class _ShareTargetsRowState extends ConsumerState<ShareTargetsRow> {
  /// Destination → conversation où le message est parti.
  final _sent = ValueNotifier<Map<String, String>>(const {});

  @override
  void dispose() {
    _sent.dispose();
    super.dispose();
  }

  List<_Recipient> _recipients(String me) {
    final users = {for (final u in ref.watch(allUsersProvider).value ?? const <AppUser>[]) u.uid: u};
    final convs = (ref.watch(myConversationsProvider).value ?? const <Conversation>[]).take(8).toList();
    final direct = {for (final c in convs) if (!c.isGroup) c.otherParticipant(me)};
    return [
      for (final c in convs)
        _Recipient(
          key: c.id,
          conversationId: c.id,
          group: c.isGroup,
          label: c.isGroup ? (c.name ?? context.l10n.shareGroup) : _firstName(users[c.otherParticipant(me)]),
          avatarUrl: c.isGroup ? null : users[c.otherParticipant(me)]?.avatarUrl,
        ),
      for (final u in users.values)
        if (u.uid != me && !u.isSuspended && !direct.contains(u.uid))
          _Recipient(key: u.uid, userId: u.uid, label: _firstName(u), avatarUrl: u.avatarUrl),
    ];
  }

  String _firstName(AppUser? u) => (u?.displayName ?? '').split(' ').first;

  Future<void> _tap(_Recipient r) async {
    final done = _sent.value[r.key];
    if (done != null) {
      Navigator.of(context).pop();
      context.openConversation(done);
      return;
    }
    final message = widget.postId != null ? MessageDraft.post(widget.postId!) : MessageDraft.spot(widget.spotId!);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final convId = await guarded(
      context,
      () => ref.read(postActionsProvider).sendToConversation(conversationId: r.conversationId, userId: r.userId, message: message),
    );
    if (convId == null || !mounted) return;
    _sent.value = {..._sent.value, r.key: convId};
    // Le routeur reste valable après la fermeture de la feuille (toast « Voir »).
    final router = GoRouter.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.shareSentTo(r.label)),
        action: SnackBarAction(
          label: l10n.shareView,
          onPressed: () {
            if (mounted) Navigator.of(context).pop(); // la feuille est encore ouverte
            router.go(Routes.conversation(convId));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUidProvider) ?? '';
    final recipients = _recipients(me);
    if (recipients.isEmpty) {
      return Text(context.l10n.shareNoTargets, style: TextStyle(color: context.colors.muted));
    }
    return SizedBox(
      height: 96,
      child: ValueListenableBuilder(
        valueListenable: _sent,
        builder: (context, sent, _) => ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: recipients.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, i) => _RecipientTile(
            recipient: recipients[i],
            sent: sent.containsKey(recipients[i].key),
            onTap: () => _tap(recipients[i]),
          ),
        ),
      ),
    );
  }
}

class _RecipientTile extends StatelessWidget {
  const _RecipientTile({required this.recipient, required this.sent, required this.onTap});

  final _Recipient recipient;
  final bool sent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        width: 68,
        child: Column(
          children: [
            recipient.group
                ? CircleAvatar(radius: 28, backgroundColor: colors.surface2, child: Icon(Icons.group, color: colors.fg))
                : AppAvatar(url: recipient.avatarUrl, size: 56),
            const SizedBox(height: 6),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                sent ? context.l10n.shareSent : recipient.label,
                key: ValueKey(sent),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: sent ? colors.primary : colors.fg, fontWeight: sent ? FontWeight.w600 : null),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
