import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/entities.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../datasources/collections.dart';
import '../dtos/social_dto.dart';

/// Signets de spots : `users/{uid}/favorites/{spotId}` = `{spotId, createdAt}`.
///
/// Écriture **directe** dans Firestore (autorisée par les règles, FAV-01) : le
/// SDK l'applique tout de suite au cache local, donc l'interface change sans
/// attendre le réseau et l'écriture part au retour de la connexion (FAV-04).
class FavoriteRepositoryImpl implements FavoriteRepository {
  FavoriteRepositoryImpl(this.col);

  final Collections col;

  @override
  Stream<List<Favorite>> watchFavorites(String uid) => col
      .favorites(uid)
      .orderBy('createdAt', descending: true) // FAV-06
      .snapshots()
      .map((snap) => snap.docs.map(SocialDto.favorite).toList());

  @override
  Stream<bool> watchIsFavorite(String uid, String spotId) =>
      col.favorites(uid).doc(spotId).snapshots().map((doc) => doc.exists);

  @override
  Future<bool> toggle(String uid, String spotId) async {
    final ref = col.favorites(uid).doc(spotId);
    // Lecture dans le cache d'abord : la bascule marche aussi hors ligne.
    final DocumentSnapshot<Map<String, dynamic>> doc;
    try {
      doc = await ref.get(const GetOptions(source: Source.cache));
    } on FirebaseException {
      return _toggleFrom(ref, await ref.get());
    }
    return _toggleFrom(ref, doc);
  }

  /// FAV-03 : absent → créé, présent → supprimé. Retourne le nouvel état.
  Future<bool> _toggleFrom(
    DocumentReference<Map<String, dynamic>> ref,
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    if (doc.exists) {
      // Pas d'`await` : hors ligne, la promesse ne se termine qu'au retour du
      // réseau, alors que le cache est déjà à jour.
      ref.delete().ignore();
      return false;
    }
    ref.set({'spotId': ref.id, 'createdAt': FieldValue.serverTimestamp()}).ignore();
    return true;
  }
}
