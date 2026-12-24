# Demandes de l'agent B (Spots & carte) à l'orchestrateur

## 1. Bandeau « proposition en attente » sur la page Spot (domaine)

La maquette affiche « Votre proposition de modification est en attente… » sur la page Spot.
Il faudrait une méthode dans `SuggestionRepository` (domaine, hors de ma zone) :

```dart
/// Mes propositions en attente sur ce spot (les règles exigent `authorId == uid` dans la requête).
Stream<bool> watchMyPendingFor(String spotId, String uid);
```

Implémentation : `col.editSuggestions.where('spotId', isEqualTo: spotId).where('authorId', isEqualTo: uid).where('status', isEqualTo: 'pending').limit(1).snapshots().map((s) => s.docs.isNotEmpty)` (index composite à ajouter).
En attendant, un second envoi est refusé par l'API (409) et l'erreur s'affiche sous le bouton du formulaire.

## 2. Providers réutilisables par la zone A (fil, Immersif)

Le signet et la note rapide du fil peuvent réutiliser `features/spot/presentation/providers/spot_providers.dart` :
`isFavoriteProvider(spotId)`, `toggleFavoriteProvider`, `myRatingProvider(spotId)`, `myRatingControllerProvider(spotId).notifier.rate(v)`,
et le widget `SpotBookmarkButton(spotId:)` (`widgets/spot_bookmark_button.dart`).

## 3. Signalement d'un spot

`SpotReportForm` appelle `reportRepositoryProvider.report(...)` (implémenté par la zone A). Dans mon worktree il lève encore `UnimplementedError` ; après la fusion, rien à faire.

## 4. Lien « Voir sur la carte »

`showSpotOnMap(context, ref, spot)` (`widgets/spot_mini_map.dart`) ouvre l'onglet Carte centré sur le spot avec l'aperçu ouvert. Les autres zones (menu « … » d'un post) peuvent l'appeler.
