import 'package:app_definitiva/core/router/app_router.dart';
import 'package:app_definitiva/core/router/not_found_screen.dart';
import 'package:app_definitiva/core/theme/theme_preview_screen.dart';
import 'package:app_definitiva/features/auth/data/auth_repository.dart';
import 'package:app_definitiva/l10n/app_localizations.dart';
import 'package:app_definitiva/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_auth_repository.dart';

Future<void> _pumpTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('ruta inexistente muestra NotFoundScreen y el botón vuelve a /',
      (tester) async {
    final fake = FakeAuthRepository(signedIn: true);
    addTearDown(fake.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(fake)],
        child: const MyApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(ThemePreviewScreen), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MyApp)),
      listen: false,
    );
    container.read(routerProvider).go('/no-existe');
    await _pumpTransition(tester);

    expect(find.byType(NotFoundScreen), findsOneWidget);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(NotFoundScreen)),
    );
    expect(find.text(l10n.notFoundTitle), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(l10n.notFoundGoHome));
    await _pumpTransition(tester);

    expect(find.byType(ThemePreviewScreen), findsOneWidget);
    expect(find.byType(NotFoundScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
