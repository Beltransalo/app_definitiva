import 'package:app_definitiva/core/theme/app_theme.dart';
import 'package:app_definitiva/features/company/data/company_repository.dart';
import 'package:app_definitiva/features/inventory/data/product_repository.dart';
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
}) {
  return ProviderScope(
    overrides: [productRepositoryProvider.overrideWithValue(repository)],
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
}) async {
  await tester.pumpWidget(
    _app(
      repository: repository,
      home: NewProductScreen(locationType: locationType),
    ),
  );
  await tester.pumpAndSettle();
}

AppLocalizations _l10nOf(WidgetTester tester, Type type) {
  return AppLocalizations.of(tester.element(find.byType(type)));
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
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
}
