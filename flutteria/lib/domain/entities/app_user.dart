import 'value_equality.dart';

enum UserRole {
  user,
  moderator,
  admin;

  static UserRole fromWire(String? value) =>
      values.firstWhere((r) => r.name == value, orElse: () => UserRole.user);
}

enum UserStatus {
  active,
  suspended;

  static UserStatus fromWire(String? value) =>
      value == 'suspended' ? UserStatus.suspended : UserStatus.active;
}

/// Profil public `users/{uid}` (§2.6 Profil v2).
class AppUser with ValueEquality {
  const AppUser({
    required this.uid,
    required this.displayName,
    this.handle = '',
    this.bio = '',
    this.avatarUrl,
    this.language,
    this.themeMode,
    this.role = UserRole.user,
    this.status = UserStatus.active,
    this.suspendedAt,
    this.suspendedReason,
    this.postCount = 0,
    this.spotCount = 0,
    this.followerCount = 0,
    this.followingCount = 0,
    this.createdAt,
  });

  final String uid;
  final String displayName;

  /// Pseudo unique en minuscules (`lea.explore`), généré par l'API.
  final String handle;
  final String bio;
  final String? avatarUrl;
  final String? language;
  final String? themeMode;
  final UserRole role;
  final UserStatus status;
  final DateTime? suspendedAt;
  final String? suspendedReason;
  final int postCount;
  final int spotCount;
  final int followerCount;
  final int followingCount;
  final DateTime? createdAt;

  /// Modérateur ou admin (ROLE-02).
  bool get isModerator => role == UserRole.moderator || role == UserRole.admin;
  bool get isAdmin => role == UserRole.admin;
  bool get isSuspended => status == UserStatus.suspended;

  /// Nom affiché dans l'interface : le pseudo s'il existe, sinon le nom.
  String get label => handle.isNotEmpty ? handle : displayName;

  AppUser copyWith({
    String? displayName,
    String? handle,
    String? bio,
    String? avatarUrl,
    UserRole? role,
    UserStatus? status,
    int? followerCount,
    int? followingCount,
  }) => AppUser(
    uid: uid,
    displayName: displayName ?? this.displayName,
    handle: handle ?? this.handle,
    bio: bio ?? this.bio,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    language: language,
    themeMode: themeMode,
    role: role ?? this.role,
    status: status ?? this.status,
    suspendedAt: suspendedAt,
    suspendedReason: suspendedReason,
    postCount: postCount,
    spotCount: spotCount,
    followerCount: followerCount ?? this.followerCount,
    followingCount: followingCount ?? this.followingCount,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [
    uid, displayName, handle, bio, avatarUrl, language, themeMode, role,
    status, suspendedAt, suspendedReason, postCount, spotCount,
    followerCount, followingCount, createdAt,
  ];
}
