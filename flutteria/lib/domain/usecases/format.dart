/// Distance lisible : moins d'1 km → mètres entiers, sinon km à 1 décimale
/// avec le séparateur de la langue (GEO-05 : `1,2` en FR, `1.2` en EN).
///
/// Retourne la valeur seule ; le texte « à … km » vient de l'ARB.
({String value, bool meters}) formatDistance(double km, String languageCode) {
  if (km < 1) return (value: (km * 1000).round().toString(), meters: true);
  final fixed = km.toStringAsFixed(1);
  return (value: languageCode == 'fr' ? fixed.replaceAll('.', ',') : fixed, meters: false);
}

/// Grand nombre lisible : 1520 → `1 520` (fr) / `1,520` (en), comme la maquette.
String formatCount(int n, String languageCode) {
  final digits = n.abs().toString();
  final sep = languageCode == 'fr' ? '\u202f' : ',';
  final buffer = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(sep);
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Note moyenne affichée avec 1 décimale (`4,6` en FR).
String formatRating(double value, String languageCode) {
  final fixed = value.toStringAsFixed(1);
  return languageCode == 'fr' ? fixed.replaceAll('.', ',') : fixed;
}

/// Durée d'une vidéo : 75 s → `1:15`.
String formatDuration(Duration d) {
  final minutes = d.inMinutes;
  final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
