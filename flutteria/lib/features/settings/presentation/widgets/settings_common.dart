import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/spot_colors.dart';

/// Titre de section mobile en petites capitales grises (« APPARENCE »).
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, letterSpacing: 1.2, color: context.colors.muted),
      ),
    );
  }
}

/// Titre de section desktop : grand titre + description grise.
class SettingsTitle extends StatelessWidget {
  const SettingsTitle({super.key, required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(description, style: TextStyle(fontSize: 13.5, color: context.colors.muted)),
      ],
    );
  }
}

/// Bloc arrondi avec un trait entre chaque ligne (`divide-y` de la maquette).
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final line = context.colors.line;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, color: line),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Ligne cliquable d'un [SettingsGroup] : icône, libellé, élément de droite.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  /// Couleur du texte et de l'icône (rouge pour « Se déconnecter »).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Text(label, style: TextStyle(fontSize: 15, color: color,
                    fontWeight: color == null ? FontWeight.w400 : FontWeight.w600)),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
