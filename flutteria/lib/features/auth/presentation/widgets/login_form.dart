import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/field_error_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../domain/usecases/validators.dart';
import '../providers/auth_controller.dart';

/// Formulaire de connexion : validation en temps réel (AUTH-06).
class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({super.key});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    // Formulaire invalide : aucun appel (AUTH-06).
    if (!_formKey.currentState!.validate()) return;
    ref.read(authControllerProvider.notifier).signIn(email: _email.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loading = ref.watch(authControllerProvider).isLoading;
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('login-email'),
              controller: _email,
              decoration: InputDecoration(hintText: l10n.authEmail),
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              validator: (v) => fieldErrorMessage(l10n, AuthValidators.email(v)),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('login-password'),
              controller: _password,
              decoration: InputDecoration(hintText: l10n.authPassword),
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => _submit(),
              validator: (v) => fieldErrorMessage(l10n, AuthValidators.password(v)),
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: l10n.authLoginButton, loading: loading, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
