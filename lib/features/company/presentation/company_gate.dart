import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../data/company_repository.dart';
import 'create_company_screen.dart';
import 'home_screen.dart';

class CompanyGate extends ConsumerWidget {
  const CompanyGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membership = ref.watch(membershipProvider);
    final l10n = AppLocalizations.of(context);

    return membership.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (error, stackTrace) => Scaffold(
        body: Column(
          children: [
            Expanded(
              child: ErrorView(
                onRetry: () => ref.invalidate(membershipProvider),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextButton(
                onPressed: () {
                  ref.read(authRepositoryProvider).signOut();
                },
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(l10n.authSignOutTooltip),
              ),
            ),
          ],
        ),
      ),
      data: (membership) {
        if (membership == null) {
          return const CreateCompanyScreen();
        }
        return const HomeScreen();
      },
    );
  }
}
