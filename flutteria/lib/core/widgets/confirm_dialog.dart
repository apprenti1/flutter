import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/spot_colors.dart';

/// Dialogue de confirmation (déconnexion, suppression, BO-11).
/// Retourne `true` si l'utilisateur confirme.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  String? body,
  String? confirmLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => ConfirmDialog(
      title: title,
      body: body,
      confirmLabel: confirmLabel,
      destructive: destructive,
    ),
  );
  return result ?? false;
}

class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    this.body,
    this.confirmLabel,
    this.destructive = false,
  });

  final String title;
  final String? body;
  final String? confirmLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(title),
      content: body == null ? null : Text(body!),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(foregroundColor: context.colors.fg),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: destructive ? TextButton.styleFrom(foregroundColor: context.colors.like) : null,
          child: Text(confirmLabel ?? l10n.commonConfirm),
        ),
      ],
    );
  }
}
