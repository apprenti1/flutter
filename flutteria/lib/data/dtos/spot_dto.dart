import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/entities.dart';
import 'read_helpers.dart';

/// `spots/{id}` ↔ [Spot] (champs camelCase de docs §2.6).
class SpotDto {
  const SpotDto._();

  static Spot fromFirestore(DocumentSnapshot<Json> doc) => fromMap(doc.id, doc.data() ?? const {});

  static Spot fromMap(String id, Json d) {
    final loc = d['location'];
    final position = switch (loc) {
      GeoPoint g => GeoPosition(g.latitude, g.longitude),
      Map m => GeoPosition(readDouble(m['lat']), readDouble(m['lng'])),
      _ => const GeoPosition(0, 0),
    };
    final histogram = <int, int>{
      for (final e in readMap(d['ratingHistogram']).entries)
        if (int.tryParse(e.key) != null) int.parse(e.key): readInt(e.value),
    };
    return Spot(
      id: id,
      title: readString(d['title']),
      description: readString(d['description']),
      category: Category.fromWire(d['category'] as String?),
      address: readString(d['address']),
      location: position,
      tags: readStringList(d['tags']),
      // `createdBy` dans data.js, `authorId` dans Firestore (E32).
      authorId: readString(d['authorId'] ?? d['createdBy']),
      authorName: readString(d['authorName']),
      ratingCount: readInt(d['ratingCount']),
      ratingSum: readInt(d['ratingSum']),
      ratingAverage: readDouble(d['ratingAverage']),
      ratingHistogram: histogram,
      postCount: readInt(d['postCount']),
      coverUrl: d['coverUrl'] as String?,
      coverPostId: d['coverPostId'] as String?,
      status: d['status'] == 'merged' ? SpotStatus.merged : SpotStatus.active,
      mergedInto: d['mergedInto'] as String?,
      createdAt: readDate(d['createdAt']),
      updatedAt: readDate(d['updatedAt']),
    );
  }

  /// Champs éditables envoyés à `PATCH /spots/{id}` (SPOT-21).
  static Json editableFields(Spot s) => {
    'title': s.title,
    'description': s.description,
    'category': s.category.wire,
    'address': s.address,
    'location': s.location.toJson(),
    'tags': s.tags,
  };
}
