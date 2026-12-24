import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/format.dart';
import '../providers/follow_providers.dart';
import 'follow_list_sheet.dart';
import 'profile_actions.dart';

/// En-tête mobile (`renderProfile` de mobile.html) : avatar à anneau, 4
/// statistiques, nom + badge de rôle, bio, puis les boutons.
class MobileProfileHeader extends ConsumerWidget {
  const MobileProfileHeader({super.key, required this.uid, required this.isMe});

  final String uid;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider(uid)).value;
    if (user == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAvatar(url: user.avatarUrl, size: 78, ring: true),
              const SizedBox(width: 12),
              Expanded(child: ProfileStats(user: user)),
            ],
          ),
          const SizedBox(height: 12),
          _NameLine(user: user),
          if (user.bio.isNotEmpty) Text(user.bio, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 12),
          isMe ? const OwnProfileButtons() : OtherProfileButtons(uid: uid),
        ],
      ),
    );
  }
}

/// En-tête desktop (`renderProfile` de desktop.html) : grand avatar à gauche,
/// pseudo + boutons, statistiques en ligne, nom, bio, date d'inscription.
class DesktopProfileHeader extends ConsumerWidget {
  const DesktopProfileHeader({super.key, required this.uid, required this.isMe});

  final String uid;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider(uid)).value;
    if (user == null) return const SizedBox.shrink();
    final created = user.createdAt;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
      child: Row(
        children: [
          AppAvatar(url: user.avatarUrl, size: 140, ring: true),
          const SizedBox(width: 56),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(user.label, style: const TextStyle(fontSize: 20)),
                    if (isMe) const OwnProfileButtons(compact: true) else OtherProfileButtons(uid: uid, compact: true),
                  ],
                ),
                const SizedBox(height: 20),
                ProfileStats(user: user, inline: true),
                const SizedBox(height: 20),
                _NameLine(user: user),
                if (user.bio.isNotEmpty) Text(user.bio, style: const TextStyle(fontSize: 14)),
                if (created != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      context.l10n.profileMemberSince(DateFormat.yMMMMd(context.languageCode).format(created)),
                      style: TextStyle(fontSize: 12, color: context.colors.muted),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Nom affiché + badge Admin / Modérateur.
class _NameLine extends StatelessWidget {
  const _NameLine({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(user.displayName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
        if (user.role != UserRole.user) ...[const SizedBox(width: 8), RoleBadge(role: user.role)],
      ],
    );
  }
}

/// Pastille « 🛡 Admin » ou « 🛡 Modérateur ».
class RoleBadge extends StatelessWidget {
  const RoleBadge({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = context.colors.primary;
    final label = role == UserRole.admin ? l10n.coreRoleAdmin : l10n.coreRoleModerator;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_user, size: 14, color: primary),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: primary)),
        ],
      ),
    );
  }
}

/// Les 4 statistiques (FOLLOW-05) ; abonnés et abonnements ouvrent la liste (FOLLOW-06).
class ProfileStats extends StatelessWidget {
  const ProfileStats({super.key, required this.user, this.inline = false});

  final AppUser user;

  /// Desktop : « 3 posts   2 spots créés… » sur une ligne.
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.languageCode;
    final stats = [
      _Stat(value: formatCount(user.postCount, lang), label: l10n.profilePosts, inline: inline),
      _Stat(value: formatCount(user.spotCount, lang), label: l10n.profileSpotsCreated, inline: inline),
      _FollowerStat(uid: user.uid, inline: inline),
      _Stat(
        value: formatCount(user.followingCount, lang),
        label: l10n.profileFollowing,
        inline: inline,
        onTap: () => showFollowList(context, uid: user.uid, followers: false),
      ),
    ];
    if (inline) return Wrap(spacing: 40, runSpacing: 8, children: stats);
    return Row(children: [for (final s in stats) Expanded(child: s)]);
  }
}

/// Le compteur d'abonnés écoute le contrôleur d'abonnement : il change en même
/// temps que le bouton, sans reconstruire le reste de l'en-tête.
class _FollowerStat extends ConsumerWidget {
  const _FollowerStat({required this.uid, required this.inline});

  final String uid;
  final bool inline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(followerCountProvider(uid));
    return _Stat(
      value: formatCount(count, context.languageCode),
      label: context.l10n.profileFollowers,
      inline: inline,
      onTap: () => showFollowList(context, uid: uid, followers: true),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.inline, this.onTap});

  final String value;
  final String label;
  final bool inline;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final number = Text(value, style: TextStyle(fontSize: inline ? 16 : 17, fontWeight: FontWeight.w700));
    final text = Text(label, style: TextStyle(fontSize: inline ? 16 : 12.5), maxLines: 1, overflow: TextOverflow.ellipsis);
    final child = inline
        ? Row(mainAxisSize: MainAxisSize.min, children: [number, const SizedBox(width: 5), text])
        // Sur mobile, le libellé rétrécit au lieu d'être coupé (« spots créés »).
        : Column(mainAxisSize: MainAxisSize.min, children: [number, FittedBox(fit: BoxFit.scaleDown, child: text)]);
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(8), child: child);
  }
}
