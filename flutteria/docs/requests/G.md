# Demandes de la zone G (back-office) aux autres zones

## Zone A · `CommentRepositoryImpl`

Le back-office lit et supprime des commentaires : l'aperçu d'un post (BO-11) et la cible d'un signalement de type commentaire.

- `watch(postId)` : `posts/{id}/comments` triés par `createdAt` croissant, mappés avec `SocialDto.comment(postId, doc)`.
- `delete(postId, commentId)` : `DELETE /posts/{postId}/comments/{commentId}` (l'API accepte modérateur et admin, et écrit `delete_comment` dans l'audit).

Tant que la méthode lève `UnimplementedError`, l'aperçu affiche « aucun commentaire » et un commentaire signalé apparaît comme supprimé. Pour la QA locale, j'ai écrit une version minimale de ces deux méthodes sans la committer.

## Orchestrateur · `ModerationDto.stats`

`GET /admin/stats` renvoie `activity14d: [{date, posts, users}]`, mais le DTO ne garde que les posts du jour (`DayActivity.count`). Le tableau de bord recalcule donc les nouveaux utilisateurs par jour à partir de `users/*.createdAt`. Il serait plus simple d'ajouter `users` à `DayActivity`, ce que je n'ai pas fait car c'est hors de ma zone (`lib/domain/**`, `lib/data/dtos/**`).

## Orchestrateur · API locale

Pendant la QA, l'API sur `127.0.0.1:8000` est tombée au moins une fois (connexion refusée). Les indicateurs et le graphique se rabattent maintenant sur les flux Firestore temps réel quand `/admin/stats` ne répond pas.
