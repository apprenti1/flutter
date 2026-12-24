import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../data/providers.dart';
import '../../../../domain/usecases/validators.dart';

/// Ce que l'utilisateur a saisi dans « Modifier le profil ».
class ProfileEdit {
  const ProfileEdit({required this.displayName, required this.bio, required this.handle, this.avatarUrl});

  final String displayName;
  final String bio;
  final String handle;

  /// Nouvelle photo déjà envoyée sur le serveur, ou `null` si inchangée.
  final String? avatarUrl;
}

/// Envoi de la nouvelle photo de profil (PROF-08) : `POST /photos` → URL.
/// L'état est explicite : `AsyncData(null)` = pas de nouvelle photo.
class AvatarUploadController extends Notifier<AsyncValue<String?>> {
  @override
  AsyncValue<String?> build() => const AsyncData(null);

  Future<void> upload(List<int> bytes, String filename) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(mediaRepositoryProvider).uploadPhoto(bytes: bytes, filename: filename),
    );
  }
}

final avatarUploadProvider =
    NotifierProvider.autoDispose<AvatarUploadController, AsyncValue<String?>>(AvatarUploadController.new);

/// Enregistrement du profil : pseudo par l'API (`PUT /me/handle`, unique),
/// puis nom, bio et photo écrits directement dans Firestore (PROF-13).
class EditProfileController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Retourne `true` si tout est enregistré. Un pseudo déjà pris donne une
  /// [ConflictFailure] dans l'état (affichée sous le champ).
  Future<bool> save(ProfileEdit edit) async {
    final uid = ref.read(currentUidProvider);
    final current = ref.read(currentUserProvider).value;
    if (uid == null || current == null) return false;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final users = ref.read(userRepositoryProvider);
      final handle = ProfileValidators.normalizeHandle(edit.handle);
      if (handle != current.handle) await users.setHandle(handle);
      await users.updateProfile(uid, displayName: edit.displayName, bio: edit.bio, avatarUrl: edit.avatarUrl);
    });
    return !state.hasError;
  }
}

final editProfileProvider =
    NotifierProvider.autoDispose<EditProfileController, AsyncValue<void>>(EditProfileController.new);
