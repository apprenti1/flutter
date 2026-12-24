/// Moyenne des notes au dixième, arrondi « demi-supérieur » (décision 3,
/// identique à `Math.round(x * 10) / 10` de data.js).
///
/// Calcul en entiers pour éviter les erreurs de flottants :
/// 17 / 4 = 4,25 → 4,3 ; 5 / 4 = 1,25 → 1,3. Aucun vote → 0.
double ratingAverage(int sum, int count) {
  if (count <= 0) return 0;
  // round(sum * 10 / count) en demi-supérieur = floor((2 * sum * 10 + count) / (2 * count))
  final tenths = (20 * sum + count) ~/ (2 * count);
  return tenths / 10;
}

/// Somme des barres de la répartition (vaut `ratingCount`, NOTE-12).
int histogramTotal(Map<int, int> histogram) =>
    histogram.values.fold(0, (total, n) => total + n);

/// Part (0 à 1) de la note [stars] dans la répartition, pour la largeur des barres.
double histogramShare(Map<int, int> histogram, int stars) {
  final total = histogramTotal(histogram);
  return total == 0 ? 0 : (histogram[stars] ?? 0) / total;
}
