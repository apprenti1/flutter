import 'package:cloud_firestore/cloud_firestore.dart';

/// Source de données distante « lecture » : les chemins Firestore v2 (§2.5),
/// regroupés ici pour ne jamais écrire une chaîne de chemin en double.
///
/// L'autre source distante est `ApiClient` (écritures) ; la source locale est
/// la base drift de `core/offline/`.
class Collections {
  const Collections(this.db);

  final FirebaseFirestore db;

  CollectionReference<Map<String, dynamic>> get spots => db.collection('spots');
  CollectionReference<Map<String, dynamic>> get posts => db.collection('posts');
  CollectionReference<Map<String, dynamic>> get users => db.collection('users');
  CollectionReference<Map<String, dynamic>> get follows => db.collection('follows');
  CollectionReference<Map<String, dynamic>> get conversations => db.collection('conversations');
  CollectionReference<Map<String, dynamic>> get editSuggestions => db.collection('editSuggestions');
  CollectionReference<Map<String, dynamic>> get reports => db.collection('reports');
  CollectionReference<Map<String, dynamic>> get auditLog => db.collection('auditLog');
  DocumentReference<Map<String, dynamic>> get moderationSettings =>
      db.collection('settings').doc('moderation');

  CollectionReference<Map<String, dynamic>> ratings(String spotId) =>
      spots.doc(spotId).collection('ratings');
  CollectionReference<Map<String, dynamic>> likes(String postId) =>
      posts.doc(postId).collection('likes');
  CollectionReference<Map<String, dynamic>> comments(String postId) =>
      posts.doc(postId).collection('comments');
  CollectionReference<Map<String, dynamic>> favorites(String uid) =>
      users.doc(uid).collection('favorites');
  CollectionReference<Map<String, dynamic>> notifications(String uid) =>
      users.doc(uid).collection('notifications');
  CollectionReference<Map<String, dynamic>> messages(String conversationId) =>
      conversations.doc(conversationId).collection('messages');
}
