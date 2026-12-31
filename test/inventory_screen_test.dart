import 'package:app_definitiva/core/database/app_database.dart';
import 'package:app_definitiva/core/theme/app_theme.dart';
import 'package:app_definitiva/features/auth/data/auth_repository.dart';
import 'package:app_definitiva/features/company/data/company_repository.dart';
import 'package:app_definitiva/features/company/presentation/home_screen.dart';
import 'package:app_definitiva/features/inventory/data/inventory_list.dart';
import 'package:app_definitiva/features/inventory/data/product_photo_url.dart';
import 'package:app_definitiva/features/inventory/presentation/barcode_scanner_sheet.dart';
import 'package:app_definitiva/features/inventory/presentation/inventory_card.dart';
import 'package:app_definitiva/features/inventory/presentation/inventory_screen.dart';
import 'package:app_definitiva/features/inventory/presentation/inventory_table.dart';
import 'package:app_definitiva/features/inventory/presentation/warehouse_screen.dart';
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
    locationName: 'Tienda Central',
    locationType: 'tienda',
  );
}

InventoryList _inventory({
  bool canViewCosts = false,
  int? totalCost,
}) {
  return InventoryList(
    items: const [
      InventoryItem(
        id: 'p-normal',
        nombre: 'Arroz',
        sku: 'ARR-1',
        codigoBarras: '111',
        codigos: ['EXTRA-1'],
        categoriaId: 'cat-1',
        categoriaNombre: 'Abarrotes',
        unidadMedida: 'kg',
        posicion: 'A1',
        cantidad: 10,
        stockMinimo: 5,
        precios: [
          CatalogPrice(
            id: 'pr-1',
            productoId: 'p-normal',
            desde: 1,
            precioMicros: 12500000,
            etiqueta: 'Normal',
          ),
          CatalogPrice(
            id: 'pr-1-mayor',
            productoId: 'p-normal',
            desde: 2,
            precioMicros: 11000000,
            etiqueta: 'Mayor',
          ),
          CatalogPrice(
            id: 'pr-1-volumen',
            productoId: 'p-normal',
            desde: 3,
            precioMicros: 10000000,
            etiqueta: 'Volumen',
          ),
        ],
        costoCentavos: 500,
        estado: InventoryStatus.normal,
      ),
      InventoryItem(
        id: 'p-low',
        nombre: 'Café',
        sku: 'CAF-1',
        categoriaId: 'cat-2',
        categoriaNombre: 'Bebidas',
        posicion: 'B2',
        cantidad: 2,
        stockMinimo: 5,
        precios: [
          CatalogPrice(
            id: 'pr-2',
            productoId: 'p-low',
            desde: 1,
            precioMicros: 8000000,
            etiqueta: 'Normal',
          ),
        ],
        costoCentavos: 300,
        estado: InventoryStatus.bajo,
      ),
      InventoryItem(
        id: 'p-out',
        nombre: 'Agua',
        sku: 'AGU-1',
        categoriaId: 'cat-2',
        categoriaNombre: 'Bebidas',
        cantidad: 0,
        stockMinimo: 2,
        costoCentavos: 100,
        estado: InventoryStatus.agotado,
      ),
    ],
    categorias: const [
      CatalogCategory(
        id: 'cat-1',
        categoriaPadreId: null,
        nombre: 'Abarrotes',
        activa: true,
      ),
      CatalogCategory(
        id: 'cat-2',
        categoriaPadreId: null,
        nombre: 'Bebidas',
        activa: true,
      ),
    ],
    puedeVerCostos: canViewCosts,
    valorCostoCentavos: canViewCosts ? totalCost : null,
  );
}

Widget _screenApp(
  InventoryList inventory, {
  Membership? membership,
  Future<String?> Function(BuildContext)? scanner,
}) {
  return ProviderScope(
    overrides: [
      inventoryListProvider.overrideWith((ref, tipo) async => inventory),
      productPhotoUrlProvider.overrideWith((ref, path) async => null),
      if (scanner != null) barcodeScannerProvider.overrideWithValue(scanner),
    ],
    child: MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      home: Scaffold(
        body: InventoryScreen(
          membership: membership ?? _membership('administrador'),
        ),
      ),
    ),
  );
}

