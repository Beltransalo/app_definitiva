import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/check_email_screen.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/auth/presentation/sign_up_screen.dart';
import '../../features/company/presentation/company_gate.dart';
import '../theme/theme_mode_provider.dart';
import '../theme/theme_preview_screen.dart';
import 'not_found_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final signedIn = authRepository.isSignedIn;
      final location = state.matchedLocation;
      final isAuthRoute = location == '/ingresar' ||
          location == '/crear-cuenta' ||
          location == '/revisa-correo';
      if (!signedIn) {
        return isAuthRoute ? null : '/ingresar';
      }
      if (isAuthRoute) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const CompanyGate(),
      ),
      GoRoute(
        path: '/tema',
        builder: (context, state) => const _HomeRoute(),
      ),
      GoRoute(
        path: '/ingresar',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/crear-cuenta',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/revisa-correo',
        redirect: (context, state) {
          final extra = state.extra;
          if (extra is! String || extra.trim().isEmpty) {
            return '/ingresar';
          }
          return null;
        },
        builder: (context, state) => CheckEmailScreen(
          email: (state.extra! as String).trim(),
        ),
      ),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
  final subscription = authRepository.changes.listen(
    (_) => router.refresh(),
    onError: (_) {},
  );
  ref.onDispose(() {
    subscription.cancel();
    router.dispose();
  });
  return router;
});

class _HomeRoute extends ConsumerWidget {
  const _HomeRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return ThemePreviewScreen(
      isDark: themeMode == ThemeMode.dark,
      onToggleTheme: () => ref.read(themeModeProvider.notifier).toggle(),
      onSignOut: () {
        ref.read(authRepositoryProvider).signOut();
      },
    );
  }
}
