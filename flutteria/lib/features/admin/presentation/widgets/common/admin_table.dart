// Table triable et paginée des écrans Spots, Posts et Utilisateurs (BO-07 à
// BO-09). Construite avec des Row/Column simples : en-têtes cliquables pour
// trier, lignes cliquables, pagination en pied de carte.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../domain/admin_rules.dart';
import 'admin_ui.dart';

/// Une colonne : libellé, largeur ([flex] ou [width] fixe), clé de tri.
class AdminColumn {
  const AdminColumn(this.label, {this.flex = 1, this.width, this.sortKey, this.numeric = false, this.end = false});

  final String label;
  final int flex;
  final double? width;

  /// `null` = colonne non triable.
  final String? sortKey;

  /// Nombre ou date : premier tri décroissant.
  final bool numeric;

  /// Aligné à droite.
  final bool end;
}

class AdminRow {
  const AdminRow({required this.cells, this.onTap, this.dimmed = false});
  final List<Widget> cells;
  final VoidCallback? onTap;

  /// Ligne grisée (post masqué).
  final bool dimmed;
}

class AdminTable extends StatelessWidget {
  const AdminTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.sortKey,
    required this.ascending,
    required this.onSort,
    required this.slice,
    required this.onPage,
    this.minWidth = 960,
  });

  final List<AdminColumn> columns;
  final List<AdminRow> rows;
  final String sortKey;
  final bool ascending;
  final void Function(String key, bool numeric) onSort;
  final PageSlice<Object?> slice;
  final ValueChanged<int> onPage;

  /// En dessous, la table défile horizontalement (tablette, téléphone).
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth < minWidth ? minWidth : constraints.maxWidth;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: width,
                  child: Column(
                    children: [
                      _HeaderRow(columns: columns, sortKey: sortKey, ascending: ascending, onSort: onSort),
                      for (final row in rows) _BodyRow(columns: columns, row: row),
                    ],
                  ),
                ),
              );
            },
          ),
          AdminPager(slice: slice, onPage: onPage),
        ],
      ),
    );
  }
}

/// Cellule à la bonne largeur et au bon alignement.
Widget _cell(AdminColumn column, Widget child) {
  final aligned = Align(alignment: column.end ? Alignment.centerRight : Alignment.centerLeft, child: child);
  final padded = Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: aligned);
  return column.width != null ? SizedBox(width: column.width, child: padded) : Expanded(flex: column.flex, child: padded);
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.columns, required this.sortKey, required this.ascending, required this.onSort});

  final List<AdminColumn> columns;
  final String sortKey;
  final bool ascending;
  final void Function(String key, bool numeric) onSort;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: 42,
      decoration: BoxDecoration(color: colors.surface, border: Border(bottom: BorderSide(color: colors.line))),
      child: Row(children: [for (final c in columns) _cell(c, _HeaderLabel(column: c, sortKey: sortKey, ascending: ascending, onSort: onSort))]),
    );
  }
}

class _HeaderLabel extends StatelessWidget {
  const _HeaderLabel({required this.column, required this.sortKey, required this.ascending, required this.onSort});

  final AdminColumn column;
  final String sortKey;
  final bool ascending;
  final void Function(String key, bool numeric) onSort;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final active = column.sortKey != null && column.sortKey == sortKey;
    final style = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
      color: active ? colors.fg : colors.muted,
    );
    final text = Text(column.label.toUpperCase(), style: style, overflow: TextOverflow.ellipsis);
    if (column.sortKey == null) return text;
    final icon = active ? (ascending ? Icons.arrow_upward : Icons.arrow_downward) : Icons.swap_vert;
    return Tooltip(
      message: context.l10n.adminSortBy(column.label),
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: () => onSort(column.sortKey!, column.numeric),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: text),
            const SizedBox(width: 4),
            Icon(icon, size: 14, color: active ? colors.fg : colors.muted.withValues(alpha: 0.5)),
          ],
        ),
      ),
    );
  }
}

class _BodyRow extends StatelessWidget {
  const _BodyRow({required this.columns, required this.row});

  final List<AdminColumn> columns;
  final AdminRow row;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: row.onTap,
        hoverColor: colors.surface,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
          child: DefaultTextStyle.merge(
            style: TextStyle(fontSize: 14, color: row.dimmed ? colors.muted : colors.fg),
            child: Row(children: [for (var i = 0; i < columns.length; i++) _cell(columns[i], row.cells[i])]),
          ),
        ),
      ),
    );
  }
}

/// « 1–8 sur 12 » et boutons de page.
class AdminPager extends StatelessWidget {
  const AdminPager({super.key, required this.slice, required this.onPage});

  final PageSlice<Object?> slice;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final end = (slice.start + adminPageSize).clamp(0, slice.total);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.adminPager(slice.start + 1, end, slice.total),
              style: TextStyle(color: colors.muted, fontSize: 14),
            ),
          ),
          IconButton(
            tooltip: l10n.adminPrev,
            icon: const Icon(Icons.chevron_left),
            onPressed: slice.page > 1 ? () => onPage(slice.page - 1) : null,
          ),
          for (var p = 1; p <= slice.pageCount; p++) _PageButton(page: p, selected: p == slice.page, onTap: () => onPage(p)),
          IconButton(
            tooltip: l10n.adminNext,
            icon: const Icon(Icons.chevron_right),
            onPressed: slice.page < slice.pageCount ? () => onPage(slice.page + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({required this.page, required this.selected, required this.onTap});
  final int page;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: selected ? colors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: SizedBox(
            width: 32,
            height: 32,
            child: Center(
              child: Text(
                '$page',
                style: TextStyle(fontWeight: FontWeight.w600, color: selected ? colors.onPrimary : colors.fg),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
