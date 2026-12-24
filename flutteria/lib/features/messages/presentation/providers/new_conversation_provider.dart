import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/usecases.dart';
import '../../domain/message_rules.dart';

/// État du formulaire « Nouvelle conversation » (MSG-12).
class NewConversationState {
  const NewConversationState({
    this.selected = const [],
    this.query = '',
    this.name = '',
    this.submit = const AsyncData(null),
  });

  /// uids choisis, dans l'ordre du choix (pour les puces).
  final List<String> selected;
  final String query;
  final String name;

  /// Issue de la création (`AsyncLoading` pendant l'appel à l'API).
  final AsyncValue<String?> submit;

  bool get isGroup => selected.length >= 2;
  NewConversationError? get error => validateNewConversation(selected.toSet(), name);
  bool get canSubmit => error == null && !submit.isLoading;

  NewConversationState copyWith({
    List<String>? selected,
    String? query,
    String? name,
    AsyncValue<String?>? submit,
  }) => NewConversationState(
    selected: selected ?? this.selected,
    query: query ?? this.query,
    name: name ?? this.name,
    submit: submit ?? this.submit,
  );
}

class NewConversationNotifier extends Notifier<NewConversationState> {
  @override
  NewConversationState build() => const NewConversationState();

  /// Pré-sélectionne une personne (ex. « Message » depuis un profil).
  void preselect(String uid) => state = state.copyWith(selected: [uid]);

  void toggle(String uid) {
    final list = [...state.selected];
    list.contains(uid) ? list.remove(uid) : list.add(uid);
    state = state.copyWith(selected: list, submit: const AsyncData(null));
  }

  void setQuery(String value) => state = state.copyWith(query: value);

  void setName(String value) => state = state.copyWith(name: value);

  /// Crée (ou retrouve) la conversation et retourne son id, `null` si échec.
  Future<String?> submit() async {
    if (!state.canSubmit) return null;
    state = state.copyWith(submit: const AsyncLoading());
    try {
      final id = await ref
          .read(conversationRepositoryProvider)
          .create(state.selected, name: state.isGroup ? state.name.trim() : null);
      state = state.copyWith(submit: AsyncData(id));
      return id;
    } catch (error, stack) {
      state = state.copyWith(submit: AsyncError(error, stack));
      return null;
    }
  }
}

/// Un formulaire par ouverture : `autoDispose` le remet à zéro à la fermeture.
final newConversationProvider =
    NotifierProvider.autoDispose<NewConversationNotifier, NewConversationState>(
      NewConversationNotifier.new,
    );

/// Personnes proposées : comptes actifs sauf moi, filtrés par la recherche.
final newConversationCandidatesProvider = Provider.autoDispose<AsyncValue<List<AppUser>>>((ref) {
  final uid = ref.watch(currentUidProvider);
  final query = normalizeForSearch(ref.watch(newConversationProvider.select((s) => s.query)).trim());
  return ref.watch(allUsersProvider).whenData(
    (users) => users.where((u) {
      if (u.uid == uid || u.isSuspended) return false;
      if (query.isEmpty) return true;
      return normalizeForSearch(u.displayName).contains(query) ||
          normalizeForSearch(u.handle).contains(query);
    }).toList(),
  );
});
