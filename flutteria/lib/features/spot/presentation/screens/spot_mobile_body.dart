import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../domain/entities/entities.dart';
import '../widgets/spot_actions.dart';
import '../widgets/spot_header.dart';
import '../widgets/spot_mini_map.dart';
import '../widgets/spot_pending_banner.dart';
import '../widgets/spot_posts_section.dart';
import '../widgets/spot_rating_block.dart';
import 'spot_screen.dart';

/// Page Spot sur mobile (maquette `pages.spot`) : couverture, infos,
/// actions, mini-carte, notes, puis la grille de tous les posts.
class SpotMobileBody extends StatelessWidget {
  const SpotMobileBody({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SpotAppBar(spot: spot),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: SpotCover(spot: spot)),
            SliverToBoxAdapter(child: _SpotInfo(spot: spot)),
            SliverToBoxAdapter(child: SpotPendingBanner(spotId: spot.id)),
            SliverToBoxAdapter(child: SpotMobileActions(spot: spot)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              sliver: SliverToBoxAdapter(child: SpotMiniMap(spot: spot)),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(child: _SpotRatings(spot: spot)),
            ),
            SliverToBoxAdapter(child: Divider(height: 1, color: context.colors.line)),
            SliverToBoxAdapter(child: SpotPostsHeader(spotId: spot.id)),
            SpotPostsGrid(spotId: spot.id),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _SpotInfo extends StatelessWidget {
  const _SpotInfo({required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpotAddressLine(spot: spot),
          const SizedBox(height: 8),
          SpotRatingLine(spot: spot),
          const SizedBox(height: 10),
          SpotAbout(spot: spot),
          SpotCreator(spot: spot),
        ],
      ),
    );
  }
}

class _SpotRatings extends StatelessWidget {
  const _SpotRatings({required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SpotSectionTitle(context.l10n.spotRatingsTitle),
        RatingHistogram(spot: spot),
        const SizedBox(height: 16),
        MyRatingCard(spotId: spot.id),
      ],
    );
  }
}
