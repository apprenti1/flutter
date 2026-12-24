import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/spot_colors.dart';

/// Menu flottant de la barre du haut (thème, notifications, compte) : un
/// bouton qui ouvre un panneau libre sous lui. Le `MenuController` est un
/// petit état local ; [content] reçoit `close` pour se refermer après un choix.
class AdminPopover extends StatefulWidget {
  const AdminPopover({super.key, required this.anchor, required this.content, this.width = 288});

  /// Bouton : reçoit la fonction qui ouvre ou ferme le menu.
  final Widget Function(VoidCallback toggle) anchor;
  final Widget Function(VoidCallback close) content;
  final double width;

  @override
  State<AdminPopover> createState() => _AdminPopoverState();
}

class _AdminPopoverState extends State<AdminPopover> {
  final _controller = MenuController();

  void _toggle() => _controller.isOpen ? _controller.close() : _controller.open();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MenuAnchor(
      controller: _controller,
      alignmentOffset: const Offset(0, 8),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.bg),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(12),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(8)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: colors.line)),
        ),
      ),
      menuChildren: [SizedBox(width: widget.width, child: widget.content(_controller.close))],
      child: widget.anchor(_toggle),
    );
  }
}

/// Titre en petites capitales d'un popover.
class PopoverTitle extends StatelessWidget {
  const PopoverTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
    child: Text(
      text.toUpperCase(),
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: context.colors.muted),
    ),
  );
}

/// Bouton carré à bord fin de la barre du haut (36 px).
class TopBarBox extends StatelessWidget {
  const TopBarBox({super.key, required this.child, required this.onTap, this.tooltip});

  final Widget child;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final box = Material(
      color: colors.bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: colors.line)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Center(widthFactor: 1, heightFactor: 1, child: child)),
        ),
      ),
    );
    return tooltip == null ? box : Tooltip(message: tooltip!, child: box);
  }
}
