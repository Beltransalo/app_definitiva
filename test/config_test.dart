import 'package:app_definitiva/core/config/config_error_screen.dart';
import 'package:app_definitiva/core/config/env.dart';
import 'package:app_definitiva/l10n/app_localizations.dart';
import 'package:app_definitiva/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('en pruebas la configuración no está presente', () {
    expect(Env.isConfigured, isFalse);
  });

  testWidgets('muestra la pantalla de error si no está configurado',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: const MyApp(configured: false)),
    );
    await tester.pump();

    expect(find.byType(ConfigErrorScreen), findsOneWidget);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ConfigErrorScreen)),
    );
    expect(find.text(l10n.configErrorTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
