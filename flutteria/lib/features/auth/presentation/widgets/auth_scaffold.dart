import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/spotshare_logo.dart';
import '../providers/auth_controller.dart';

/// Mise en page commune des écrans d'authentification : logo centré,
/// formulaire de 360 px de large au plus, lien en bas.
/// Affiche une SnackBar traduite quand l'action échoue (AUTH-16).
class AuthScaffold extends ConsumerWidget {
  const AuthScaffold({super.key, required this.form, required this.footer});

  final Widget form;
  final Widget footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(authControllerProvider, (_, state) {
      if (state is AsyncError) showErrorSnackBar(context, state.error);
    });
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: SpotShareLogo(size: 52)),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.authTagline,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.colors.muted, fontSize: 16),
                  ),
                  const SizedBox(height: 32),
                  form,
                  const SizedBox(height: 24),
                  footer,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// « Pas encore de compte ? Créer un compte ».
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({super.key, required this.question, required this.action, required this.onTap});

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question, style: TextStyle(color: context.colors.muted)),
        TextButton(onPressed: onTap, child: Text(action)),
      ],
    );
  }
}
