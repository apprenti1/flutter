// Briques visuelles du back-office (maquette admin.html) : carte, en-tête de
// page, contrôle segmenté, boutons, pastilles colorées, état vide.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../domain/entities/entities.dart';
import 'admin_format.dart';

/// Page du back-office : marges, largeur max 1440 et défilement vertical.
class AdminPage extends StatelessWidget {
  const AdminPage({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1440),
        child: ListView(
          padding: EdgeInsets.all(wide ? 32 : 16),
          children: children,
        ),
      ),
    );
  }
}

/// Carte à bord fin et coins arrondis (`rounded-2xl border bg-bg`).
class AdminCard extends StatelessWidget {
  const AdminCard({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.borderColor});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? colors.line),
      ),
      padding: padding,
      child: child,
    );
  }
}

/// Titre de page, sous-titre et actions à droite.
class AdminPageHeader extends StatelessWidget {
  const AdminPageHeader({super.key, required this.title, required this.subtitle, this.trailing = const []});

  final String title;
  final String subtitle;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: 16,
        runSpacing: 12,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(fontSize: 14, color: context.colors.muted)),
            ],
          ),
          if (trailing.isNotEmpty) Wrap(spacing: 8, runSpacing: 8, children: trailing),
        ],
      ),
    );
  }
}

/// Titre de section dans une carte.
class AdminSectionTitle extends StatelessWidget {
  const AdminSectionTitle(this.text, {super.key, this.bottom = 12});

  final String text;
  final double bottom;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: bottom),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
  );
}

/// Un onglet d'un [AdminSegmented].
class SegmentItem<T> {
  const SegmentItem(this.value, this.label, {this.count, this.icon});
  final T value;
  final String label;
  final int? count;
  final IconData? icon;
}

/// Contrôle segmenté de la maquette (onglets de filtre avec compteur).
class AdminSegmented<T> extends StatelessWidget {
  const AdminSegmented({super.key, required this.items, required this.value, required this.onChanged, this.expand = false});

  final List<SegmentItem<T>> items;
  final T value;
  final ValueChanged<T> onChanged;

  /// Onglets de même largeur sur toute la ligne.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final buttons = [
      for (final item in items)
        _SegmentButton(item: item, selected: item.value == value, onTap: () => onChanged(item.value)),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [for (final b in buttons) expand ? Expanded(child: b) : b],
      ),
    );
  }
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({required this.item, required this.selected, required this.onTap});

  final SegmentItem<T> item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = selected ? colors.fg : colors.muted;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? colors.bg : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        elevation: selected ? 1 : 0,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (item.icon != null) ...[Icon(item.icon, size: 16, color: fg), const SizedBox(width: 6)],
                Text(item.label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: fg)),
                if (item.count != null) ...[const SizedBox(width: 6), _CountPill(item.count!, selected)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill(this.count, this.selected);
  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: selected ? colors.primary : colors.surface2,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        '$count',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? colors.onPrimary : colors.fg),
      ),
    );
  }
}

enum AdminButtonKind { primary, ghost, danger }

/// Bouton de la maquette : plein (primaire), contour (ghost) ou rouge (danger).
class AdminButton extends StatelessWidget {
  const AdminButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.kind = AdminButtonKind.ghost,
    this.tooltip,
  });

  final String label;
  final IconData? icon;

  /// `null` = désactivé (affiché à 40 %, avec [tooltip] pour expliquer pourquoi).
  final VoidCallback? onPressed;
  final AdminButtonKind kind;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (bg, fg, border) = switch (kind) {
      AdminButtonKind.primary => (colors.primary, colors.onPrimary, colors.primary),
      AdminButtonKind.ghost => (colors.bg, colors.fg, colors.line),
      AdminButtonKind.danger => (colors.like.withValues(alpha: 0.1), colors.like, colors.like.withValues(alpha: 0.4)),
    };
    final button = Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: border)),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: 17, color: fg), const SizedBox(width: 6)],
                Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 14)),
              ],
            ),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

/// Petit bouton icône des lignes de table (Modifier, Fusionner, Supprimer…).
class AdminIconButton extends StatelessWidget {
  const AdminIconButton({super.key, required this.icon, required this.tooltip, this.onPressed, this.danger = false});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: 19),
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      color: context.colors.muted,
      hoverColor: (danger ? context.colors.like : context.colors.fg).withValues(alpha: 0.08),
    );
  }
}

