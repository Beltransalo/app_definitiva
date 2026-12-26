import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../widgets/state_views.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: EmptyView(
          icon: Icons.search_off_outlined,
          title: l10n.notFoundTitle,
          message: l10n.notFoundMessage,
          action: FilledButton(
            onPressed: () => context.go('/'),
            child: Text(l10n.notFoundGoHome),
          ),
        ),
      ),
    );
  }
}
