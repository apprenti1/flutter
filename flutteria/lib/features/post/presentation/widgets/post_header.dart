import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/utils/distance_text.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/pending_sync_badge.dart';
import '../../../../data/providers.dart';
import '../providers/post_providers.dart';
import 'post_menu_sheet.dart';
import 'post_texts.dart';
import '../../../create/presentation/providers/create_providers.dart' show pendingSpotTitlesProvider;

/// En-tête d'un post : avatar, pseudo, badge « en attente », nom du spot
/// cliquable avec la distance (FEED-10, GEO-05), menu « … ».
class PostHeader extends ConsumerWidget {
  const PostHeader({super.key, required this.postId, this.showMenu = true, this.showTime = false});

  final String postId;
  final bool showMenu;

  /// Desktop : « • il y a 4 h » après le pseudo.
  final bool showTime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final author = ref.watch(authorOfPostProvider(postId));
    final spotId = ref.watch(postByIdProvider(postId).select((p) => p?.spotId));
    final pending = ref.watch(postByIdProvider(postId).select((p) => p?.pendingSync ?? false));
    if (author == null || spotId == null) return const SizedBox(height: 58);
    final colors = context.colors;
    return SizedBox(
      height: 58,
      child: Row(
        children: [
          const SizedBox(width: 12),
          AppAvatar(url: author.avatarUrl, size: 32, ring: true, onTap: () => context.openUser(author.uid)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: GestureDetector(
                        onTap: () => context.openUser(author.uid),
                        child: Text(author.label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      ),
                    ),
                    if (showTime) ...[
                      Text('  •  ', style: TextStyle(color: colors.muted, fontSize: 12)),
                      PostTimeAgo(postId: postId, style: TextStyle(color: colors.muted, fontSize: 13)),
                    ],
                    if (pending) ...[const SizedBox(width: 6), const PendingSyncBadge()],
                  ],
                ),
                const SizedBox(height: 2),
                SpotLink(spotId: spotId, showDistance: true),
              ],
            ),
          ),
          if (showMenu)
            IconButton(
              tooltip: context.l10n.feedMoreOptions,
              icon: const Icon(Icons.more_horiz),
              onPressed: () => openPostMenu(context, postId),
            ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

/// « 📍 Rue Dénoyez · à 1,1 km » : ouvre la page Spot.
class SpotLink extends ConsumerWidget {
  const SpotLink({super.key, required this.spotId, this.showDistance = false, this.trailing, this.fontSize = 12.5});

  final String spotId;
  final bool showDistance;

  /// Texte gris après le nom (ex. la catégorie).
  final String? trailing;
  final double fontSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Un spot créé hors ligne n'est pas encore dans Firestore : nom pris dans la file.
    final title =
        ref.watch(spotsByIdProvider.select((m) => m[spotId]?.title)) ??
        ref.watch(pendingSpotTitlesProvider.select((m) => m[spotId])) ??
        '';
    final km = showDistance ? ref.watch(spotDistanceKmProvider(spotId)) : null;
    final colors = context.colors;
    final extra = [if (km != null) distanceText(context.l10n, km), ?trailing];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.openSpot(spotId),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_on, size: fontSize + 2, color: colors.primary),
          const SizedBox(width: 3),
          Flexible(
            child: Text(title, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600)),
          ),
          for (final e in extra)
            Text(' · $e', style: TextStyle(fontSize: fontSize, color: colors.muted)),
        ],
      ),
    );
  }
}
