import 'package:material_ui/material_ui.dart';

import 'breakpoints.dart';

/// Ouvre une feuille : bottom sheet sur mobile, dialogue centré sur desktop
/// (comme les maquettes). [builder] construit le contenu seul (sans Scaffold).
///
/// ```dart
/// await showAdaptiveSheet<void>(context, title: l10n.commonShare, builder: (_) => const ShareSheet());
/// ```
Future<T?> showAdaptiveSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? title,
  double maxWidth = 520,
}) {
  if (context.isDesktop) {
    return showDialog<T>(
      context: context,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: MediaQuery.sizeOf(context).height * 0.85),
          child: _SheetBody(title: title, builder: builder, showClose: true),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
    builder: (context) => Padding(
      // Remonte la feuille au-dessus du clavier.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: _SheetBody(title: title, builder: builder, showClose: false),
    ),
  );
}

class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.title, required this.builder, required this.showClose});

  final String? title;
  final WidgetBuilder builder;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null || showClose)
          Padding(
            padding: EdgeInsets.fromLTRB(16, showClose ? 8 : 0, 4, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title ?? '',
                    textAlign: showClose ? TextAlign.start : TextAlign.center,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                if (showClose)
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
              ],
            ),
          ),
        Flexible(child: builder(context)),
      ],
    );
  }
}
