/// Hashtags d'une légende (POST-14) : `#mot` (lettres, chiffres, `_`, `-`),
/// en minuscules, sans doublon, dans l'ordre d'apparition, 30 au plus.
///
/// `"Golden #Hour à #paris #hour"` → `["hour", "paris"]`.
List<String> extractHashtags(String text) =>
    _extract(text, RegExp(r'#([\p{L}\p{N}_-]+)', unicode: true), 30);

/// Pseudos mentionnés (POST-13) : `@pseudo` (`[a-z0-9._]`), en minuscules,
/// sans doublon, 10 au plus. Le serveur garde ceux qui existent.
/// Un point final (`@elias.`) est de la ponctuation, pas du pseudo.
List<String> extractMentions(String text) =>
    _extract(text, RegExp(r'@([A-Za-z0-9._]{3,30})'), 10, trimDots: true);

List<String> _extract(String text, RegExp pattern, int max, {bool trimDots = false}) {
  final result = <String>[];
  for (final match in pattern.allMatches(text)) {
    var word = match.group(1)!.toLowerCase();
    if (trimDots) word = word.replaceAll(RegExp(r'\.+$'), '');
    if (trimDots && word.length < 3) continue;
    if (!result.contains(word)) result.add(word);
    if (result.length == max) break;
  }
  return result;
}
