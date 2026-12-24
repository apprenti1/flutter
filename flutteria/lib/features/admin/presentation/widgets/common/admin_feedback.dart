// Retours du back-office : toasts, exécution d'une action avec gestion
// d'erreur, boîte de confirmation (motif, case « je comprends ») et tiroir.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/errors/failure_message.dart';
import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import 'admin_fields.dart';
import 'admin_ui.dart';

/// Toast sombre en bas à droite (maquette `toast()`), fermé après 4,5 s.
void showAdminToast(BuildContext context, String message, {IconData icon = Icons.check_circle, Tone tone = Tone.ok}) {
  final colors = context.colors;
  final iconColor = switch (tone) {
    Tone.danger => colors.like,
    Tone.warn => colors.star,
    _ => colors.bg,
  };
  final width = MediaQuery.sizeOf(context).width;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: width > 520 ? 380 : null,
        backgroundColor: colors.fg,
        duration: const Duration(milliseconds: 4500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        showCloseIcon: true,
        closeIconColor: colors.bg,
        content: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: TextStyle(color: colors.bg, fontWeight: FontWeight.w500))),
          ],
        ),
      ),
    );
}

/// Lance une action ; en cas de succès, toast [success] ; en cas d'échec,
/// toast d'erreur traduit (403 rôle, 409 conflit, hors ligne…). Renvoie `true`
/// si l'action a réussi.
Future<bool> runAdminAction(
  BuildContext context,
  Future<void> Function() action, {
  String Function()? success,
  IconData icon = Icons.check_circle,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    if (context.mounted && success != null) showAdminToast(context, success(), icon: icon);
    return true;
  } catch (error) {
    if (context.mounted) {
      showAdminToast(context, failureMessage(context.l10n, error), icon: Icons.error_outline, tone: Tone.danger);
    } else {
      messenger.hideCurrentSnackBar();
    }
    return false;
  }
}

/// Motif à saisir dans une [AdminConfirmDialog].
class ReasonSpec {
  const ReasonSpec({required this.label, this.required = true, this.presets = const []});
  final String label;

  /// Obligatoire : 3 caractères minimum (maquette `ad.reason_required`).
  final bool required;
  final List<String> presets;
}

/// Ouvre la boîte de confirmation. Renvoie `null` si annulée, sinon le motif
/// saisi (chaîne vide s'il n'y en a pas).
Future<String?> showAdminConfirm(
  BuildContext context, {
  required String title,
  String body = '',
  Widget? extra,
  IconData icon = Icons.help_outline,
  bool destructive = false,
  String? confirmLabel,
  ReasonSpec? reason,
  String? ack,
}) => showDialog<String>(
  context: context,
  builder: (_) => AdminConfirmDialog(
    title: title,
    body: body,
    extra: extra,
    icon: icon,
    destructive: destructive,
    confirmLabel: confirmLabel ?? context.l10n.commonConfirm,
    reason: reason,
    ack: ack,
  ),
);

/// Confirmation des actions sensibles (BO-11) : icône, texte, motif
/// facultatif avec motifs types, case « je comprends » pour une suppression.
class AdminConfirmDialog extends StatefulWidget {
  const AdminConfirmDialog({
    super.key,
    required this.title,
    required this.body,
    this.extra,
    required this.icon,
    required this.destructive,
    required this.confirmLabel,
    this.reason,
    this.ack,
  });

  final String title;
  final String body;
  final Widget? extra;
  final IconData icon;
  final bool destructive;
  final String confirmLabel;
  final ReasonSpec? reason;
  final String? ack;

  @override
  State<AdminConfirmDialog> createState() => _AdminConfirmDialogState();
}

class _AdminConfirmDialogState extends State<AdminConfirmDialog> {
  final _reason = TextEditingController();
  bool _acknowledged = false;

