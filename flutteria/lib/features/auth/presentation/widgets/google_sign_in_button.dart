import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../providers/auth_controller.dart';

/// Séparateur « ou » puis bouton « Continuer avec Google » (OAuth, sujet §4.1).
class GoogleSignInSection extends ConsumerWidget {
  const GoogleSignInSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Désactivé pendant une connexion en cours (e-mail ou Google).
    final loading = ref.watch(authControllerProvider.select((s) => s.isLoading));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        _OrDivider(label: l10n.authOr),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          key: const Key('login-google'),
          onPressed: loading ? null : () => ref.read(authControllerProvider.notifier).signInWithGoogle(),
          icon: const Text('G', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Color(0xFF4285F4))),
          label: Text(l10n.authGoogle),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        ),
      ],
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(label)),
        const Expanded(child: Divider()),
      ],
    );
  }
}
