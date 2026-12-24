// Champs de saisie du back-office : recherche avec loupe et liste déroulante.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/spot_colors.dart';

/// Décoration commune des champs (`.field` de la maquette).
InputDecoration adminInputDecoration(
  BuildContext context, {
  String? hint,
  Widget? prefixIcon,
  String? errorText,
  String? helperText,
  Widget? suffix,
}) {
  final colors = context.colors;
  OutlineInputBorder border(Color c, [double w = 1]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c, width: w));
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: colors.muted, fontSize: 14),
    prefixIcon: prefixIcon,
    suffixIcon: suffix,
    errorText: errorText,
    helperText: helperText,
    helperMaxLines: 2,
    errorMaxLines: 2,
    isDense: true,
    filled: true,
    fillColor: colors.bg,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: border(colors.line),
    enabledBorder: border(colors.line),
    focusedBorder: border(colors.primary, 2),
    errorBorder: border(colors.like),
    focusedErrorBorder: border(colors.like, 2),
  );
}

/// Champ de recherche avec loupe. Garde son propre contrôleur (état local de
/// saisie) et prévient [onChanged] à chaque frappe.
class AdminSearchField extends StatefulWidget {
  const AdminSearchField({super.key, required this.hint, required this.value, required this.onChanged, this.width = 320});

  final String hint;
  final String value;
  final ValueChanged<String> onChanged;
  final double width;

  @override
  State<AdminSearchField> createState() => _AdminSearchFieldState();
}

class _AdminSearchFieldState extends State<AdminSearchField> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(AdminSearchField old) {
    super.didUpdateWidget(old);
    // Filtres réinitialisés de l'extérieur : on vide aussi le champ.
    if (widget.value != _controller.text) _controller.text = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        style: const TextStyle(fontSize: 14),
        decoration: adminInputDecoration(
          context,
          hint: widget.hint,
          prefixIcon: Icon(Icons.search, size: 20, color: context.colors.muted),
        ),
      ),
    );
  }
}

/// Liste déroulante compacte (`select.field`).
class AdminDropdown<T> extends StatelessWidget {
  const AdminDropdown({super.key, required this.value, required this.items, required this.onChanged, this.label});

  final T value;
  final List<(T, String)> items;
  final ValueChanged<T>? onChanged;

  /// Libellé lu par les lecteurs d'écran.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.line),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isDense: false,
            borderRadius: BorderRadius.circular(12),
            style: TextStyle(fontSize: 14, color: colors.fg),
            dropdownColor: colors.bg,
            items: [for (final (v, l) in items) DropdownMenuItem(value: v, child: Text(l))],
            onChanged: onChanged == null ? null : (v) => v == null ? null : onChanged!(v),
          ),
        ),
      ),
    );
  }
}
