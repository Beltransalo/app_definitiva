import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/auth_repository.dart';
import 'auth_error_message.dart';
import 'auth_layout.dart';
import 'google_sign_in_button.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _submitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty) {
      _showMessage(l10n.authEmailRequired);
      return;
    }
    if (!isValidEmail(email)) {
      _showMessage(l10n.authEmailInvalid);
      return;
    }
    if (password.isEmpty) {
      _showMessage(l10n.authPasswordRequired);
      return;
    }
    if (password.length < 8) {
      _showMessage(l10n.authPasswordTooShort);
      return;
    }

    setState(() => _submitting = true);
    try {
      await ref.read(authRepositoryProvider).signUp(email, password);
    } catch (error) {
      if (!mounted) return;
      if (isEmailAlreadyRegisteredError(error)) {
        setState(() => _submitting = false);
        context.go('/revisa-correo', extra: email);
        return;
      }
      setState(() => _submitting = false);
      _showMessage(authErrorMessage(l10n, error));
      return;
    }
    if (!mounted) return;
    setState(() => _submitting = false);
    context.go('/revisa-correo', extra: email);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return AuthLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.authSignUpTitle, style: textTheme.headlineSmall),
          const SizedBox(height: 24),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            decoration: InputDecoration(labelText: l10n.authEmailLabel),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (!_submitting) _submit();
            },
            decoration: InputDecoration(
              labelText: l10n.authPasswordLabel,
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                tooltip: _obscurePassword
                    ? l10n.authShowPassword
                    : l10n.authHidePassword,
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: Text(l10n.authCreateAccountButton),
          ),
          const SizedBox(height: 12),
          GoogleSignInButton(enabled: !_submitting),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _submitting ? null : () => context.go('/ingresar'),
            child: Text(l10n.authHaveAccount),
          ),
        ],
      ),
    );
  }
}
