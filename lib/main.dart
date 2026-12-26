import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/config_error_screen.dart';
import 'core/config/env.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Env.isConfigured) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabasePublishableKey,
    );
  }
  runApp(ProviderScope(child: MyApp(configured: Env.isConfigured)));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key, this.configured = true});

  final bool configured;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(routerProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return MaterialApp.router(
          onGenerateTitle: (context) =>
              AppLocalizations.of(context).appTitle,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightForWidth(width),
          darkTheme: AppTheme.darkForWidth(width),
          themeMode: themeMode,
          routerConfig: router,
          builder: (context, child) {
            if (!configured) {
              return const ConfigErrorScreen();
            }
            return child ?? const SizedBox.shrink();
          },
        );
      },
    );
  }
}
