import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api/api_client.dart';
import '../domain/entities/entities.dart';
import '../domain/repositories/admin_repository.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/comment_repository.dart';
import '../domain/repositories/conversation_repository.dart';
import '../domain/repositories/favorite_repository.dart';
import '../domain/repositories/follow_repository.dart';
import '../domain/repositories/geocode_repository.dart';
import '../domain/repositories/like_repository.dart';
import '../domain/repositories/media_repository.dart';
import '../domain/repositories/notification_repository.dart';
import '../domain/repositories/post_repository.dart';
import '../domain/repositories/rating_repository.dart';
import '../domain/repositories/report_repository.dart';
import '../domain/repositories/spot_repository.dart';
import '../domain/repositories/suggestion_repository.dart';
import '../domain/repositories/user_repository.dart';
import 'datasources/collections.dart';
import 'repositories/admin_repository_impl.dart';
import 'repositories/auth_repository_impl.dart';
import 'repositories/comment_repository_impl.dart';
import 'repositories/conversation_repository_impl.dart';
import 'repositories/favorite_repository_impl.dart';
import 'repositories/follow_repository_impl.dart';
import 'repositories/geocode_repository_impl.dart';
import 'repositories/like_repository_impl.dart';
import 'repositories/media_repository_impl.dart';
import 'repositories/notification_repository_impl.dart';
import 'repositories/post_repository_impl.dart';
import 'repositories/rating_repository_impl.dart';
import 'repositories/report_repository_impl.dart';
import 'repositories/spot_repository_impl.dart';
import 'repositories/suggestion_repository_impl.dart';
import 'repositories/user_repository_impl.dart';

// ============================================================================
// Point d'injection unique : chaque interface du domaine a ici son provider.
// Les écrans ne connaissent que les interfaces ; les tests remplacent ces
// providers par des faux avec `ProviderScope(overrides: [...])`.
// ============================================================================

// ---------- Sources de données ----------

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final collectionsProvider = Provider<Collections>(
  (ref) => Collections(ref.watch(firestoreProvider)),
);

/// Client de l'API : le jeton est lu à chaque requête (rafraîchi par le SDK).
final apiClientProvider = Provider<ApiClient>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return ApiClient(tokenProvider: () async => auth.currentUser?.getIdToken());
});

// ---------- Repositories ----------

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(ref.watch(firebaseAuthProvider), ref.watch(userRepositoryProvider)),
);

final spotRepositoryProvider = Provider<SpotRepository>(
  (ref) => SpotRepositoryImpl(ref.watch(collectionsProvider), ref.watch(apiClientProvider)),
);

final postRepositoryProvider = Provider<PostRepository>(
  (ref) => PostRepositoryImpl(ref.watch(collectionsProvider), ref.watch(apiClientProvider)),
);

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepositoryImpl(ref.watch(collectionsProvider), ref.watch(apiClientProvider)),
);

final mediaRepositoryProvider = Provider<MediaRepository>(
  (ref) => MediaRepositoryImpl(ref.watch(apiClientProvider)),
);

final geocodeRepositoryProvider = Provider<GeocodeRepository>(
  (ref) => GeocodeRepositoryImpl(ref.watch(apiClientProvider)),
);

final commentRepositoryProvider = Provider<CommentRepository>(
  (ref) => CommentRepositoryImpl(ref.watch(collectionsProvider), ref.watch(apiClientProvider)),
);

final likeRepositoryProvider = Provider<LikeRepository>(
  (ref) => LikeRepositoryImpl(ref.watch(collectionsProvider), ref.watch(apiClientProvider)),
);

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => ReportRepositoryImpl(ref.watch(collectionsProvider), ref.watch(apiClientProvider)),
);

final favoriteRepositoryProvider = Provider<FavoriteRepository>(
  (ref) => FavoriteRepositoryImpl(ref.watch(collectionsProvider)),
);

final ratingRepositoryProvider = Provider<RatingRepository>(
  (ref) => RatingRepositoryImpl(ref.watch(collectionsProvider), ref.watch(apiClientProvider)),
);

final suggestionRepositoryProvider = Provider<SuggestionRepository>(
  (ref) => SuggestionRepositoryImpl(ref.watch(collectionsProvider), ref.watch(apiClientProvider)),
);

