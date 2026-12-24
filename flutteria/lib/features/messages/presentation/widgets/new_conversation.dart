import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/message_rules.dart';
import '../providers/messages_providers.dart';
import '../providers/new_conversation_provider.dart';
import 'conversation_list.dart';

/// « Nouveau message » (MSG-12) : page plein écran sur mobile, dialogue
/// centré sur desktop (maquettes `pages.newConv` et `openNewMsg`).
Future<void> openNewConversation(BuildContext context) {
  if (context.isDesktop) {
    return showDialog<void>(
      context: context,
      builder: (_) => const Dialog(
        clipBehavior: Clip.antiAlias,
        child: SizedBox(width: 520, height: 600, child: NewConversationForm(desktop: true)),
      ),
    );
  }
  // Navigateur racine : page plein écran, sans la barre du haut de l'onglet.
  return Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(builder: (_) => const NewConversationPage()),
  );
}

class NewConversationPage extends StatelessWidget {
  const NewConversationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.messagesNew), centerTitle: true),
      body: const SafeArea(child: NewConversationForm(desktop: false)),
    );
  }
}

/// Le formulaire : personnes choisies, recherche, nom du groupe (2+), liste, bouton.
class NewConversationForm extends ConsumerWidget {
  const NewConversationForm({super.key, required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(newConversationProvider.notifier);
    final isGroup = ref.watch(newConversationProvider.select((s) => s.isGroup));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (desktop) const _DialogHeader(),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _PickedChips(),
              SearchPill(hint: context.l10n.convSearchPeople, onChanged: notifier.setQuery, compact: desktop),
              // Le champ « Nom du groupe » apparaît à partir de 2 personnes.
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                child: isGroup ? const _GroupNameField() : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        const Expanded(child: _PeopleList()),
        const Divider(height: 1),
        const Padding(padding: EdgeInsets.all(12), child: _StartButton()),
      ],
    );
  }
}

class _DialogHeader extends StatelessWidget {
  const _DialogHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(context.l10n.messagesNew,
                textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          IconButton(
            tooltip: context.l10n.commonClose,
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}

/// Puces des personnes choisies (tap = retirer).
class _PickedChips extends ConsumerWidget {
  const _PickedChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(newConversationProvider.select((s) => s.selected));
    if (selected.isEmpty) return const SizedBox.shrink();
    final users = ref.watch(usersByIdProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final uid in selected)
            InputChip(
              avatar: AppAvatar(url: users[uid]?.avatarUrl, size: 24),
              label: Text(firstName(users[uid]?.displayName ?? uid)),
              deleteButtonTooltipMessage: context.l10n.convRemovePerson(users[uid]?.displayName ?? uid),
              onDeleted: () => ref.read(newConversationProvider.notifier).toggle(uid),
            ),
        ],
      ),
    );
  }
}

class _GroupNameField extends ConsumerWidget {
  const _GroupNameField();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tooLong = ref.watch(
      newConversationProvider.select((s) => s.error == NewConversationError.nameTooLong),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        initialValue: ref.read(newConversationProvider).name,
        onChanged: ref.read(newConversationProvider.notifier).setName,
        maxLength: maxGroupNameLength,
        decoration: InputDecoration(
          labelText: '${l10n.convGroupName} *',
          hintText: l10n.convGroupNameHint,
          helperText: l10n.convGroupHint,
          errorText: tooLong ? l10n.convNameTooLong : null,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }
}

class _PeopleList extends ConsumerWidget {
  const _PeopleList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(newConversationProvider.select((s) => s.selected));
    return AsyncValueView<List<AppUser>>(
      value: ref.watch(newConversationCandidatesProvider),
      data: (people) {
        if (people.isEmpty) return EmptyState(icon: Icons.person_search, message: context.l10n.convNoPeople);
        return ListView.builder(
          itemCount: people.length,
          itemBuilder: (context, i) {
            final u = people[i];
            final on = selected.contains(u.uid);
            return ListTile(
              leading: AppAvatar(url: u.avatarUrl, size: 44),
              title: Text(u.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('@${u.handle}', style: TextStyle(color: context.colors.muted)),
              trailing: AnimatedSwitcher(
                duration: const Duration(milliseconds: 150),
                child: Icon(
                  on ? Icons.check_circle : Icons.radio_button_unchecked,
                  key: ValueKey(on),
                  color: on ? context.colors.primary : context.colors.muted,
                ),
              ),
              onTap: () => ref.read(newConversationProvider.notifier).toggle(u.uid),
            );
          },
        );
      },
    );
  }
}

/// Bouton principal : son libellé explique ce qui manque (maquette `updateNewConv`).
class _StartButton extends ConsumerWidget {
  const _StartButton();

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final state = ref.read(newConversationProvider);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final id = await ref.read(newConversationProvider.notifier).submit();
    if (id == null) return; // l'erreur s'affiche sous le bouton
    navigator.pop();
    if (state.isGroup) messenger.showSnackBar(SnackBar(content: Text(l10n.convGroupCreated(state.name.trim()))));
    router.go(Routes.conversation(id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(newConversationProvider);
    final users = ref.watch(usersByIdProvider);
    final error = state.submit.error;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(failureMessage(context.l10n, error),
                textAlign: TextAlign.center, style: TextStyle(color: context.colors.like)),
          ),
        PrimaryButton(
          label: _label(context.l10n, state, users),
          loading: state.submit.isLoading,
          onPressed: state.canSubmit ? () => _start(context, ref) : null,
        ),
      ],
    );
  }

  static String _label(AppLocalizations l10n, NewConversationState s, Map<String, AppUser> users) =>
      switch (s.error) {
        NewConversationError.noneSelected => l10n.convPickPeople,
        NewConversationError.tooMany => l10n.convTooMany,
        NewConversationError.nameRequired => l10n.convGroupNeedsName,
        NewConversationError.nameTooLong => l10n.convNameTooLong,
        null when s.isGroup => l10n.convCreateGroup,
        null => l10n.convChatWith(users[s.selected.first]?.displayName ?? ''),
      };
}
