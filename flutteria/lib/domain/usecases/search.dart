const _accents = {
  'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ã': 'a', 'å': 'a',
  'ç': 'c',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
  'ñ': 'n',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
  'ý': 'y', 'ÿ': 'y', 'œ': 'oe', 'æ': 'ae',
};

/// Normalisation de recherche (SEARCH-02) : trim, minuscules, sans accents.
/// `"  Café "` → `"cafe"`.
String normalizeForSearch(String input) {
  final lower = input.trim().toLowerCase();
  final buffer = StringBuffer();
  for (final char in lower.split('')) {
    buffer.write(_accents[char] ?? char);
  }
  return buffer.toString();
}

/// Vrai si un mot de [text] commence par [query] (SEARCH-03, SEARCH-05).
bool anyWordStartsWith(String text, String query) {
  final q = normalizeForSearch(query);
  if (q.isEmpty) return false;
  final t = normalizeForSearch(text);
  if (t.startsWith(q)) return true;
  return t.split(RegExp(r'[\s\-_.,]+')).any((w) => w.startsWith(q));
}