Future<void> _pumpInventory(
  WidgetTester tester,
  InventoryList inventory, {
  Membership? membership,
  Future<String?> Function(BuildContext)? scanner,
  Size size = const Size(800, 3000),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    _screenApp(inventory, membership: membership, scanner: scanner),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _disposeScreen(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  testWidgets('muestra tarjetas con precio, estado y existencias', (
    tester,
  ) async {
    await _pumpInventory(tester, _inventory());

    expect(find.byType(InventoryCard), findsNWidgets(3));
    expect(find.text('Arroz'), findsOneWidget);
    expect(find.text('Café'), findsOneWidget);
    expect(find.text('Agua'), findsOneWidget);
    expect(find.text('ARR-1 • Bin A1'), findsOneWidget);
    expect(find.text('Normal'), findsWidgets);
    expect(find.text('Stock bajo'), findsWidgets);
    expect(find.text('Agotado'), findsOneWidget);
    expect(find.text('Bs. 12.50'), findsOneWidget);
    expect(find.text('Sin precio'), findsOneWidget);
    expect(find.text('Existencias'), findsNWidgets(3));
    expect(find.text('10 uds (Res: 0)'), findsOneWidget);
    expect(find.text('2 uds (Res: 0)'), findsOneWidget);
    expect(find.text('0 uds (Res: 0)'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('1 normales'), findsOneWidget);
    expect(find.text('Por reponer'), findsOneWidget);
    expect(find.text('Sin stock'), findsOneWidget);
    expect(find.text('Todos'), findsNWidgets(2));
    expect(find.text('Agotados'), findsNWidgets(2));
    expect(tester.takeException(), isNull);

    await _disposeScreen(tester);
  });

  testWidgets('filtra Agotados desde el contador y desde el chip', (
    tester,
  ) async {
    await _pumpInventory(tester, _inventory());

    await tester.tap(find.byKey(const Key('stat-out')));
    await tester.pump();
    expect(find.byType(InventoryCard), findsOneWidget);
    expect(find.text('Agua'), findsOneWidget);
    expect(find.text('Arroz'), findsNothing);

    await tester.tap(find.byKey(const Key('chip-all')));
    await tester.pump();
    expect(find.byType(InventoryCard), findsNWidgets(3));

    await tester.tap(find.byKey(const Key('chip-out')));
    await tester.pump();
    expect(find.byType(InventoryCard), findsOneWidget);
    expect(find.text('Agua'), findsOneWidget);
    expect(find.text('Café'), findsNothing);

    await _disposeScreen(tester);
  });

  testWidgets('busca por nombre, bin y limpia el buscador', (tester) async {
    await _pumpInventory(tester, _inventory());

    await tester.enterText(
      find.byKey(const Key('inventorySearchField')),
      'cafe',
    );
    await tester.pump();
    expect(find.byType(InventoryCard), findsOneWidget);
    expect(find.text('Café'), findsOneWidget);
    expect(find.text('Arroz'), findsNothing);

    await tester.tap(find.byKey(const Key('inventoryClearSearchButton')));
    await tester.pump();
    expect(find.byType(InventoryCard), findsNWidgets(3));

    await tester.enterText(
      find.byKey(const Key('inventorySearchField')),
      'a1',
    );
    await tester.pump();
    expect(find.byType(InventoryCard), findsOneWidget);
    expect(find.text('Arroz'), findsOneWidget);
    expect(find.text('Café'), findsNothing);

    await _disposeScreen(tester);
  });

  testWidgets('oculta costo y valor en piso sin permiso', (tester) async {
    await _pumpInventory(tester, _inventory(canViewCosts: false));

    expect(find.byKey(const Key('floorValueCard')), findsNothing);
    expect(find.textContaining('Valor en piso'), findsNothing);
    expect(find.textContaining('· Bs.'), findsNothing);
    expect(find.textContaining('Bs. 5.00'), findsNothing);
    expect(find.textContaining('costo'), findsNothing);

    await _disposeScreen(tester);
  });

  testWidgets('muestra costo y valor en piso con permiso', (tester) async {
    await _pumpInventory(
      tester,
      _inventory(canViewCosts: true, totalCost: 5600),
    );

    expect(find.byKey(const Key('floorValueCard')), findsOneWidget);
    expect(find.text('Valor en piso (Tienda):'), findsOneWidget);
    expect(find.text('Bs. 56.00 costo'), findsOneWidget);
    expect(find.text('· Bs. 5.00'), findsOneWidget);

    await _disposeScreen(tester);
  });

  testWidgets('Escanear coloca el código en el buscador', (tester) async {
    await _pumpInventory(
      tester,
      _inventory(),
      scanner: (_) async => 'AGU-1',
    );

    await tester.tap(find.byKey(const Key('scanButton')));
    await tester.pump();
    await tester.pump();

    final field = tester.widget<TextField>(
      find.byKey(const Key('inventorySearchField')),
    );
    expect(field.controller?.text, 'AGU-1');
    expect(find.byType(InventoryCard), findsOneWidget);
    expect(find.text('Agua'), findsOneWidget);
    expect(find.text('Arroz'), findsNothing);

    await _disposeScreen(tester);
  });

  testWidgets('no desborda a 360 px de ancho', (tester) async {
    await _pumpInventory(
      tester,
      _inventory(canViewCosts: true, totalCost: 5600),
      size: const Size(360, 3000),
    );

    expect(find.byType(InventoryCard), findsNWidgets(3));
    expect(tester.takeException(), isNull);

    await _disposeScreen(tester);
  });

  testWidgets('cambia entre tarjetas y tabla y marca el activo', (
    tester,
  ) async {
    await _pumpInventory(tester, _inventory());

    expect(find.byType(InventoryCard), findsNWidgets(3));
    expect(find.byType(InventoryTable), findsNothing);
    final cardsIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const Key('viewCardsButton')),
        matching: find.byType(Icon),
      ),
    );
    expect(cardsIcon.color, AppTheme.light.colorScheme.primary);

    await tester.tap(find.byKey(const Key('viewTableButton')));
    await tester.pump();

    expect(find.byType(InventoryTable), findsOneWidget);
    expect(find.byType(InventoryCard), findsNothing);
    final tableIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const Key('viewTableButton')),
        matching: find.byType(Icon),
      ),
    );
    expect(tableIcon.color, AppTheme.light.colorScheme.primary);

    await tester.tap(find.byKey(const Key('viewCardsButton')));
    await tester.pump();

    expect(find.byType(InventoryCard), findsNWidgets(3));
    expect(find.byType(InventoryTable), findsNothing);

    await _disposeScreen(tester);
  });

  testWidgets('tabla muestra columnas en orden, precios y color de stock', (
    tester,
  ) async {
    await _pumpInventory(
      tester,
      _inventory(canViewCosts: true, totalCost: 5600),
    );

    await tester.tap(find.byKey(const Key('viewTableButton')));
    await tester.pump();

    const headers = [
      'Producto',
      'SKU',
      'Bin',
      'Stock',
      'Reserv.',
      'Costo',
      'Unidad',
      'Mayor',
      'Volumen',
    ];
    for (final header in headers) {
      expect(find.text(header), findsOneWidget);
    }
    final positions = headers
        .map((header) => tester.getTopLeft(find.text(header)).dx)
        .toList();
    for (var i = 1; i < positions.length; i++) {
      expect(positions[i], greaterThan(positions[i - 1]));
    }

    expect(find.text('Arroz'), findsOneWidget);
    expect(find.text('ARR-1'), findsOneWidget);
    expect(find.text('A1'), findsOneWidget);
    expect(find.text('Bs. 5.00'), findsOneWidget);
    expect(find.text('Bs. 12.50'), findsOneWidget);
    expect(find.text('Bs. 11.00'), findsOneWidget);
    expect(find.text('Bs. 10.00'), findsOneWidget);
    expect(find.text('—'), findsWidgets);

    final statusColors = AppTheme.light.extension<AppStatusColors>()!;
    final normalStock = tester.widget<Text>(
      find.byKey(const ValueKey('inventoryTableStock-p-normal')),
    );
    final lowStock = tester.widget<Text>(
      find.byKey(const ValueKey('inventoryTableStock-p-low')),
    );
    final outStock = tester.widget<Text>(
      find.byKey(const ValueKey('inventoryTableStock-p-out')),
    );
    expect(normalStock.style?.color, statusColors.success);
    expect(lowStock.style?.color, statusColors.warning);
    expect(outStock.style?.color, statusColors.error);

    await _disposeScreen(tester);
  });

  testWidgets('tabla oculta la columna Costo sin permiso', (tester) async {
    await _pumpInventory(tester, _inventory(canViewCosts: false));

    await tester.tap(find.byKey(const Key('viewTableButton')));
    await tester.pump();

    expect(find.byType(InventoryTable), findsOneWidget);
    expect(find.text('Costo'), findsNothing);
    expect(find.text('Bs. 5.00'), findsNothing);
    expect(find.text('Bs. 3.00'), findsNothing);
    expect(find.text('Bs. 1.00'), findsNothing);
    expect(find.text('Unidad'), findsOneWidget);

    await _disposeScreen(tester);
  });

  testWidgets('el filtro y la búsqueda se aplican en la tabla', (tester) async {
    await _pumpInventory(tester, _inventory());

    await tester.tap(find.byKey(const Key('viewTableButton')));
    await tester.pump();
    expect(find.byType(InventoryTable), findsOneWidget);

    await tester.tap(find.byKey(const Key('stat-out')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('inventoryTableRow-p-out')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('inventoryTableRow-p-normal')),
      findsNothing,
    );
    expect(find.text('Agua'), findsOneWidget);
    expect(find.text('Arroz'), findsNothing);

    await tester.tap(find.byKey(const Key('chip-all')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('inventoryTableRow-p-normal')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('inventoryTableRow-p-low')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('inventoryTableRow-p-out')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('inventorySearchField')),
      'cafe',
    );
    await tester.pump();
    expect(
      find.byKey(const ValueKey('inventoryTableRow-p-low')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('inventoryTableRow-p-normal')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('inventoryTableRow-p-out')),
      findsNothing,
    );

    await _disposeScreen(tester);
  });

  testWidgets('tabla no desborda a 360 px y tiene scroll horizontal', (
    tester,
  ) async {
    await _pumpInventory(
      tester,
      _inventory(canViewCosts: true, totalCost: 5600),
      size: const Size(360, 3000),
    );

    await tester.tap(find.byKey(const Key('viewTableButton')));
    await tester.pump();

    expect(find.byType(InventoryTable), findsOneWidget);
    expect(find.byKey(const Key('inventoryTableScroll')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _disposeScreen(tester);
  });

  testWidgets('administrador ve botón Almacén y abre la pantalla Almacén', (
    tester,
  ) async {
    final auth = FakeAuthRepository(signedIn: true);
    addTearDown(auth.dispose);
    final company = FakeCompanyRepository(
      membership: _membership('administrador'),
    );
    await tester.binding.setSurfaceSize(const Size(800, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          companyRepositoryProvider.overrideWithValue(company),
          inventoryListProvider.overrideWith(
            (ref, tipo) async => _inventory(),
          ),
          productPhotoUrlProvider.overrideWith((ref, path) async => null),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final l10n = AppLocalizations.of(
      tester.element(find.byType(HomeScreen)),
    );
    await tester.tap(find.text(l10n.navInventory).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byKey(const Key('warehouseButton')), findsOneWidget);
    await tester.tap(find.byKey(const Key('warehouseButton')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(WarehouseScreen), findsOneWidget);
    expect(find.text(l10n.navWarehouse), findsOneWidget);
    expect(find.text(l10n.productNewTitle), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _disposeScreen(tester);
  });
}
