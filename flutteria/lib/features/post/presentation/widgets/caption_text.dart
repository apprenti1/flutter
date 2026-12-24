import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/spot_colors.dart';
import '../providers/post_providers.dart';

/// `#mot` ou `@pseudo` dans une légende (mêmes motifs que `text_extract.dart`).
final _tokenPattern = RegExp(r'([#@][\p{L}\p{N}_.-]+)', unicode: true);

/// Découpe un texte en morceaux : texte simple, `#tag` ou `@pseudo`.
/// Fonction pure, testée dans `caption_text_test.dart`.
List<({String text, bool token})> splitCaption(String text) {
  final parts = <({String text, bool token})>[];
  var start = 0;
  for (final m in _tokenPattern.allMatches(text)) {
    if (m.start > start) parts.add((text: text.substring(start, m.start), token: false));
    parts.add((text: m.group(0)!, token: true));
    start = m.end;
  }
  if (start < text.length) parts.add((text: text.substring(start), token: false));
  return parts;
}

/// Pseudo de l'auteur en gras + légende ; `#tags` et `@mentions` en couleur
/// et cliquables ; « plus » au-delà de 90 caractères (maquette).
class CaptionText extends ConsumerStatefulWidget {
  const CaptionText({super.key, required this.postId, this.maxChars = 90});

  final String postId;
  final int maxChars;

  @override
  ConsumerState<CaptionText> createState() => _CaptionTextState();
}

class _CaptionTextState extends ConsumerState<CaptionText> {
  bool _expanded = false;

  // Les reconnaisseurs de tap doivent être libérés : on les garde ici.
  final _recognizers = <TapGestureRecognizer>[];

  TapGestureRecognizer _tap(VoidCallback onTap) {
    final r = TapGestureRecognizer()..onTap = onTap;
    _recognizers.add(r);
    return r;
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _openToken(String token) {
    final word = token.substring(1).replaceAll(RegExp(r'\.+$'), '');
    if (token.startsWith('#')) {
      context.go(Uri(path: Routes.search, queryParameters: {'q': '#${word.toLowerCase()}'}).toString());
      return;
    }
    final users = ref.read(usersByIdProvider).values;
    final user = users.where((u) => u.handle == word.toLowerCase()).firstOrNull;
    if (user != null) context.openUser(user.uid);
  }

  @override
  Widget build(BuildContext context) {
    final caption = ref.watch(postByIdProvider(widget.postId).select((p) => p?.caption ?? ''));
    final author = ref.watch(authorOfPostProvider(widget.postId));
    final colors = context.colors;
    _disposeRecognizers();
    final long = caption.length > widget.maxChars;
    final text = long && !_expanded ? '${caption.substring(0, widget.maxChars).trimRight()}…' : caption;
    return Text.rich(
      TextSpan(
        style: TextStyle(color: colors.fg, fontSize: 14, height: 1.35),
        children: [
          if (author != null)
            TextSpan(
              text: '${author.label} ',
              style: const TextStyle(fontWeight: FontWeight.w600),
              recognizer: _tap(() => context.openUser(author.uid)),
            ),
          for (final part in splitCaption(text))
            part.token
                ? TextSpan(
                    text: part.text,
                    style: TextStyle(color: colors.primary, fontWeight: FontWeight.w500),
                    recognizer: _tap(() => _openToken(part.text)),
                  )
                : TextSpan(text: part.text),
          if (long && !_expanded)
            TextSpan(
              text: ' ${context.l10n.feedMore}',
              style: TextStyle(color: colors.muted),
              recognizer: _tap(() => setState(() => _expanded = true)),
            ),
        ],
      ),
    );
  }
}
