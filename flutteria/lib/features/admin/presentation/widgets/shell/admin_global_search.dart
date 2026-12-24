// Recherche globale de la barre du haut (maquette `renderSearch`) : spots,
// posts et utilisateurs, 5 résultats par groupe, flèches et Entrée.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/widgets/category_chip.dart';
import '../../../../../core/widgets/network_media.dart';
import '../../../../../data/providers.dart';
import '../../../domain/admin_rules.dart';
import '../../providers/admin_providers.dart';
import '../admin_openers.dart';
import '../common/admin_fields.dart';
import '../common/admin_format.dart';

/// Champ de recherche globale : son focus est partagé pour le raccourci Ctrl K.
final adminSearchFocusProvider = Provider<FocusNode>((ref) {
  final node = FocusNode(debugLabel: 'admin-search');
  ref.onDispose(node.dispose);
  return node;
});

enum _Kind { spot, post, user }

/// Un résultat : type, id, image, titre, sous-titre.
class _Result {
  const _Result(this.kind, this.id, this.image, this.title, this.subtitle);
  final _Kind kind;
  final String id;
  final String? image;
  final String title;
  final String subtitle;
}

class AdminGlobalSearch extends ConsumerStatefulWidget {
  const AdminGlobalSearch({super.key});

  @override
  ConsumerState<AdminGlobalSearch> createState() => _AdminGlobalSearchState();
}

class _AdminGlobalSearchState extends ConsumerState<AdminGlobalSearch> {
  final _controller = TextEditingController();
  final _overlay = OverlayPortalController();
  final _link = LayerLink();
  int _index = 0;

  FocusNode get _focus => ref.read(adminSearchFocusProvider);

  @override
  void initState() {
    super.initState();
    _focus.addListener(_sync);
  }

  @override
  void dispose() {
    _focus.removeListener(_sync);
    _controller.dispose();
    super.dispose();
  }

  /// Affiche la liste quand le champ a le focus et du texte.
  void _sync() {
    final show = _focus.hasFocus && _controller.text.trim().isNotEmpty;
    show ? _overlay.show() : _overlay.hide();
    setState(() {});
  }

  List<_Result> _results() {
    final q = _controller.text.trim();
    if (q.length < 2) return const [];
    final l10n = context.l10n;
    final spots = ref.read(allSpotsProvider).value ?? const [];
    final spotsById = ref.read(spotsByIdProvider);
    final posts = ref.read(adminPostsProvider).value ?? const [];
    final users = ref.read(allUsersProvider).value ?? const [];
    final usersById = ref.read(adminUsersByIdProvider);
    return [
      for (final s in spots.where((s) => matchesQuery(q, [s.title, s.address, ...s.tags])).take(5))
        _Result(_Kind.spot, s.id, s.coverUrl, s.title, '${categoryLabel(l10n, s.category)} · ${s.address}'),
      for (final p in posts
          .where((p) => matchesQuery(q, [p.caption, spotsById[p.spotId]?.title ?? '', usersById[p.authorId]?.handle ?? '']))
          .take(5))
        _Result(_Kind.post, p.id, p.thumbnailUrl, p.caption,
            '@${usersById[p.authorId]?.handle ?? p.authorName} · ${spotsById[p.spotId]?.title ?? ''}'),
      for (final u in users.where((u) => matchesQuery(q, [u.displayName, u.handle])).take(5))
        _Result(_Kind.user, u.uid, u.avatarUrl, u.displayName, '@${u.handle} · ${roleLabel(l10n, u.role)}'),
    ];
  }

  void _open(_Result r) {
    _controller.clear();
    _focus.unfocus();
    switch (r.kind) {
      case _Kind.spot:
        openSpotEditor(context, r.id);
      case _Kind.post:
        openPostPreview(context, r.id);
      case _Kind.user:
        openUserDrawer(context, r.id);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event, List<_Result> results) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      _controller.clear();
      _focus.unfocus();
      return KeyEventResult.handled;
    }
    if (results.isEmpty) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.arrowDown) setState(() => _index = (_index + 1) % results.length);
    if (key == LogicalKeyboardKey.arrowUp) setState(() => _index = (_index - 1 + results.length) % results.length);
    if (key == LogicalKeyboardKey.enter) _open(results[_index.clamp(0, results.length - 1)]);
    return key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.enter
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final results = _results();
    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _overlay,
        overlayChildBuilder: (_) => _ResultsPanel(
          link: _link,
          query: _controller.text.trim(),
          results: results,
          index: _index,
          onOpen: _open,
        ),
        child: Focus(
          onKeyEvent: (node, event) => _onKey(node, event, results),
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            onChanged: (_) {
              _index = 0;
              _sync();
            },
            style: const TextStyle(fontSize: 14),
            decoration: adminInputDecoration(
              context,
              hint: context.l10n.adminSearchPlaceholder,
              prefixIcon: Icon(Icons.search, size: 20, color: context.colors.muted),
              suffix: const _KbdHint(),
            ).copyWith(fillColor: context.colors.surface),
          ),
        ),
      ),
    );
  }
}

class _KbdHint extends StatelessWidget {
  const _KbdHint();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 10),
    child: Align(
      widthFactor: 1,
      heightFactor: 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          border: Border.all(color: context.colors.line),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text('Ctrl K', style: TextStyle(fontSize: 11, color: context.colors.muted)),
      ),
    ),
  );
}

class _ResultsPanel extends StatelessWidget {
  const _ResultsPanel({
    required this.link,
    required this.query,
    required this.results,
    required this.index,
    required this.onOpen,
  });

  final LayerLink link;
  final String query;
  final List<_Result> results;
  final int index;
  final ValueChanged<_Result> onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final message = query.length < 2 ? l10n.adminSearchHint : (results.isEmpty ? l10n.adminSearchEmpty(query) : null);
    return CompositedTransformFollower(
      link: link,
      targetAnchor: Alignment.bottomLeft,
      offset: const Offset(0, 6),
      child: Align(
        alignment: Alignment.topLeft,
        // Un clic dans la liste compte comme « dans le champ » : il ne lui
        // retire pas le focus avant d'ouvrir le résultat.
        child: TextFieldTapRegion(
          child: Material(
          elevation: 16,
          color: colors.bg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: colors.line)),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: 360, maxWidth: 448, maxHeight: MediaQuery.sizeOf(context).height * 0.7),
            child: message != null
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(message, style: TextStyle(color: colors.muted)),
                  )
                : _ResultsList(results: results, index: index, onOpen: onOpen),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList({required this.results, required this.index, required this.onOpen});

  final List<_Result> results;
  final int index;
  final ValueChanged<_Result> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final headers = {_Kind.spot: l10n.adminSearchSpots, _Kind.post: l10n.adminSearchPosts, _Kind.user: l10n.adminSearchUsers};
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(8),
      children: [
        for (var i = 0; i < results.length; i++) ...[
          if (i == 0 || results[i - 1].kind != results[i].kind)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
              child: Text(
                headers[results[i].kind]!.toUpperCase(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: context.colors.muted),
              ),
            ),
          _ResultTile(result: results[i], highlighted: i == index, onTap: () => onOpen(results[i])),
        ],
      ],
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.result, required this.highlighted, required this.onTap});
  final _Result result;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final round = result.kind == _Kind.user;
    return ListTile(
      dense: true,
      selected: highlighted,
      selectedTileColor: context.colors.surface2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(round ? 18 : 8),
        child: SizedBox.square(dimension: 36, child: NetworkMedia(url: result.image)),
      ),
      title: Text(result.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(result.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: onTap,
    );
  }
}
