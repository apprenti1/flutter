// Contrat de la zone D · Personnes : ce fichier doit exporter [SettingsScreen].
// Écran provisoire de la fondation : déconnexion et lien Back-office seulement.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/navigation.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../data/providers.dart';

/// Paramètres (`.../settings`).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isModerator = ref.watch(currentUserProvider).value?.isModerator ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListView(
        children: [
          if (isModerator)
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: Text(l10n.navAdmin),
              onTap: context.openAdmin,
            ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l10n.authLogout),
            onTap: () async {
              final ok = await showConfirmDialog(
                context,
                title: l10n.authLogoutConfirmTitle,
                body: l10n.authLogoutConfirmBody,
                confirmLabel: l10n.authLogout,
                destructive: true,
              );
              if (ok) await ref.read(signOutProvider)();
            },
          ),
        ],
      ),
    );
  }
}
