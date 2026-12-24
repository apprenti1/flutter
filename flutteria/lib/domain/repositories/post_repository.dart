import '../entities/entities.dart';

/// Posts : lecture Firestore (`hidden == false` côté utilisateur, SEC-15),
/// écriture par l'API.
abstract interface class PostRepository {
  /// Fil d'accueil et Immersif : posts visibles, `createdAt` décroissant (FEED-08).
  Stream<List<Post>> watchFeed({int limit = 100});

  /// Un post (masqué compris : l'écran décide quoi afficher), ou `null`.
  Stream<Post?> watch(String postId);

  /// Posts visibles d'un spot, `createdAt` décroissant (DET-05).
  Stream<List<Post>> watchBySpot(String spotId);

  /// Posts d'un auteur. [includeHidden] pour son propre profil (POST-20).
  Stream<List<Post>> watchByAuthor(String uid, {bool includeHidden = false});

  /// Tous les posts, masqués compris (back-office et recherche admin).
  Stream<List<Post>> watchAllIncludingHidden({int limit = 500});

  /// `POST /posts` (idempotent). Retourne le `spotId` final (OFF-18).
  Future<String> create(PostDraft draft);

  /// `PATCH /posts/{id}` : légende seulement (POST-08).
  Future<void> updateCaption(String postId, String caption);

  /// `DELETE /posts/{id}` (POST-07).
  Future<void> delete(String postId);
}
