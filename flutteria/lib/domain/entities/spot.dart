import 'category.dart';
import 'geo_position.dart';
import 'value_equality.dart';

enum SpotStatus { active, merged }

/// Un lieu (§2.6 Spot v2). Les compteurs sont écrits par l'API.
class Spot with ValueEquality {
  const Spot({
    required this.id,
    required this.title,
    this.description = '',
    required this.category,
    this.address = '',
    required this.location,
    this.tags = const [],
    required this.authorId,
    this.authorName = '',
    this.ratingCount = 0,
    this.ratingSum = 0,
    this.ratingAverage = 0,
    this.ratingHistogram = const {},
    this.postCount = 0,
    this.coverUrl,
    this.coverPostId,
    this.status = SpotStatus.active,
    this.mergedInto,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final Category category;
  final String address;
  final GeoPosition location;
  final List<String> tags;
  final String authorId;
  final String authorName;
  final int ratingCount;
  final int ratingSum;
  final double ratingAverage;

  /// Répartition des notes : clé 1 à 5 → nombre de votes (NOTE-12).
  final Map<int, int> ratingHistogram;
  final int postCount;
  final String? coverUrl;
  final String? coverPostId;
  final SpotStatus status;
  final String? mergedInto;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isMerged => status == SpotStatus.merged;

  Spot copyWith({
    String? title,
    String? description,
    Category? category,
    String? address,
    GeoPosition? location,
    List<String>? tags,
    int? ratingCount,
    int? ratingSum,
    double? ratingAverage,
    Map<int, int>? ratingHistogram,
    int? postCount,
    String? coverUrl,
    SpotStatus? status,
    String? mergedInto,
  }) => Spot(
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    category: category ?? this.category,
    address: address ?? this.address,
    location: location ?? this.location,
    tags: tags ?? this.tags,
    authorId: authorId,
    authorName: authorName,
    ratingCount: ratingCount ?? this.ratingCount,
    ratingSum: ratingSum ?? this.ratingSum,
    ratingAverage: ratingAverage ?? this.ratingAverage,
    ratingHistogram: ratingHistogram ?? this.ratingHistogram,
    postCount: postCount ?? this.postCount,
    coverUrl: coverUrl ?? this.coverUrl,
    coverPostId: coverPostId,
    status: status ?? this.status,
    mergedInto: mergedInto ?? this.mergedInto,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  @override
  List<Object?> get props => [
    id, title, description, category, address, location, tags, authorId,
    authorName, ratingCount, ratingSum, ratingAverage, ratingHistogram,
    postCount, coverUrl, coverPostId, status, mergedInto, createdAt, updatedAt,
  ];
}

/// Données d'un nouveau spot envoyées par `POST /spots` (l'UUID vient de l'app).
class SpotDraft with ValueEquality {
  const SpotDraft({
    required this.id,
    required this.title,
    this.description = '',
    required this.category,
    this.address = '',
    required this.location,
    this.tags = const [],
  });

  final String id;
  final String title;
  final String description;
  final Category category;
  final String address;
  final GeoPosition location;
  final List<String> tags;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category.wire,
    'address': address,
    'location': location.toJson(),
    'tags': tags,
  };

  factory SpotDraft.fromJson(Map<String, dynamic> json) => SpotDraft(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    category: Category.fromWire(json['category'] as String?),
    address: json['address'] as String? ?? '',
    location: GeoPosition(
      (json['location']['lat'] as num).toDouble(),
      (json['location']['lng'] as num).toDouble(),
    ),
    tags: List<String>.from(json['tags'] as List? ?? const []),
  );

  @override
  List<Object?> get props => [id, title, description, category, address, location, tags];
}
