import '../entities/entities.dart';

/// Modérateur ou admin (ROLE-02). `null` (inconnu) → faux.
bool isModerator(AppUser? user) => user?.isModerator ?? false;

/// L'utilisateur peut modifier le spot directement (ROLE-03) : il l'a créé ou
/// il est modérateur, et il n'est pas suspendu. Sinon : « Proposer une modification ».
bool canEditSpot(AppUser? user, Spot spot) {
  if (user == null || user.isSuspended) return false;
  return spot.authorId == user.uid || user.isModerator;
}

/// Le créateur ou un modérateur peut tenter de supprimer (SPOT-22 ; le serveur
/// refuse avec 409 si le spot contient des posts d'autres utilisateurs).
bool canDeleteSpot(AppUser? user, Spot spot) => canEditSpot(user, spot);

/// Suppression d'un commentaire : son auteur, l'auteur du post ou un modérateur (COM-11).
bool canDeleteComment(AppUser? user, {required String commentAuthorId, required String postAuthorId}) {
  if (user == null) return false;
  return user.uid == commentAuthorId || user.uid == postAuthorId || user.isModerator;
}
