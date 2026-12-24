import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/adaptive_sheet.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/follow_providers.dart';
import 'follow_button.dart';

/// Liste des abonnés ou des abonnements de [uid] (FOLLOW-06).
Future<void> showFollowList(BuildContext context, {required String uid, required bool followers}) {
  final l10n = context.l10n;
  return showAdaptiveSheet<void>(
    context,
    title: followers ? l10n.profileFollowersTitle : l10n.profileFollowingTitle,
    builder: (sheet) => _FollowList(uid: uid, followers: followers, profileContext: context),
  );
}

class _FollowList extends ConsumerWidget {
  const _FollowList({required this.uid, required this.followers, required this.profileContext});

  final String uid;
  final bool followers;

  /// Contexte de la page Profil : la navigation se fait depuis la page, pas la feuille.
  final BuildContext profileContext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(followers ? followersProvider(uid) : followingProvider(uid));
    return AsyncValueView<List<Follow>>(
      value: value,
      data: (follows) {
        if (follows.isEmpty) {
          return EmptyState(
            icon: Icons.people_outline,
            message: followers ? l10n.profileNoFollowers : l10n.profileNoFollowing,
          );
        }
        // Abonnés : on montre qui suit ; abonnements : qui est suivi.
        final uids = [for (final f in follows) followers ? f.followerId : f.followedId];
        return ListView(
          shrinkWrap: true,
          children: [
            for (final other in uids)
              UserRow(
                uid: other,
                onTap: () {
                  Navigator.of(context).pop();
                  profileContext.openUser(other);
                },
              ),
          ],
        );
      },
    );
  }
}

/// Ligne d'utilisateur : avatar, pseudo, nom, bouton S'abonner.
/// Utilisée par la liste d'abonnés et la recherche d'utilisateurs.
class UserRow extends ConsumerWidget {
  const UserRow({super.key, required this.uid, required this.onTap, this.subtitle});

  final String uid;
  final VoidCallback onTap;

  /// Texte sous le pseudo ; par défaut le nom affiché.
  final String? subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider(uid)).value;
    if (user == null) return const SizedBox(height: 64);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Row(
                children: [
                  AppAvatar(url: user.avatarUrl, size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.label, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                        Text(subtitle ?? user.displayName, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12.5, color: context.colors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          FollowButton(uid: uid),
        ],
      ),
    );
  }
}