/// Teinte des pastilles (`TONE` dans la maquette).
enum Tone { ok, danger, warn, info, muted }

/// Pastille arrondie colorée avec icône facultative.
class ToneChip extends StatelessWidget {
  const ToneChip({super.key, required this.label, this.tone = Tone.info, this.icon, this.strike = false});

  final String label;
  final Tone tone;
  final IconData? icon;
  final bool strike;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (bg, fg) = switch (tone) {
      Tone.ok => (colors.primary.withValues(alpha: 0.15), context.primaryInk),
      Tone.danger => (colors.like.withValues(alpha: 0.1), colors.like),
      Tone.warn => (colors.star.withValues(alpha: 0.2), colors.fg),
      Tone.info => (colors.surface2, colors.fg),
      Tone.muted => (colors.surface2, colors.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 4)],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: fg,
                decoration: strike ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RoleBadge extends StatelessWidget {
  const RoleBadge(this.role, {super.key});
  final UserRole role;

  @override
  Widget build(BuildContext context) => ToneChip(
    label: roleLabel(context.l10n, role),
    tone: switch (role) {
      UserRole.admin => Tone.ok,
      UserRole.moderator => Tone.warn,
      UserRole.user => Tone.muted,
    },
    icon: switch (role) {
      UserRole.admin => Icons.verified_user,
      UserRole.moderator => Icons.shield_outlined,
      UserRole.user => Icons.person,
    },
  );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final UserStatus status;

  @override
  Widget build(BuildContext context) => status == UserStatus.suspended
      ? ToneChip(label: context.l10n.adminStatusSuspended, tone: Tone.danger, icon: Icons.block)
      : ToneChip(label: context.l10n.adminStatusActive, tone: Tone.ok, icon: Icons.check_circle);
}

/// Visible / Masqué, avec un fondu quand l'état change.
class VisibilityBadge extends StatelessWidget {
  const VisibilityBadge({super.key, required this.hidden});
  final bool hidden;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 200),
    child: hidden
        ? ToneChip(key: const ValueKey('h'), label: context.l10n.adminBadgeHidden, tone: Tone.danger, icon: Icons.visibility_off)
        : ToneChip(key: const ValueKey('v'), label: context.l10n.adminBadgeVisible, tone: Tone.ok, icon: Icons.visibility),
  );
}

class ReportStatusBadge extends StatelessWidget {
  const ReportStatusBadge(this.status, {super.key});
  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (status) {
      ReportStatus.open => ToneChip(label: l10n.adminRStatusOpen, tone: Tone.warn),
      ReportStatus.resolved => ToneChip(label: l10n.adminRStatusResolved, tone: Tone.ok),
      ReportStatus.dismissed => ToneChip(label: l10n.adminRStatusDismissed, tone: Tone.muted),
    };
  }
}

/// État vide de la maquette : rond gris avec icône, titre, aide et action.
class AdminEmpty extends StatelessWidget {
  const AdminEmpty({super.key, required this.icon, required this.title, this.hint = '', this.action});

  final IconData icon;
  final String title;
  final String hint;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Column(
        children: [
          CircleAvatar(radius: 32, backgroundColor: colors.surface2, child: Icon(icon, size: 30, color: colors.muted)),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
          if (hint.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(hint, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: colors.muted)),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

/// État vide « Aucun résultat » avec « Réinitialiser les filtres ».
class AdminFilteredEmpty extends StatelessWidget {
  const AdminFilteredEmpty({super.key, required this.onReset});
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminCard(
      padding: EdgeInsets.zero,
      child: AdminEmpty(
        icon: Icons.search,
        title: l10n.adminEmptyFiltered,
        hint: l10n.adminEmptyFilteredHint,
        action: AdminButton(label: l10n.adminResetFilters, icon: Icons.refresh, onPressed: onReset),
      ),
    );
  }
}

/// Icône grise suivie d'un nombre (j'aime, commentaires).
class IconCount extends StatelessWidget {
  const IconCount({super.key, required this.icon, required this.count});
  final IconData icon;
  final int count;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: muted),
        const SizedBox(width: 4),
        Text('$count', style: TextStyle(fontSize: 14, color: muted)),
      ],
    );
  }
}
