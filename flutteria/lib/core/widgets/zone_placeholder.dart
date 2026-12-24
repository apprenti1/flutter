import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/spot_colors.dart';

/// Écran provisoire d'une zone pas encore livrée (remplacé par l'agent de la zone).
class ZonePlaceholder extends StatelessWidget {
  const ZonePlaceholder({super.key, required this.title, required this.zone, this.detail});

  final String title;
  final String zone;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      appBar: canPop ? AppBar(title: Text(title)) : null,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.construction_outlined, size: 48, color: context.colors.muted),
              const SizedBox(height: 12),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(context.l10n.commonTodoZone(zone), style: TextStyle(color: context.colors.muted)),
              if (detail != null) ...[
                const SizedBox(height: 4),
                Text(detail!, style: TextStyle(color: context.colors.muted)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
