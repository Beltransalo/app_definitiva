import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/config_error_screen.dart';
import 'core/config/env.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_preview_screen.dart';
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

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.configured = true});

  final bool configured;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return MaterialApp(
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
          themeMode: _themeMode,
          home: widget.configured
              ? ThemePreviewScreen(
                  isDark: _themeMode == ThemeMode.dark,
                  onToggleTheme: _toggleTheme,
                )
              : const ConfigErrorScreen(),
        );
      },
    );
  }
}
