import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/spot_providers.dart';
import '../widgets/spot_actions.dart';
import '../widgets/spot_header.dart';
import '../widgets/spot_mini_map.dart';
import '../widgets/spot_pending_banner.dart';
import '../widgets/spot_posts_section.dart';
import '../widgets/spot_rating_block.dart';
import 'spot_screen.dart';

/// Page Spot sur desktop (maquette `renderSpotPage`) : grande couverture,
/// barre d'actions, « À propos » + notes à gauche, carte à droite, posts.
class SpotDesktopBody extends StatelessWidget {
  const SpotDesktopBody({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  sliver: SliverToBoxAdapter(child: _DesktopTop(spot: spot)),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                  sliver: SliverToBoxAdapter(child: _DesktopColumns(spot: spot)),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Divider(height: 1, color: context.colors.line),
                  ),
                ),
                SliverToBoxAdapter(child: SpotPostsHeader(spotId: spot.id, desktop: true)),
                SpotPostsGrid(spotId: spot.id),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopTop extends StatelessWidget {
  const _DesktopTop({required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: () => context.canPop() ? context.pop() : null,
          icon: const Icon(Icons.arrow_back, size: 18),
          label: Text(l10n.commonBack),
        ),
        const SizedBox(height: 8),
        SpotCover(
          spot: spot,
          height: 300,
          radius: 16,
          footer: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: SpotAddressLine(spot: spot, color: Colors.white, fontSize: 13),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [SpotRatingLine(spot: spot), SpotCreator(spot: spot, prefix: l10n.spotAddedBy)],
        ),
        const SizedBox(height: 14),
        SpotDesktopActions(spot: spot),
        _EditRightsNote(spotId: spot.id),
        SpotPendingBanner(spotId: spot.id, padding: const EdgeInsets.only(top: 10)),
      ],
    );
  }
}

/// « Vous êtes administrateur : vos modifications s'appliquent directement. »
class _EditRightsNote extends ConsumerWidget {
  const _EditRightsNote({required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spot = ref.watch(spotProvider(spotId)).value;
    final me = ref.watch(currentUserProvider).value;
    if (!ref.watch(canEditSpotProvider(spotId)) || spot == null || me == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final muted = context.colors.muted;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Icon(Icons.verified_user_outlined, size: 14, color: muted),
          const SizedBox(width: 6),
          Text(
            spot.authorId == me.uid ? l10n.spotEditDirectAuthor : l10n.spotEditDirectMod,
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _DesktopColumns extends StatelessWidget {
  const _DesktopColumns({required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (spot.description.isNotEmpty || spot.tags.isNotEmpty) ...[
                SpotSectionTitle(l10n.spotAbout, upper: true),
                SpotAbout(spot: spot),
                const SizedBox(height: 12),
              ],
              SpotSectionTitle(l10n.spotRatingsTitle, upper: true),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: colors.line),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    RatingHistogram(spot: spot, showCounts: true),
                    const SizedBox(height: 16),
                    MyRatingCard(spotId: spot.id, compact: true),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),
        Expanded(flex: 2, child: SpotLocationCard(spot: spot)),
      ],
    );
  }
}
