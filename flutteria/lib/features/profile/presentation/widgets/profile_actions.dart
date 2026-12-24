import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/adaptive_sheet.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import 'edit_profile_sheet.dart';
import 'follow_button.dart';

/// Mon profil : « Modifier le profil » et « Paramètres ».
class OwnProfileButtons extends StatelessWidget {
  const OwnProfileButtons({super.key, this.compact = false});

  /// Desktop : boutons à la taille de leur texte, à côté du pseudo.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final buttons = [
      _GreyButton(label: l10n.profileEdit, onPressed: () => showEditProfileSheet(context)),
      _GreyButton(label: l10n.navSettings, icon: compact ? Icons.settings_outlined : null, onPressed: context.openSettings),
    ];
    return _ButtonRow(compact: compact, children: buttons);
  }
}

/// Profil d'un autre : S'abonner / Abonné, Message (et le drapeau sur desktop).
class OtherProfileButtons extends ConsumerWidget {
  const OtherProfileButtons({super.key, required this.uid, this.compact = false});

  final String uid;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return _ButtonRow(
      compact: compact,
      children: [
        FollowButton(uid: uid, expanded: true),
        _GreyButton(
          label: l10n.commonMessage,
          icon: compact ? Icons.chat_bubble_outline : null,
          onPressed: () => openDirectConversation(context, ref, uid),
        ),
        if (compact)
          IconButton(
            tooltip: l10n.profileReportUser,
            icon: const Icon(Icons.flag_outlined),
            onPressed: () => showReportUserSheet(context, ref, uid),
          ),
      ],
    );
  }
}

/// Mobile : boutons de même largeur ; desktop : à la suite.
class _ButtonRow extends StatelessWidget {
  const _ButtonRow({required this.compact, required this.children});

  final bool compact;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (compact) return Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: children);
    return Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}

class _GreyButton extends StatelessWidget {
  const _GreyButton({required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: 36,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          backgroundColor: colors.surface2,
          foregroundColor: colors.fg,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        onPressed: onPressed,
        icon: icon == null ? null : Icon(icon, size: 16),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

/// « Message » : crée (ou retrouve) la conversation 1-à-1 puis l'ouvre (MSG-12).
Future<void> openDirectConversation(BuildContext context, WidgetRef ref, String uid) async {
  try {
    final id = await ref.read(conversationRepositoryProvider).create([uid]);
    if (context.mounted) context.openConversation(id);
  } catch (error) {
    if (context.mounted) showErrorSnackBar(context, error);
  }
}

/// Menu « ⋯ » du profil d'un autre (`openUserMenu` de la maquette).
Future<void> showUserMenu(BuildContext context, WidgetRef ref, String uid) {
  final l10n = context.l10n;
  final user = ref.read(userProvider(uid)).value;
  return showAdaptiveSheet<void>(
    context,
    title: user == null ? null : '@${user.label}',
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const Icon(Icons.chat_bubble_outline),
          title: Text(l10n.commonMessage),
          onTap: () {
            Navigator.of(sheet).pop();
            openDirectConversation(context, ref, uid);
          },
        ),
        ListTile(
          leading: const Icon(Icons.ios_share),
          title: Text(l10n.profileShare),
          onTap: () {
            Navigator.of(sheet).pop();
            if (user != null) {
              SharePlus.instance.share(ShareParams(text: l10n.profileShareText(user.displayName, user.label)));
            }
          },
        ),
        ListTile(
          leading: Icon(Icons.flag_outlined, color: context.colors.like),
          title: Text(l10n.profileReportUser, style: TextStyle(color: context.colors.like)),
          onTap: () {
            Navigator.of(sheet).pop();
            showReportUserSheet(context, ref, uid);
          },
        ),
        const SizedBox(height: 8),
      ],
    ),
  );
}

/// Signaler un utilisateur : choix du motif puis `POST /reports` (MOD-08).
Future<void> showReportUserSheet(BuildContext context, WidgetRef ref, String uid) {
  final l10n = context.l10n;
  final reasons = {
    ReportReason.spam: l10n.coreReportReasonSpam,
    ReportReason.inappropriate: l10n.coreReportReasonInappropriate,
    ReportReason.other: l10n.coreReportReasonOther,
  };
  Future<void> send(ReportReason reason) async {
    try {
      await ref.read(reportRepositoryProvider).report(
        ReportDraft(targetType: ReportTargetType.user, targetId: uid, reason: reason),
      );
      if (context.mounted) showInfoSnackBar(context, l10n.profileReported);
    } catch (error) {
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  return showAdaptiveSheet<void>(
    context,
    title: l10n.profileReportTitle,
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final entry in reasons.entries)
          ListTile(
            title: Text(entry.value),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(sheet).pop();
              send(entry.key);
            },
          ),
        const SizedBox(height: 8),
      ],
    ),
  );
}
