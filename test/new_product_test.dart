import 'dart:typed_data';

import 'package:app_definitiva/core/theme/app_theme.dart';
import 'package:app_definitiva/features/company/data/company_repository.dart';
import 'package:app_definitiva/features/inventory/data/product_photo.dart';
import 'package:app_definitiva/features/inventory/data/product_repository.dart';
import 'package:app_definitiva/features/inventory/presentation/barcode_scanner_sheet.dart';
import 'package:app_definitiva/features/inventory/presentation/inventory_screen.dart';
import 'package:app_definitiva/features/inventory/presentation/new_product_screen.dart';
import 'package:app_definitiva/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_product_repository.dart';

Widget _app({
  required FakeProductRepository repository,
  required Widget home,
  Future<String?> Function(BuildContext)? scanner,
  Future<Uint8List?> Function(bool fromCamera)? photoPicker,
}) {
  return ProviderScope(
    overrides: [
      productRepositoryProvider.overrideWithValue(repository),
      if (scanner != null) barcodeScannerProvider.overrideWithValue(scanner),
      if (photoPicker != null)
        photoPickerProvider.overrideWithValue(photoPicker),
    ],
    child: MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      home: home,
    ),
  );
}

Future<void> _pumpNewProduct(
  WidgetTester tester,
  FakeProductRepository repository, {
  String locationType = 'tienda',
  Future<String?> Function(BuildContext)? scanner,
  Future<Uint8List?> Function(bool fromCamera)? photoPicker,
}) async {
  await tester.pumpWidget(
    _app(
      repository: repository,
      scanner: scanner,
      photoPicker: photoPicker,
      home: NewProductScreen(locationType: locationType),
    ),
  );
  await tester.pumpAndSettle();
}

AppLocalizations _l10nOf(WidgetTester tester, Type type) {
  return AppLocalizations.of(tester.element(find.byType(type)));
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  tester.view.physicalSize = const Size(800, 3000); tester.view.devicePixelRatio = 1; addTearDown(tester.view.reset); await tester.pump(); await tester.ensureVisible(finder); await tester.pumpAndSettle();
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pump();
}

