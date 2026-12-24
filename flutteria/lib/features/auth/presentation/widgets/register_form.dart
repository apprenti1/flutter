import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/field_error_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../domain/usecases/validators.dart';
import '../providers/auth_controller.dart';

/// Formulaire d'inscription : nom affiché, e-mail, mot de passe et confirmation.
class RegisterForm extends ConsumerStatefulWidget {
  const RegisterForm({super.key});

  @override
  ConsumerState<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends ConsumerState<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(authControllerProvider.notifier).register(
      email: _email.text,
      password: _password.text,
      displayName: _name.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loading = ref.watch(authControllerProvider).isLoading;
    InputDecoration hint(String text) => InputDecoration(hintText: text);
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const Key('register-name'),
            controller: _name,
            decoration: hint(l10n.authDisplayName),
            maxLength: 50,
            textInputAction: TextInputAction.next,
            validator: (v) => fieldErrorMessage(l10n, AuthValidators.displayName(v)),
          ),
          const SizedBox(height: 4),
          TextFormField(
            key: const Key('register-email'),
            controller: _email,
            decoration: hint(l10n.authEmail),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (v) => fieldErrorMessage(l10n, AuthValidators.email(v)),
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('register-password'),
            controller: _password,
            decoration: hint(l10n.authPassword),
            obscureText: true,
            textInputAction: TextInputAction.next,
            validator: (v) => fieldErrorMessage(l10n, AuthValidators.password(v)),
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('register-confirm'),
            controller: _confirm,
            decoration: hint(l10n.authConfirmPassword),
            obscureText: true,
            onFieldSubmitted: (_) => _submit(),
            validator: (v) => fieldErrorMessage(l10n, AuthValidators.confirmPassword(v, _password.text)),
          ),
          const SizedBox(height: 20),
          PrimaryButton(label: l10n.authRegisterButton, loading: loading, onPressed: _submit),
        ],
      ),
    );
  }
}
