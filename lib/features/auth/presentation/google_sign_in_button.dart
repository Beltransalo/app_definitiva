import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/auth_repository.dart';
import 'auth_error_message.dart';

class GoogleSignInButton extends ConsumerStatefulWidget {
  const GoogleSignInButton({super.key, required this.enabled});

  final bool enabled;

  @override
  ConsumerState<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends ConsumerState<GoogleSignInButton> {
  bool _opening = false;

  Future<void> _open() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _opening = true);
    try {
      final opened = await ref.read(authRepositoryProvider).signInWithGoogle();
      if (!mounted) return;
      setState(() => _opening = false);
      if (!opened) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.commonError)),
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _opening = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authErrorMessage(l10n, error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(googleSignInAvailableProvider)) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return OutlinedButton(
      onPressed: widget.enabled && !_opening ? _open : null,
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      child: Text(l10n.authContinueWithGoogle),
    );
  }
}