Future<void> _selectDropdown(
  WidgetTester tester,
  Key dropdownKey,
  String option,
) async {
  final dropdown = find.byKey(dropdownKey);
  await tester.ensureVisible(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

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

void main() {
  testWidgets('valida nombre y SKU', (tester) async {
    final repository = FakeProductRepository();
    await _pumpNewProduct(tester, repository);
    final l10n = _l10nOf(tester, NewProductScreen);

    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pump();

    expect(find.text(l10n.productNameRequired), findsOneWidget);
    expect(find.text(l10n.productSkuRequired), findsOneWidget);
    expect(repository.saveCalls, isEmpty);

    await tester.enterText(
      find.byKey(const Key('productNameField')),
      'Quinua Real',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pump();

    expect(find.text(l10n.productNameRequired), findsNothing);
    expect(find.text(l10n.productSkuRequired), findsOneWidget);
    expect(repository.saveCalls, isEmpty);
  });

  testWidgets('envía el payload correcto', (tester) async {
    final repository = FakeProductRepository();
    await _pumpNewProduct(tester, repository);

    await tester.enterText(
      find.byKey(const Key('productNameField')),
      'Quinua Real',
    );
    await tester.enterText(
      find.byKey(const Key('productSkuField')),
      'ali-qui-001',
    );
    await tester.pump();
    final skuField = tester.widget<TextField>(
      find.byKey(const Key('productSkuField')),
    );
    expect(skuField.controller?.text, 'ALI-QUI-001');

    await tester.enterText(
      find.byKey(const Key('barcodeField')),
      '12345678',
    );
    await _tapVisible(tester, find.byKey(const Key('addBarcodeButton')));
    await tester.pumpAndSettle();
    expect(find.text('12345678'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('barcodeField')),
      '87654321',
    );
    await tester.pump();

    await _selectDropdown(
      tester,
      const Key('categoryDropdown'),
      'Alimentos',
    );
    await _selectDropdown(
      tester,
      const Key('subcategoryDropdown'),
      'Panadería',
    );
    await _selectDropdown(
      tester,
      const Key('supplierDropdown'),
      'Distribuidora Andina',
    );

    await tester.enterText(
      find.byKey(const Key('brandField')),
      'Fino',
    );
    await tester.enterText(
      find.byKey(const Key('descriptionField')),
      'Bolsa 1 kg',
    );
    await tester.enterText(
      find.byKey(const Key('positionField')),
      'Zona nueva',
    );

    await _tapVisible(tester, find.byKey(const Key('quantityPlus')));
    await _tapVisible(tester, find.byKey(const Key('quantityPlus')));
    await tester.pump();
    final quantityField = tester.widget<TextField>(
      find.byKey(const Key('quantityField')),
    );
    expect(quantityField.controller?.text, '2');

    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pumpAndSettle();

    expect(repository.savedProducts, hasLength(1));
    final product = repository.savedProducts.single;
    expect(repository.lastEmpresaId, 'empresa-1');
    expect(repository.lastUbicacionId, 'ubicacion-tienda');
    expect(repository.lastOperacionId, isNotEmpty);
    expect(product['id'], isNotEmpty);
    expect(product['nombre'], 'Quinua Real');
    expect(product['sku'], 'ALI-QUI-001');
    expect(product['codigos'], ['12345678', '87654321']);
    expect(product['categoria_id'], 'cat-1');
    expect(product['subcategoria_id'], 'sub-1');
    expect(product['proveedor_id'], 'sup-1');
    expect(product['marca'], 'Fino');
    expect(product['descripcion'], 'Bolsa 1 kg');
    expect(product['unidad_medida'], 'unidad');
    expect(product['tipo_producto'], 'fisico');
    expect(product['cantidad'], 2);
    expect(product['posicion'], 'Zona nueva');
  });

  testWidgets('reintenta con los mismos ids', (tester) async {
    final repository = FakeProductRepository()
      ..saveError = const ProductRepositoryException(
        ProductErrorKind.duplicate,
      );
    await _pumpNewProduct(tester, repository);
    final l10n = _l10nOf(tester, NewProductScreen);

    await tester.enterText(
      find.byKey(const Key('productNameField')),
      'Producto',
    );
    await tester.enterText(
      find.byKey(const Key('productSkuField')),
      'SKU-1',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.productErrorDuplicate), findsOneWidget);
    expect(repository.saveCalls, hasLength(1));
    final first = repository.saveCalls.first;
    final firstProductId = (first['product'] as Map)['id'];

    repository.saveError = null;
    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pumpAndSettle();

    expect(repository.saveCalls, hasLength(2));
    final second = repository.saveCalls.last;
    final secondProductId = (second['product'] as Map)['id'];
    expect(second['operacionId'], first['operacionId']);
    expect(secondProductId, firstProductId);
    expect(find.text(l10n.productErrorDuplicate), findsNothing);
    expect(repository.savedProducts, hasLength(1));

    final product = repository.savedProducts.single;
    expect(product['nombre'], 'Producto');
    expect(product['sku'], 'SKU-1');
    expect(product.containsKey('codigos'), isFalse);
    expect(product.containsKey('categoria_id'), isFalse);
    expect(product.containsKey('marca'), isFalse);
    expect(product.containsKey('posicion'), isFalse);
    expect(product['cantidad'], 0);
  });

  testWidgets('Con los mismos datos limpia nombre, SKU y códigos', (
    tester,
  ) async {
    final repository = FakeProductRepository();
    await _pumpNewProduct(tester, repository);

    await tester.enterText(
      find.byKey(const Key('productNameField')),
      'Original',
    );
    await tester.enterText(
      find.byKey(const Key('productSkuField')),
      'SKU-ORIG',
    );
    await tester.enterText(
      find.byKey(const Key('brandField')),
      'Marca X',
    );
    await tester.enterText(
      find.byKey(const Key('barcodeField')),
      '12345678',
    );
    await _tapVisible(tester, find.byKey(const Key('addBarcodeButton')));
    await tester.pumpAndSettle();
    expect(find.text('12345678'), findsOneWidget);

    await tester.tap(find.byKey(const Key('saveAnotherButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('saveSameDataOption')), findsOneWidget);
    expect(find.byKey(const Key('saveBlankOption')), findsOneWidget);

    await tester.tap(find.byKey(const Key('saveSameDataOption')));
    await tester.pumpAndSettle();

    expect(repository.savedProducts, hasLength(1));
    final first = repository.saveCalls.single;
    final nameField = tester.widget<TextField>(
      find.byKey(const Key('productNameField')),
    );
    final skuField = tester.widget<TextField>(
      find.byKey(const Key('productSkuField')),
    );
    final barcodeField = tester.widget<TextField>(
      find.byKey(const Key('barcodeField')),
    );
    final brandField = tester.widget<TextField>(
      find.byKey(const Key('brandField')),
    );
    expect(nameField.controller?.text, isEmpty);
    expect(skuField.controller?.text, isEmpty);
    expect(barcodeField.controller?.text, isEmpty);
    expect(find.text('12345678'), findsNothing);
    expect(brandField.controller?.text, 'Marca X');

    await tester.enterText(
      find.byKey(const Key('productNameField')),
      'Segundo',
    );
    await tester.enterText(
      find.byKey(const Key('productSkuField')),
      'SKU-2',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pumpAndSettle();

    expect(repository.saveCalls, hasLength(2));
    final second = repository.saveCalls.last;
    expect(second['operacionId'], isNot(first['operacionId']));
    expect(
      (second['product'] as Map)['id'],
      isNot((first['product'] as Map)['id']),
    );
  });

  testWidgets('vendedor no ve los botones de nuevo producto', (tester) async {
    final repository = FakeProductRepository();
    await tester.pumpWidget(
      _app(
        repository: repository,
        home: Scaffold(
          body: InventoryScreen(membership: _membership('vendedor')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = _l10nOf(tester, InventoryScreen);

    expect(find.text(l10n.inventoryNewInStore), findsNothing);
    expect(find.text(l10n.inventoryNewInWarehouse), findsNothing);
  });

  testWidgets('administrador abre el formulario de almacén', (tester) async {
    final repository = FakeProductRepository();
    await tester.pumpWidget(
      _app(
        repository: repository,
        home: Scaffold(
          body: InventoryScreen(membership: _membership('administrador')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = _l10nOf(tester, InventoryScreen);

    expect(find.text(l10n.inventoryNewInStore), findsOneWidget);
    expect(find.text(l10n.inventoryNewInWarehouse), findsOneWidget);

    await tester.tap(find.byKey(const Key('newInWarehouseButton')));
    await tester.pumpAndSettle();

    expect(find.byType(NewProductScreen), findsOneWidget);
    expect(
      find.text(l10n.productCatalogSubtitle('Almacén principal')),
      findsOneWidget,
    );
    expect(repository.calls, contains('loadFormData:almacen'));
  });

  testWidgets('tienda guarda precios, niveles y botones de venta rápida', (
    tester,
  ) async {
    final repository = FakeProductRepository();
    await _pumpNewProduct(tester, repository);
    final l10n = _l10nOf(tester, NewProductScreen);

    await tester.enterText(
      find.byKey(const Key('productNameField')),
      'Café molido',
    );
    await tester.enterText(
      find.byKey(const Key('productSkuField')),
      'CAF-001',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('tab_1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tierLabel_0')), findsNothing);
    expect(find.text(l10n.productPriceTiersHint), findsOneWidget);

    await tester.enterText(find.byKey(const Key('costField')), '12,50');
    await tester.enterText(find.byKey(const Key('priceField')), '25.75');
    await tester.pump();

    await _tapVisible(tester, find.byKey(const Key('addTierButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('tierLabel_0')), 'Por docena');
    await tester.enterText(find.byKey(const Key('tierDesde_0')), '12');
    await tester.enterText(
      find.byKey(const Key('tierPrice_0')),
      '22.123456',
    );

    await _tapVisible(tester, find.byKey(const Key('addQuickButtonButton')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('quickButtonLabel_0')),
      'Docena',
    );
    await tester.enterText(find.byKey(const Key('quickButtonQty_0')), '12');

    await _tapVisible(tester, find.byKey(const Key('allowNoStockSwitch')));
    await _tapVisible(tester, find.byKey(const Key('stockMinField')));
    await tester.enterText(find.byKey(const Key('stockMinField')), '3');
    await _selectDropdown(
      tester,
      const Key('availabilityDropdown'),
      l10n.productAvailabilityBackorder,
    );

    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pumpAndSettle();

    expect(repository.savedProducts, hasLength(1));
    final product = repository.savedProducts.single;
    expect(product['costo_centavos'], 1250);
    expect(product['precios'], [
      {
        'desde': 1,
        'precio_micros': 25750000,
        'etiqueta': 'Precio venta normal',
      },
      {
        'desde': 12,
        'precio_micros': 22123456,
        'etiqueta': 'Por docena',
      },
    ]);
    expect(product['disponible_pos'], true);
    expect(product['venta_habilitada'], true);
    expect(product['permite_sin_stock'], true);
    expect(product['stock_minimo'], 3);
    expect(product['disponibilidad'], 'bajo_pedido');
    expect(product['botones_venta_rapida'], [
      {'cantidad': 12, 'etiqueta': 'Docena'},
    ]);
    expect(product['activo'], true);
  });

  testWidgets('valida niveles y botones de venta rápida', (tester) async {
    final repository = FakeProductRepository();
    await _pumpNewProduct(tester, repository);
    final l10n = _l10nOf(tester, NewProductScreen);

    await tester.enterText(
      find.byKey(const Key('productNameField')),
      'Producto',
    );
    await tester.enterText(find.byKey(const Key('productSkuField')), 'SKU-1');
    await tester.pump();

    await tester.tap(find.byKey(const Key('tab_1')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const Key('addTierButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('tierDesde_0')), '2');
    await tester.enterText(find.byKey(const Key('tierPrice_0')), '10');

    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.productPriceRequiredForLevels), findsOneWidget);
    expect(repository.saveCalls, isEmpty);

    await tester.enterText(find.byKey(const Key('priceField')), '10');
    await _tapVisible(tester, find.byKey(const Key('addTierButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('tierDesde_1')), '2');
    await tester.enterText(find.byKey(const Key('tierPrice_1')), '9');

    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.productTierFromDuplicate), findsOneWidget);
    expect(repository.saveCalls, isEmpty);

    await tester.enterText(find.byKey(const Key('tierDesde_1')), '3');
    await _tapVisible(tester, find.byKey(const Key('addQuickButtonButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.productQuickButtonQtyInvalid), findsOneWidget);
    expect(repository.saveCalls, isEmpty);

    await tester.enterText(find.byKey(const Key('quickButtonQty_0')), '5');
    await _tapVisible(tester, find.byKey(const Key('addQuickButtonButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('quickButtonQty_1')), '5');
    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.productQuickButtonQtyDuplicate), findsOneWidget);
    expect(repository.saveCalls, isEmpty);
  });

  testWidgets('almacén: valoración inicial, stock vacío y switch de precio', (
    tester,
  ) async {
    final repository = FakeProductRepository();
    await _pumpNewProduct(tester, repository, locationType: 'almacen');

    await tester.enterText(
      find.byKey(const Key('productNameField')),
      'Arroz',
    );
    await tester.enterText(find.byKey(const Key('productSkuField')), 'ARR-1');
    await _tapVisible(tester, find.byKey(const Key('quantityPlus')));
    await _tapVisible(tester, find.byKey(const Key('quantityPlus')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('tab_1')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byKey(const Key('stockMinField'))).controller?.text,
      isEmpty,
    );
    expect(
      tester.widget<TextField>(find.byKey(const Key('stockMaxField'))).controller?.text,
      isEmpty,
    );
    expect(
      tester.widget<TextField>(find.byKey(const Key('stockTargetField'))).controller?.text,
      isEmpty,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('reorderPointField')))
          .controller
          ?.text,
      isEmpty,
    );
    expect(find.byKey(const Key('priceField')), findsNothing);

    await tester.enterText(find.byKey(const Key('costField')), '10,50');
    await tester.pump();
    expect(find.text('Bs. 21.00'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('stockMinField')), '5');
    await tester.enterText(find.byKey(const Key('stockMaxField')), '20');
    await tester.enterText(find.byKey(const Key('stockTargetField')), '10');
    await tester.enterText(find.byKey(const Key('reorderPointField')), '4');

    await _tapVisible(tester, find.byKey(const Key('warehouseSalesSwitch')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('priceField')), '15,5');

    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pumpAndSettle();

    final product = repository.savedProducts.single;
    expect(product['costo_centavos'], 1050);
    expect(product['precios'], [
      {
        'desde': 1,
        'precio_micros': 15500000,
        'etiqueta': 'Precio venta normal',
      },
    ]);
    expect(product['stock_minimo'], 5);
    expect(product['stock_maximo'], 20);
    expect(product['stock_objetivo'], 10);
    expect(product['punto_reposicion'], 4);
    expect(product['venta_habilitada'], true);
    expect(product.containsKey('disponible_pos'), isFalse);
  });

  testWidgets('almacenero no ve costo, precios, niveles ni estado', (
    tester,
  ) async {
    final repository = FakeProductRepository(role: 'almacenero');
    await _pumpNewProduct(tester, repository);
    final l10n = _l10nOf(tester, NewProductScreen);

    await tester.tap(find.byKey(const Key('tab_1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('costField')), findsNothing);
    expect(find.byKey(const Key('priceField')), findsNothing);
    expect(find.text(l10n.productCostsPricesTitle), findsNothing);
    expect(find.text(l10n.productPriceTiersTitle), findsNothing);
    expect(find.byKey(const Key('addTierButton')), findsNothing);

    await tester.tap(find.byKey(const Key('tab_2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('statusActiveButton')), findsNothing);
    expect(find.byKey(const Key('currencyDropdown')), findsNothing);
    await _tapVisible(tester, find.byKey(const Key('useVariantsSwitch')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('variantPrice_0')), findsNothing);
    expect(find.byKey(const Key('variantSku_0')), findsOneWidget);
  });

  testWidgets('almacenero en almacén no ve costo ni switch de precio', (
    tester,
  ) async {
    final repository = FakeProductRepository(role: 'almacenero');
    await _pumpNewProduct(tester, repository, locationType: 'almacen');
    final l10n = _l10nOf(tester, NewProductScreen);

    await tester.tap(find.byKey(const Key('tab_1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('costField')), findsNothing);
    expect(find.byKey(const Key('warehouseSalesSwitch')), findsNothing);
    expect(find.text(l10n.productWarehouseCostTitle), findsNothing);
    expect(find.byKey(const Key('stockMinField')), findsOneWidget);
  });

  testWidgets('guardar y otro en blanco limpia precios y avanzado', (
    tester,
  ) async {
    final repository = FakeProductRepository();
    await _pumpNewProduct(tester, repository);
    final l10n = _l10nOf(tester, NewProductScreen);

    await tester.enterText(
      find.byKey(const Key('productNameField')),
      'Producto',
    );
    await tester.enterText(find.byKey(const Key('productSkuField')), 'SKU-1');
    await tester.tap(find.byKey(const Key('tab_1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('costField')), '5');
    await tester.enterText(find.byKey(const Key('priceField')), '10');
    await tester.enterText(find.byKey(const Key('stockMinField')), '2');
    await _tapVisible(tester, find.byKey(const Key('addTierButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('tierLabel_0')), 'Mayor');
    await tester.enterText(find.byKey(const Key('tierDesde_0')), '6');
    await tester.enterText(find.byKey(const Key('tierPrice_0')), '8');
    await _tapVisible(tester, find.byKey(const Key('addQuickButtonButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('quickButtonQty_0')), '6');

    await tester.tap(find.byKey(const Key('tab_2')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const Key('useVariantsSwitch')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('variantName_0')), 'Grande');
    await tester.enterText(find.byKey(const Key('variantSku_0')), 'SKU-G');
    await tester.enterText(find.byKey(const Key('variantPrice_0')), '12');
    await tester.enterText(find.byKey(const Key('variantStock_0')), '4');
    await _tapVisible(tester, find.byKey(const Key('techInfoField')));
    await tester.enterText(find.byKey(const Key('techInfoField')), '500 g');

    await tester.tap(find.byKey(const Key('saveAnotherButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveBlankOption')));
    await tester.pumpAndSettle();

    expect(repository.savedProducts, hasLength(1));
    await tester.tap(find.byKey(const Key('tab_1')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byKey(const Key('costField'))).controller?.text,
      isEmpty,
    );
    expect(
      tester.widget<TextField>(find.byKey(const Key('priceField'))).controller?.text,
      isEmpty,
    );
    expect(
      tester.widget<TextField>(find.byKey(const Key('stockMinField'))).controller?.text,
      isEmpty,
    );
    expect(find.byKey(const Key('tierLabel_0')), findsNothing);
    expect(find.byKey(const Key('quickButtonQty_0')), findsNothing);

    await tester.tap(find.byKey(const Key('tab_2')));
    await tester.pumpAndSettle();
    final variantsSwitch = tester.widget<Switch>(
      find.byKey(const Key('useVariantsSwitch')),
    );
    expect(variantsSwitch.value, isFalse);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('techInfoField')))
          .controller
          ?.text,
      isEmpty,
    );
    expect(find.byKey(const Key('variantName_0')), findsNothing);
    expect(l10n.productTabAdvanced, isNotEmpty);
  });

  testWidgets('con los mismos datos conserva precios y stock', (
    tester,
  ) async {
    final repository = FakeProductRepository();
    await _pumpNewProduct(tester, repository);

    await tester.enterText(
      find.byKey(const Key('productNameField')),
      'Original',
    );
    await tester.enterText(find.byKey(const Key('productSkuField')), 'SKU-1');
    await tester.tap(find.byKey(const Key('tab_1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('costField')), '5');
    await tester.enterText(find.byKey(const Key('priceField')), '10');
    await tester.enterText(find.byKey(const Key('stockMinField')), '2');
    await _tapVisible(tester, find.byKey(const Key('addTierButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('tierDesde_0')), '6');
    await tester.enterText(find.byKey(const Key('tierPrice_0')), '8');

    await tester.tap(find.byKey(const Key('saveAnotherButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveSameDataOption')));
    await tester.pumpAndSettle();

    expect(repository.savedProducts, hasLength(1));
    await tester.tap(find.byKey(const Key('tab_1')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byKey(const Key('costField'))).controller?.text,
      '5',
    );
    expect(
      tester.widget<TextField>(find.byKey(const Key('priceField'))).controller?.text,
      '10',
    );
    expect(
      tester.widget<TextField>(find.byKey(const Key('stockMinField'))).controller?.text,
      '2',
    );
    expect(find.byKey(const Key('tierDesde_0')), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab_0')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('productNameField')),
      'Segundo',
    );
    await tester.enterText(find.byKey(const Key('productSkuField')), 'SKU-2');
    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pumpAndSettle();

    expect(repository.savedProducts, hasLength(2));
    final second = repository.savedProducts.last;
    expect(second['costo_centavos'], 500);
    expect(second['precios'], [
      {
        'desde': 1,
        'precio_micros': 10000000,
        'etiqueta': 'Precio venta normal',
      },
      {
        'desde': 6,
        'precio_micros': 8000000,
        'etiqueta': '',
      },
    ]);
    expect(second['stock_minimo'], 2);
  });

  testWidgets('el escáner coloca el código en el campo de barras', (
    tester,
  ) async {
    final repository = FakeProductRepository();
    await _pumpNewProduct(
      tester,
      repository,
      scanner: (_) async => '7771234567890',
    );

    await _tapVisible(tester, find.byKey(const Key('cameraBarcodeButton')));
    await tester.pumpAndSettle();

    final barcodeField = tester.widget<TextField>(
      find.byKey(const Key('barcodeField')),
    );
    expect(barcodeField.controller?.text, '7771234567890');
  });

  testWidgets('elegir de Galería y guardar sube la foto del producto', (
    tester,
  ) async {
    final repository = FakeProductRepository();
    final jpegBytes = Uint8List.fromList([
      0xFF,
      0xD8,
      0xFF,
      0xE0,
      0x00,
      0x10,
    ]);
    bool? pickedFromCamera;
    await _pumpNewProduct(
      tester,
      repository,
      photoPicker: (fromCamera) async {
        pickedFromCamera = fromCamera;
        return jpegBytes;
      },
    );

    await _tapVisible(tester, find.byKey(const Key('photoBox')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Galería'));
    await tester.pumpAndSettle();
    expect(pickedFromCamera, isFalse);

    await tester.enterText(
      find.byKey(const Key('productNameField')),
      'Producto con foto',
    );
    await tester.enterText(
      find.byKey(const Key('productSkuField')),
      'SKU-FOTO',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pumpAndSettle();

    expect(repository.savedProducts, hasLength(1));
    final productId = repository.savedProducts.single['id'];
    expect(repository.uploadPhotoCalls, hasLength(1));
    final upload = repository.uploadPhotoCalls.single;
    expect(upload['empresaId'], 'empresa-1');
    expect(upload['productId'], productId);
    expect(upload['contentType'], 'image/jpeg');
    expect(upload['bytes'], jpegBytes);
  });

  testWidgets('si falla la subida permite reintentar sin guardar de nuevo', (
    tester,
  ) async {
    final repository = FakeProductRepository()..failFirstUploadPhoto = true;
    final jpegBytes = Uint8List.fromList([
      0xFF,
      0xD8,
      0xFF,
      0xE0,
      0x00,
      0x10,
    ]);
    await _pumpNewProduct(
      tester,
      repository,
      photoPicker: (_) async => jpegBytes,
    );

    await _tapVisible(tester, find.byKey(const Key('photoBox')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Galería'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('productNameField')),
      'Producto con foto',
    );
    await tester.enterText(
      find.byKey(const Key('productSkuField')),
      'SKU-FOTO',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('saveProductButton')));
    await tester.pump(); await tester.pump(const Duration(seconds: 1));

    expect(find.text('El producto se guardó'), findsOneWidget);
    expect(find.text('No se pudo subir la foto.'), findsOneWidget);
    expect(repository.uploadPhotoCalls, hasLength(1));
    expect(repository.saveCalls, hasLength(1));

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('No se pudo subir la foto.'), findsNothing);
    expect(repository.uploadPhotoCalls, hasLength(2));
    expect(repository.saveCalls, hasLength(1));
    expect(repository.savedProducts, hasLength(1));
  });
}
