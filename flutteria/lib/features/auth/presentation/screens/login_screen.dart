import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/routes.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/login_form.dart';

/// `/login` : connexion par e-mail et mot de passe.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // On garde la page demandée avant la connexion (SHARE-03).
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    return AuthScaffold(
      form: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [LoginForm(), GoogleSignInSection()],
      ),
      footer: AuthSwitchLink(
        question: l10n.authNoAccount,
        action: l10n.authGoRegister,
        onTap: () => context.go(
          from == null ? Routes.register : '${Routes.register}?from=${Uri.encodeComponent(from)}',
        ),
      ),
    );
  }
}
