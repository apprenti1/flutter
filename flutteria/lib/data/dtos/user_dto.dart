import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/entities.dart';
import 'read_helpers.dart';

/// `users/{uid}` ↔ [AppUser].
class UserDto {
  const UserDto._();

  static AppUser fromFirestore(DocumentSnapshot<Json> doc) => fromMap(doc.id, doc.data() ?? const {});

  static AppUser fromMap(String uid, Json d) => AppUser(
    uid: uid,
    displayName: readString(d['displayName']),
    handle: readString(d['handle']),
    bio: readString(d['bio']),
    avatarUrl: d['avatarUrl'] as String?,
    language: d['language'] as String?,
    themeMode: d['themeMode'] as String?,
    role: UserRole.fromWire(d['role'] as String?),
    status: UserStatus.fromWire(d['status'] as String?),
    suspendedAt: readDate(d['suspendedAt']),
    suspendedReason: d['suspendedReason'] as String?,
    postCount: readInt(d['postCount']),
    spotCount: readInt(d['spotCount']),
    followerCount: readInt(d['followerCount']),
    followingCount: readInt(d['followingCount']),
    createdAt: readDate(d['createdAt']),
  );
}
