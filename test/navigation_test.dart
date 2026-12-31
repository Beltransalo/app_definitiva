import 'package:app_definitiva/features/auth/data/auth_repository.dart';
import 'package:app_definitiva/features/company/data/company_repository.dart';
import 'package:app_definitiva/features/company/presentation/home_screen.dart';
import 'package:app_definitiva/features/company/presentation/side_menu.dart';
import 'package:app_definitiva/features/inventory/data/inventory_list.dart';
import 'package:app_definitiva/l10n/app_localizations.dart';
import 'package:app_definitiva/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_auth_repository.dart';
import 'fake_company_repository.dart';

Membership _membership(String role) {
  return Membership(
    companyName: 'Empresa de prueba',
    countryCode: 'BO',
    currency: 'BOB',
    memberName: 'Ana Pérez',
    role: role,
    locationName: 'Almacén principal',
    locationType: 'almacen',
  );
}

Widget _app(FakeAuthRepository auth, FakeCompanyRepository company) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      companyRepositoryProvider.overrideWithValue(company),
      inventoryListProvider.overrideWith(
        (ref, tipo) async => const InventoryList(),
      ),
    ],
    child: const MyApp(),
  );
}

Future<void> _pumpRoute(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

AppLocalizations _l10n(WidgetTester tester) {
  return AppLocalizations.of(tester.element(find.byType(HomeScreen)));
}

Finder _appBarTitle(String text) {
  return find.descendant(
    of: find.byType(AppBar),
    matching: find.text(text),
  );
}

void main() {
  testWidgets('inicia en POS', (tester) async {
    final auth = FakeAuthRepository(signedIn: true);
    addTearDown(auth.dispose);
    final company = FakeCompanyRepository(membership: _membership('vendedor'));

    await tester.pumpWidget(_app(auth, company));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(_appBarTitle(l10n.navPos), findsOneWidget);
    expect(find.byType(IndexedStack), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('almacenero inicia en Inventario', (tester) async {
    final auth = FakeAuthRepository(signedIn: true);
    addTearDown(auth.dispose);
    final company =
        FakeCompanyRepository(membership: _membership('almacenero'));

    await tester.pumpWidget(_app(auth, company));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);

    expect(_appBarTitle(l10n.navInventory), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('almacenero ve Nuevo producto y Almacén en Inventario', (
    tester,
  ) async {
    final auth = FakeAuthRepository(signedIn: true);
    addTearDown(auth.dispose);
    final company =
        FakeCompanyRepository(membership: _membership('almacenero'));

    await tester.pumpWidget(_app(auth, company));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);

    expect(find.text(l10n.productNewTitle), findsOneWidget);
    expect(find.text(l10n.navWarehouse), findsOneWidget);
    expect(find.byKey(const Key('newInStoreButton')), findsNothing);
    expect(find.byKey(const Key('newInWarehouseButton')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tocar Catálogo cambia el título', (tester) async {
    final auth = FakeAuthRepository(signedIn: true);
    addTearDown(auth.dispose);
    final company = FakeCompanyRepository(membership: _membership('vendedor'));

    await tester.pumpWidget(_app(auth, company));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.navCatalog));
    await tester.pumpAndSettle();

    expect(_appBarTitle(l10n.navCatalog), findsOneWidget);
    expect(_appBarTitle(l10n.navPos), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el menú abre y cierra', (tester) async {
    final auth = FakeAuthRepository(signedIn: true);
    addTearDown(auth.dispose);
    final company = FakeCompanyRepository(membership: _membership('vendedor'));

    await tester.pumpWidget(_app(auth, company));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);

    expect(find.byType(SideMenu), findsNothing);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.byType(SideMenu), findsOneWidget);
    expect(find.text(l10n.navSalesHistory), findsOneWidget);

    await tester.tapAt(tester.getCenter(find.byType(IndexedStack)));
    await tester.pumpAndSettle();
    expect(find.byType(SideMenu), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Empresa no aparece para vendedor', (tester) async {
    final auth = FakeAuthRepository(signedIn: true);
    addTearDown(auth.dispose);
    final company = FakeCompanyRepository(membership: _membership('vendedor'));

    await tester.pumpWidget(_app(auth, company));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.byType(SideMenu), findsOneWidget);
    expect(find.text(l10n.navCompany), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
