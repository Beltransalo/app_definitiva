import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/auth_repository.dart';
import 'auth_error_message.dart';
import 'auth_layout.dart';

class CheckEmailScreen extends ConsumerStatefulWidget {
  const CheckEmailScreen({super.key, required this.email});

  final String email;

  @override
  ConsumerState<CheckEmailScreen> createState() => _CheckEmailScreenState();
}

class _CheckEmailScreenState extends ConsumerState<CheckEmailScreen> {
  bool _sending = false;

  Future<void> _resend() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _sending = true);
    try {
      await ref.read(authRepositoryProvider).resendConfirmation(widget.email);
    } catch (error) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authErrorMessage(l10n, error))),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _sending = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.authResendSent)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return AuthLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.authCheckEmailTitle, style: textTheme.headlineSmall),
          const SizedBox(height: 16),
          Text(l10n.authCheckEmailMessage, style: textTheme.bodyLarge),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _sending ? null : () => context.go('/ingresar'),
            child: Text(l10n.authGoToSignIn),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _sending ? null : _resend,
            child: Text(l10n.authResend),
          ),
        ],
      ),
    );
  }
}
