import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/dtos/moderation_dto.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';

/// Sections des Paramètres (menu de gauche sur desktop, `SETTINGS_SECTIONS`).
enum SettingsSection { appearance, language, account, suggestions, backOffice }

class SettingsSectionController extends Notifier<SettingsSection> {
  @override
  SettingsSection build() => SettingsSection.appearance;

  void select(SettingsSection section) => state = section;
}

final settingsSectionProvider =
    NotifierProvider<SettingsSectionController, SettingsSection>(SettingsSectionController.new);

/// « Mes propositions » : `editSuggestions` où `authorId == moi` (SEC-29 :
/// l'auteur peut les lire). Plus récentes d'abord.
///
/// Contournement : l'interface `SuggestionRepository` n'a pas encore de
/// `watchMine(uid)` (demande dans docs/requests/D.md) ; on lit donc la
/// collection ici avec le DTO de la couche data.
final mySuggestionsProvider = StreamProvider.autoDispose<List<EditSuggestion>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref
      .watch(collectionsProvider)
      .editSuggestions
      .where('authorId', isEqualTo: uid)
      .snapshots()
      .map((snap) {
        final list = snap.docs.map(ModerationDto.suggestion).toList();
        final epoch = DateTime.fromMillisecondsSinceEpoch(0);
        list.sort((a, b) => (b.createdAt ?? epoch).compareTo(a.createdAt ?? epoch));
        return list;
      });
});

/// Indicateurs du back-office (`GET /admin/stats`), pour la section Back-office.
final settingsAdminStatsProvider = FutureProvider.autoDispose<AdminStats>(
  (ref) => ref.watch(adminRepositoryProvider).fetchStats(),
);
