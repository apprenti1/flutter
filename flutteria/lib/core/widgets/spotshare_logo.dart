import 'package:material_ui/material_ui.dart';

import '../theme/spot_colors.dart';

/// Logo texte « SpotShare » en écriture manuscrite comme la maquette.
///
/// Police « Grand Hotel » si elle est déclarée dans pubspec.yaml (famille
/// `GrandHotel`) ; sinon repli en italique gras.
class SpotShareLogo extends StatelessWidget {
  const SpotShareLogo({super.key, this.size = 30, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      'SpotShare',
      style: TextStyle(
        fontFamily: 'GrandHotel',
        fontFamilyFallback: const ['cursive'],
        fontSize: size,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w600,
        color: color ?? context.colors.fg,
        height: 1.1,
      ),
    );
  }
}
