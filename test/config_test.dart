import 'package:app_definitiva/core/config/config_error_screen.dart';
import 'package:app_definitiva/core/config/env.dart';
import 'package:app_definitiva/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('en pruebas la configuración no está presente', () {
    expect(Env.isConfigured, isFalse);
  });

  testWidgets('muestra la pantalla de error si no está configurado',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ConfigErrorScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ConfigErrorScreen), findsOneWidget);
    expect(find.text('Configuración incompleta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
