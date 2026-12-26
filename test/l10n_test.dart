import 'package:app_definitiva/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _buildApp(Locale locale) {
  return MaterialApp(
    locale: locale,
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        final material = MaterialLocalizations.of(context);
        return Scaffold(
          body: Column(
            children: [
              Text(l10n.appTitle),
              Text(material.okButtonLabel, key: const Key('okLabel')),
            ],
          ),
        );
      },
    ),
  );
}

void main() {
  testWidgets('es muestra la interfaz en español', (tester) async {
    await tester.pumpWidget(_buildApp(const Locale('es')));
    await tester.pumpAndSettle();

    expect(find.text('Punto de venta'), findsOneWidget);
    final okLabel = tester.widget<Text>(find.byKey(const Key('okLabel')));
    expect(okLabel.data, isNotEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('en muestra la interfaz en inglés', (tester) async {
    await tester.pumpWidget(_buildApp(const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('Point of sale'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fr no soportado cae a español', (tester) async {
    await tester.pumpWidget(_buildApp(const Locale('fr')));
    await tester.pumpAndSettle();

    expect(find.text('Punto de venta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
