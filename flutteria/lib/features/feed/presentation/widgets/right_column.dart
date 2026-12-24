import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/utils/distance_text.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../data/providers.dart';
import '../../../../domain/usecases/format.dart';
import '../../../post/presentation/widgets/follow_button.dart';
import '../providers/feed_providers.dart';

/// Colonne de droite de l'accueil desktop (≥ 1200 px, maquette
/// `renderRightColumn`) : mini-profil, spots populaires, suggestions, pied.
class FeedRightColumn extends StatelessWidget {
  const FeedRightColumn({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(fontSize: 12, color: context.colors.muted);
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 40, 24, 24),
      children: [
        const _MiniProfile(),
        const SizedBox(height: 24),
        const _SuggestedSpots(),
        const SizedBox(height: 24),
        const _SuggestedPeople(),
        const SizedBox(height: 24),
        GestureDetector(onTap: () => context.openSettings(), child: Text(context.l10n.feedLanguageLine, style: muted)),
        const SizedBox(height: 12),
        Text(context.l10n.feedCopyright, style: muted),
      ],
    );
  }
}

class _MiniProfile extends ConsumerWidget {
  const _MiniProfile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider).value;
    if (me == null) return const SizedBox.shrink();
    return _Line(
      leading: AppAvatar(url: me.avatarUrl, size: 44, ring: true),
      title: me.label,
      subtitle: me.displayName,
      action: Text(context.l10n.feedViewProfile, style: _link(context)),
      onTap: () => context.openUser(me.uid),
    );
  }
}

class _SuggestedSpots extends ConsumerWidget {
  const _SuggestedSpots();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spots = ref.watch(suggestedSpotsProvider);
    if (spots.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Column(
      children: [
        _Title(text: l10n.feedSuggestedSpots, action: l10n.commonSeeAll, onAction: () => context.go(Routes.map)),
        for (final e in spots)
          _Line(
            leading: AppAvatar(url: e.spot.coverUrl, size: 44),
            title: e.spot.title,
            subtitle: '${distanceText(l10n, e.km)} · ★ ${formatRating(e.spot.ratingAverage, context.languageCode)}',
            action: Text(l10n.commonSee, style: _link(context)),
            onTap: () => context.openSpot(e.spot.id),
          ),
      ],
    );
  }
}

class _SuggestedPeople extends ConsumerWidget {
  const _SuggestedPeople();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(suggestedPeopleProvider);
    if (people.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        _Title(text: context.l10n.feedSuggestedPeople),
        for (final u in people)
          _Line(
            leading: AppAvatar(url: u.avatarUrl, size: 36),
            title: u.label,
            subtitle: u.bio,
            action: FollowButton(uid: u.uid, label: u.label),
            onTap: () => context.openUser(u.uid),
          ),
      ],
    );
  }
}

TextStyle _link(BuildContext context) =>
    TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.primary);

class _Title extends StatelessWidget {
  const _Title({required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(text, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: context.colors.muted))),
          if (action != null)
            GestureDetector(onTap: onAction, child: Text(action!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

/// Ligne : image ronde, titre et sous-titre, action à droite.
class _Line extends StatelessWidget {
  const _Line({required this.leading, required this.title, required this.subtitle, required this.action, required this.onTap});

  final Widget leading;
  final String title;
  final String subtitle;
  final Widget action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                  if (subtitle.isNotEmpty)
                    Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: context.colors.muted)),
                ],
              ),
            ),
            action,
          ],
        ),
      ),
    );
  }
}
