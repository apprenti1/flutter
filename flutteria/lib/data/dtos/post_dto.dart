import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/entities.dart';
import 'read_helpers.dart';

/// `posts/{id}` ↔ [Post].
class PostDto {
  const PostDto._();

  static Post fromFirestore(DocumentSnapshot<Json> doc) => fromMap(doc.id, doc.data() ?? const {});

  static Post fromMap(String id, Json d) => Post(
    id: id,
    spotId: readString(d['spotId']),
    authorId: readString(d['authorId']),
    authorName: readString(d['authorName']),
    authorAvatarUrl: d['authorAvatarUrl'] as String?,
    media: [
      for (final m in (d['media'] as List? ?? const []))
        if (m is Map) Media.fromJson(Map<String, dynamic>.from(m)),
    ],
    caption: readString(d['caption']),
    hashtags: readStringList(d['hashtags']),
    mentions: readStringList(d['mentions']),
    likeCount: readInt(d['likeCount']),
    commentCount: readInt(d['commentCount']),
    hidden: d['hidden'] == true,
    hiddenBy: d['hiddenBy'] as String?,
    hiddenAt: readDate(d['hiddenAt']),
    createdAt: readDate(d['createdAt']),
  );
}