  @override
  void initState() {
    super.initState();
    // Le bouton Confirmer se (dés)active à chaque frappe.
    _reason.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  bool get _valid =>
      (widget.reason == null || !widget.reason!.required || _reason.text.trim().length >= 3) &&
      (widget.ack == null || _acknowledged);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Dialog(
      backgroundColor: colors.bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 448),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DialogHeading(widget: widget),
                    if (widget.reason != null) _ReasonField(spec: widget.reason!, controller: _reason),
                    if (widget.ack != null)
                      _AckBox(text: widget.ack!, value: _acknowledged, onChanged: (v) => setState(() => _acknowledged = v)),
                  ],
                ),
              ),
            ),
            _DialogFooter(
              confirmLabel: widget.confirmLabel,
              destructive: widget.destructive,
              onConfirm: _valid ? () => Navigator.of(context).pop(_reason.text.trim()) : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogHeading extends StatelessWidget {
  const _DialogHeading({required this.widget});
  final AdminConfirmDialog widget;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = widget.destructive ? colors.like : colors.primary;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: accent.withValues(alpha: 0.12),
          child: Icon(widget.icon, color: widget.destructive ? colors.like : colors.fg),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              if (widget.body.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(widget.body, style: TextStyle(fontSize: 14, color: colors.muted)),
              ],
              if (widget.extra != null) ...[const SizedBox(height: 8), widget.extra!],
            ],
          ),
        ),
      ],
    );
  }
}

class _ReasonField extends StatelessWidget {
  const _ReasonField({required this.spec, required this.controller});
  final ReasonSpec spec;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: spec.label,
              style: const TextStyle(fontWeight: FontWeight.w600),
              children: [
                if (!spec.required)
                  TextSpan(text: ' (${l10n.adminOptional})', style: TextStyle(fontWeight: FontWeight.w400, color: context.colors.muted)),
              ],
            ),
          ),
          if (spec.presets.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final p in spec.presets)
                  ActionChip(label: Text(p, style: const TextStyle(fontSize: 12)), onPressed: () => controller.text = p),
              ],
            ),
          ],
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            autofocus: true,
            maxLines: 3,
            maxLength: 300,
            decoration: adminInputDecoration(context, helperText: spec.required ? l10n.adminReasonRequired : null),
          ),
        ],
      ),
    );
  }
}

class _AckBox extends StatelessWidget {
  const _AckBox({required this.text, required this.value, required this.onChanged});
  final String text;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final like = context.colors.like;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: like.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: like.withValues(alpha: 0.4)),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: (v) => onChanged(v ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: like,
        title: Text(text, style: const TextStyle(fontSize: 14)),
      ),
    );
  }
}

class _DialogFooter extends StatelessWidget {
  const _DialogFooter({required this.confirmLabel, required this.destructive, required this.onConfirm});
  final String confirmLabel;
  final bool destructive;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(color: colors.surface, border: Border(top: BorderSide(color: colors.line))),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: 8,
        runSpacing: 8,
        children: [
          AdminButton(label: context.l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
          AdminButton(
            label: confirmLabel,
            kind: destructive ? AdminButtonKind.danger : AdminButtonKind.primary,
            onPressed: onConfirm,
          ),
        ],
      ),
    );
  }
}

/// Panneau latéral qui glisse depuis la droite (fiche spot, fiche utilisateur).
/// [canClose] peut demander confirmation (modifications non enregistrées).
Future<T?> showAdminDrawer<T>(BuildContext context, {required WidgetBuilder builder, String? label}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: label ?? MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: context.colors.fg.withValues(alpha: 0.45),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (context, _, _) {
      final width = MediaQuery.sizeOf(context).width;
      return Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: width < 580 ? width : 580,
          height: double.infinity,
          child: Material(color: context.colors.bg, elevation: 16, child: SafeArea(child: builder(context))),
        ),
      );
    },
    transitionBuilder: (context, animation, _, child) => SlideTransition(
      position: Tween(begin: const Offset(1, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: animation, curve: const Cubic(0.2, 0.8, 0.2, 1))),
      child: child,
    ),
  );
}

/// En-tête de tiroir ou de modale : icône, titre, sous-titre, fermer.
class AdminLayerHeader extends StatelessWidget {
  const AdminLayerHeader({super.key, required this.title, this.subtitle, this.icon, this.onClose});

  final String title;
  final String? subtitle;
  final IconData? icon;

  /// Par défaut : `Navigator.pop`.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
      child: Row(
        children: [
          if (icon != null) ...[
            CircleAvatar(radius: 18, backgroundColor: colors.surface2, child: Icon(icon, size: 19, color: colors.fg)),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                if (subtitle != null)
                  Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: colors.muted)),
              ],
            ),
          ),
          IconButton(
            tooltip: context.l10n.commonClose,
            icon: const Icon(Icons.close),
            onPressed: onClose ?? () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}
