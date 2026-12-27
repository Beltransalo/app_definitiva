import 'package:app_definitiva/features/auth/data/auth_repository.dart';
import 'package:app_definitiva/features/company/data/company_repository.dart';
import 'package:app_definitiva/features/company/presentation/create_company_screen.dart';
import 'package:app_definitiva/features/company/presentation/home_screen.dart';
import 'package:app_definitiva/l10n/app_localizations.dart';
import 'package:app_definitiva/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_auth_repository.dart';
import 'fake_company_repository.dart';

Widget _app(
  FakeAuthRepository auth,
  FakeCompanyRepository company,
) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      companyRepositoryProvider.overrideWithValue(company),
    ],
    child: const MyApp(),
  );
}

Future<void> _pumpRoute(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

AppLocalizations _l10n(WidgetTester tester) {
  return AppLocalizations.of(tester.element(find.byType(Scaffold).first));
}

FakeAuthRepository _signedIn() {
  return FakeAuthRepository(signedIn: true, displayName: 'Ana Pérez');
}

void main() {
  testWidgets('sin empresa muestra crear empresa', (tester) async {
    final auth = _signedIn();
    addTearDown(auth.dispose);
    final company = FakeCompanyRepository();

    await tester.pumpWidget(_app(auth, company));
    await _pumpRoute(tester);

    expect(find.byType(CreateCompanyScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nombre vacío no llama createCompany', (tester) async {
    final auth = _signedIn();
    addTearDown(auth.dispose);
    final company = FakeCompanyRepository();

    await tester.pumpWidget(_app(auth, company));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);

    await tester.tap(
      find.widgetWithText(FilledButton, l10n.companyCreateButton),
    );
    await tester.pump();

    expect(company.calls, isNot(contains('createCompany')));
    expect(find.text(l10n.companyNameRequired), findsOneWidget);
    expect(find.byType(CreateCompanyScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('crear válido pasa a inicio y envía el país', (tester) async {
    final auth = _signedIn();
    addTearDown(auth.dispose);
    final company = FakeCompanyRepository();

    await tester.pumpWidget(_app(auth, company));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '  Mi Empresa  ');
    await tester.enterText(fields.at(1), 'Ana Pérez');

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.companyCountryPE).last);
    await tester.pumpAndSettle();

    await tester.tap(
      find.widgetWithText(FilledButton, l10n.companyCreateButton),
    );
    await _pumpRoute(tester);
    await tester.pump(const Duration(milliseconds: 300));

    expect(company.calls, contains('createCompany'));
    expect(company.createCalls, hasLength(1));
    expect(company.createCalls.single['companyName'], 'Mi Empresa');
    expect(company.createCalls.single['ownerName'], 'Ana Pérez');
    expect(company.createCalls.single['country'], 'PE');
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(CreateCompanyScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reintento tras error usa los mismos ids', (tester) async {
    final auth = _signedIn();
    addTearDown(auth.dispose);
    final company = FakeCompanyRepository()..createError = Exception('fallo');

    await tester.pumpWidget(_app(auth, company));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Mi Empresa');
    await tester.enterText(fields.at(1), 'Ana Pérez');

    await tester.tap(
      find.widgetWithText(FilledButton, l10n.companyCreateButton),
    );
    await _pumpRoute(tester);

    expect(company.createCalls, hasLength(1));
    expect(find.byType(CreateCompanyScreen), findsOneWidget);
    final first = Map<String, String>.of(company.createCalls.single);

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 500));
    company.createError = null;

    await tester.tap(
      find.widgetWithText(FilledButton, l10n.companyCreateButton),
    );
    await _pumpRoute(tester);
    await tester.pump(const Duration(milliseconds: 300));

    expect(company.createCalls, hasLength(2));
    final second = company.createCalls[1];
    for (final key in [
      'companyId',
      'warehouseId',
      'storeId',
      'memberId',
    ]) {
      expect(second[key], first[key]);
    }
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('con empresa muestra inicio', (tester) async {
    final auth = _signedIn();
    addTearDown(auth.dispose);
    final company = FakeCompanyRepository(
      membership: const Membership(
        companyName: 'Empresa de prueba',
        countryCode: 'BO',
        currency: 'BOB',
        memberName: 'Ana Pérez',
        role: 'propietario',
        locationName: 'Almacén principal',
        locationType: 'almacen',
      ),
    );

    await tester.pumpWidget(_app(auth, company));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(CreateCompanyScreen), findsNothing);
    expect(find.text('Empresa de prueba'), findsOneWidget);
    expect(find.text('Ana Pérez'), findsOneWidget);
    expect(find.text(l10n.companyRoleOwner), findsOneWidget);
    expect(find.text('Almacén principal'), findsOneWidget);
    expect(find.text(l10n.companyLocationWarehouse), findsOneWidget);
    expect(find.text(l10n.companyCountryBO), findsOneWidget);
    expect(find.text('BOB'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
