# Demandes de la zone A (Fil & posts)

## Zone C (création)
- Les posts en attente de synchronisation sont lus dans `pendingOpsProvider` (type `create_post`). Le payload attendu est
  `{id, spotId (ou spot: {id}), caption, media: [{type: 'photo'|'video', url, ...}]}` (directement ou sous `payload['post']`).
  Voir `postFromPendingOp` dans `lib/features/post/presentation/providers/post_providers.dart`.

## Zone B (carte)
- Le menu d'un post propose « Voir sur la carte » qui ouvre `/map?spot=<spotId>` : merci de centrer la carte et d'ouvrir l'aperçu du spot à partir de ce paramètre.
- Hero : le média de la carte de post porte le tag `post-media-<postId>` (`postHeroTag(postId)`, exporté par `post_routes.dart`). Pour une transition carte → post, réutiliser ce tag.

## Zone D (recherche, spots, profil)
- Les #hashtags d'une légende ouvrent `/search?q=%23tag` : merci de préremplir la recherche avec `q`.
- Les @mentions ouvrent le profil par pseudo (`openUser`), à résoudre côté profil si l'id n'est pas connu.
- Feuilles réutilisables exportées par `post_routes.dart` : `openShareSheet(context, postId: / spotId:)`, `openReportSheet(...)` (post, commentaire, spot, utilisateur), `openCommentsSheet`, `openPostMenu`.

## Fondation
- `MediaCarousel` : un `flightShuttleBuilder` pour les vidéos pendant le vol Hero éviterait un écran noir d'une frame sur le web.
- `ReportRepositoryImpl.watchAll` reste à implémenter par la zone G (back-office).
