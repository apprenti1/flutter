import 'package:material_ui/material_ui.dart';

import '../theme/spot_colors.dart';
import 'network_media.dart';

/// Avatar rond, avec l'anneau dégradé de la palette si [ring] (style « story »).
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.url, this.size = 32, this.ring = false, this.onTap});

  final String? url;
  final double size;
  final bool ring;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget avatar = ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: NetworkMedia(url: url, fallbackIcon: Icons.person),
      ),
    );
    if (ring) {
      // Anneau dégradé + liseré de la couleur du fond, comme `.story-ring`.
      avatar = Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: colors.ringGradient),
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(shape: BoxShape.circle, color: colors.bg),
          child: avatar,
        ),
      );
    }
    return onTap == null ? avatar : GestureDetector(onTap: onTap, child: avatar);
  }
}
