import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/routes.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/register_form.dart';

/// `/register` : création du compte, puis du profil et du pseudo par l'API.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    return AuthScaffold(
      form: const RegisterForm(),
      footer: AuthSwitchLink(
        question: l10n.authHaveAccount,
        action: l10n.authGoLogin,
        onTap: () => context.go(
          from == null ? Routes.login : '${Routes.login}?from=${Uri.encodeComponent(from)}',
        ),
      ),
    );
  }
}
