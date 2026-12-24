import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers.dart';

/// État des formulaires de connexion et d'inscription (AUTH-16) :
/// `AsyncData` au repos, `AsyncLoading` pendant l'appel, `AsyncError` en cas d'échec.
/// La redirection après succès est faite par le routeur (état de connexion).
class AuthController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> signIn({required String email, required String password}) => _run(
    () => ref.read(authRepositoryProvider).signIn(email: email, password: password),
  );

  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) => _run(
    () => ref.read(authRepositoryProvider).register(
      email: email,
      password: password,
      displayName: displayName,
    ),
  );

  Future<void> signInWithGoogle() => _run(() => ref.read(authRepositoryProvider).signInWithGoogle());

  Future<void> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    // AsyncValue.guard transforme une exception en AsyncError.
    final result = await AsyncValue.guard(action);
    if (ref.mounted) state = result;
  }
}

final authControllerProvider = NotifierProvider<AuthController, AsyncValue<void>>(AuthController.new);
