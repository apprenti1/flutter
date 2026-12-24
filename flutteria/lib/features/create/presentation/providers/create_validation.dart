import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/usecases.dart';
import 'create_state.dart';

/// Règles de l'assistant, en fonctions pures (faciles à tester) :
/// nouveau spot (SPOT-03 à SPOT-08, anti-doublon SPOT-24), légende (POST-04),
/// et « peut-on passer à l'étape suivante ? ».

/// Erreurs du formulaire « nouveau spot ».
enum NewSpotIssue { titleTooShort, titleTooLong, category, location, descriptionTooLong, duplicate }

/// Longueur en caractères visibles (un emoji compte pour 1, comme le serveur).
int textLength(String s) => s.runes.length;

const int maxTitle = 80;
const int maxDescription = 2000;
const int maxCaption = 2200;
const int maxTags = 10;
const int maxTagLength = 30;

/// Spots existants à 50 m ou moins de la position choisie (SPOT-24).
List<SpotDistance> duplicatesFor(NewSpotForm form, List<Spot> spots) {
  final location = form.location;
  if (location == null) return const [];
  return nearbyDuplicates(spots, location.position);
}

/// Toutes les erreurs du nouveau spot, dans l'ordre d'affichage.
Set<NewSpotIssue> validateNewSpot(NewSpotForm form, List<Spot> spots) {
  final title = textLength(form.title.trim());
  return {
    if (title < 3) NewSpotIssue.titleTooShort,
    if (title > maxTitle) NewSpotIssue.titleTooLong,
    if (form.category == null) NewSpotIssue.category,
    if (form.location == null) NewSpotIssue.location,
    if (textLength(form.description) > maxDescription) NewSpotIssue.descriptionTooLong,
    if (!form.dupIgnored && duplicatesFor(form, spots).isNotEmpty) NewSpotIssue.duplicate,
  };
}

/// La légende dépasse-t-elle 2200 caractères ?
bool captionTooLong(String caption) => textLength(caption) > maxCaption;

/// Peut-on quitter l'étape [step] (bouton « Suivant » / « Publier ») ?
bool canLeaveStep(CreateState state, int step, List<Spot> spots) {
  final hasMedia = state.media.isNotEmpty && !state.checkingVideo;
  return switch (step) {
    1 || 2 => hasMedia,
    3 => switch (state.spotMode) {
      SpotMode.existing => state.selectedSpotId != null,
      SpotMode.newSpot => validateNewSpot(state.newSpot, spots).isEmpty,
      SpotMode.pick => false,
    },
    _ => hasMedia && canLeaveStep(state, 3, spots) && !captionTooLong(state.caption),
  };
}

/// Normalise un tag tapé : minuscules, sans `#`, lettres/chiffres/`_`/`-`
/// seulement, 30 caractères au plus (SPOT-08, comme la maquette).
String normalizeTagInput(String raw) {
  final cleaned = raw
      .trim()
      .toLowerCase()
      .replaceFirst(RegExp(r'^#+'), '')
      .replaceAll(RegExp(r'[^\p{L}\p{N}_-]', unicode: true), '');
  final runes = cleaned.runes.toList();
  return String.fromCharCodes(runes.take(maxTagLength));
}

/// Liste de l'étape 3 : sans recherche, les spots proches (1 km, 10 au plus,
/// POST-16) ou à défaut les 10 plus proches ; avec recherche, ceux dont le
/// nom ou l'adresse contient le texte, triés par distance.
List<SpotDistance> spotChoices(List<Spot> spots, GeoPosition position, String query) {
  final q = normalizeForSearch(query.trim());
  if (q.isEmpty) {
    final near = nearbySuggestions(spots, position);
    return near.isNotEmpty ? near : spotsByDistance(spots, position).take(10).toList();
  }
  return spotsByDistance(spots, position)
      .where((x) => normalizeForSearch(x.spot.title).contains(q) || normalizeForSearch(x.spot.address).contains(q))
      .toList();
}