final followRepositoryProvider = Provider<FollowRepository>(
  (ref) => FollowRepositoryImpl(ref.watch(collectionsProvider), ref.watch(apiClientProvider)),
);

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepositoryImpl(ref.watch(collectionsProvider)),
);

final conversationRepositoryProvider = Provider<ConversationRepository>(
  (ref) => ConversationRepositoryImpl(ref.watch(collectionsProvider), ref.watch(apiClientProvider)),
);

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepositoryImpl(ref.watch(collectionsProvider), ref.watch(apiClientProvider)),
);

// ---------- Session ----------

/// uid de l'utilisateur connecté (`null` = déconnecté), en temps réel.
final authStateProvider = StreamProvider<String?>(
  (ref) => ref.watch(authRepositoryProvider).watchUid(),
);

/// uid courant, lecture synchrone (`null` pendant le chargement ou déconnecté).
final currentUidProvider = Provider<String?>(
  (ref) => ref.watch(authStateProvider).value,
);

/// Profil de l'utilisateur connecté (`users/{uid}`), en temps réel.
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watch(uid);
});

/// Déconnexion (utilisée par les Paramètres).
final signOutProvider = Provider<Future<void> Function()>(
  (ref) => () => ref.read(authRepositoryProvider).signOut(),
);

// ---------- Lectures partagées ----------

/// Tous les spots, fusionnés compris (pour la redirection SPOT-27).
final allSpotsIncludingMergedProvider = StreamProvider<List<Spot>>(
  (ref) => ref.watch(spotRepositoryProvider).watchAll(),
);

/// Spots actifs seulement (carte, recherche, suggestions).
final allSpotsProvider = Provider<AsyncValue<List<Spot>>>(
  (ref) => ref
      .watch(allSpotsIncludingMergedProvider)
      .whenData((spots) => spots.where((s) => !s.isMerged).toList()),
);

/// Index id → spot, pratique pour afficher le nom du spot d'un post.
final spotsByIdProvider = Provider<Map<String, Spot>>((ref) {
  final spots = ref.watch(allSpotsIncludingMergedProvider).value ?? const <Spot>[];
  return {for (final s in spots) s.id: s};
});

final spotProvider = StreamProvider.autoDispose.family<Spot?, String>(
  (ref, spotId) => ref.watch(spotRepositoryProvider).watch(spotId),
);

/// Fil d'accueil et Immersif : posts visibles, du plus récent au plus ancien.
final postsFeedProvider = StreamProvider<List<Post>>(
  (ref) => ref.watch(postRepositoryProvider).watchFeed(),
);

final postProvider = StreamProvider.autoDispose.family<Post?, String>(
  (ref, postId) => ref.watch(postRepositoryProvider).watch(postId),
);

final postsBySpotProvider = StreamProvider.autoDispose.family<List<Post>, String>(
  (ref, spotId) => ref.watch(postRepositoryProvider).watchBySpot(spotId),
);

/// Posts d'un auteur ; les masqués ne sont visibles que sur son propre profil (POST-20).
final postsByAuthorProvider = StreamProvider.autoDispose.family<List<Post>, String>((ref, uid) {
  final isMe = ref.watch(currentUidProvider) == uid;
  return ref.watch(postRepositoryProvider).watchByAuthor(uid, includeHidden: isMe);
});

final userProvider = StreamProvider.autoDispose.family<AppUser?, String>(
  (ref, uid) => ref.watch(userRepositoryProvider).watch(uid),
);

/// Tous les profils (recherche d'utilisateurs, choix de destinataires).
final allUsersProvider = StreamProvider<List<AppUser>>(
  (ref) => ref.watch(userRepositoryProvider).watchAll(),
);

// ---------- Pastilles ----------

/// Notifications non lues (pastille ♥, NOTIF-06).
final unreadNotificationsCountProvider = StreamProvider<int>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(0);
  return ref.watch(notificationRepositoryProvider).watchUnreadCount(uid);
});

/// Conversations de l'utilisateur connecté.
final myConversationsProvider = StreamProvider<List<Conversation>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(conversationRepositoryProvider).watchConversations(uid);
});

/// Conversations non lues (pastille Messages, MSG-07).
final unreadConversationsCountProvider = Provider<int>((ref) {
  final uid = ref.watch(currentUidProvider);
  final conversations = ref.watch(myConversationsProvider).value ?? const [];
  if (uid == null) return 0;
  return conversations.where((c) => c.isUnreadFor(uid)).length;
});
