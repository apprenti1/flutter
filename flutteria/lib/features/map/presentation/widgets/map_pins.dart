import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../domain/entities/entities.dart';

// ============================================================================
// Éléments graphiques de la carte (comme `pinIcon`, `.map-cluster`, `userIcon`
// et `signetIcon` de la maquette), partagés par la Carte, la mini-carte de la
// page Spot et le formulaire de modification.
// ============================================================================

/// `false` dans les tests de widgets : pas de tuiles réseau à charger.
final mapTilesEnabledProvider = Provider<bool>((ref) => true);

/// Fond OpenStreetMap, sans clé (GEO-07).
class OsmTiles extends ConsumerWidget {
  const OsmTiles({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(mapTilesEnabledProvider)) return const SizedBox.shrink();
    return TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'fr.hainu.flutteria',
      maxNativeZoom: 19,
    );
  }
}

/// Mention obligatoire des contributeurs OSM.
class OsmAttribution extends StatelessWidget {
  const OsmAttribution({super.key});

  @override
  Widget build(BuildContext context) => SimpleAttributionLayer.singleLink(
    text: '© OpenStreetMap',
    textStyle: const TextStyle(fontSize: 11, color: Color(0xFF0B76D1)),
    backgroundColor: const Color(0xCCFFFFFF),
  );
}

/// Taille des épingles de spot (le point d'ancrage est la pointe, en bas).
const double spotPinSize = 52;

/// Épingle d'un spot : vignette ronde de la couverture, pointe en bas et
/// pastille de catégorie. [selected] l'agrandit et colore son contour.
class SpotPin extends StatelessWidget {
  const SpotPin({super.key, required this.spot, this.selected = false});

  final Spot spot;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final border = selected ? colors.like : colors.primary;
    return AnimatedScale(
      scale: selected ? 1.15 : 1,
      alignment: Alignment.bottomCenter,
      duration: const Duration(milliseconds: 200),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            bottom: 0,
            child: CustomPaint(size: const Size(14, 9), painter: _PointerPainter(border)),
          ),
          Container(
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: border,
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2))],
            ),
            child: ClipOval(child: NetworkMedia(url: spot.coverUrl, fallbackIcon: categoryIcon(spot.category))),
          ),
          Positioned(right: 0, top: 26, child: _CategoryBadge(category: spot.category, color: border)),
        ],
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.category, required this.color});

  final Category category;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Icon(categoryIcon(category), size: 11, color: Colors.white),
    );
  }
}

/// Petit triangle sous l'épingle.
class _PointerPainter extends CustomPainter {
  const _PointerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PointerPainter old) => old.color != color;
}

/// Bulle de regroupement (GEO-06) : couverture du premier spot dans un anneau
/// dégradé, et le nombre de spots dans une pastille.
class ClusterBubble extends StatelessWidget {
  const ClusterBubble({super.key, required this.coverUrl, required this.count});

  final String? coverUrl;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 52,
          height: 52,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: colors.ringGradient,
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2))],
          ),
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
            child: ClipOval(child: NetworkMedia(url: coverUrl, fallbackIcon: Icons.place)),
          ),
        ),
        Positioned(
          right: -6,
          top: -6,
          child: Container(
            constraints: const BoxConstraints(minWidth: 22),
            height: 22,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Text(
              '$count',
              style: TextStyle(color: colors.onPrimary, fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

/// Point bleu de ma position.
class UserDot extends StatelessWidget {
  const UserDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF1E88E5),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x551E88E5), blurRadius: 8, spreadRadius: 4)],
      ),
    );
  }
}

/// Repère de carte (« signet », GEO-14) : goutte rouge avec un signet blanc.
class BookmarkPin extends StatelessWidget {
  const BookmarkPin({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.colors.like;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 2))],
          ),
          child: const Icon(Icons.bookmark, color: Colors.white, size: 20),
        ),
        CustomPaint(size: const Size(14, 10), painter: _PointerPainter(color)),
      ],
    );
  }
}
