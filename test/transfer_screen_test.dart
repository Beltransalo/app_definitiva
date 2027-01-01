import 'package:app_definitiva/core/theme/app_theme.dart';
import 'package:app_definitiva/features/inventory/data/inventory_list.dart';
import 'package:app_definitiva/features/inventory/data/product_photo_url.dart';
import 'package:app_definitiva/features/inventory/data/transfer_repository.dart';
import 'package:app_definitiva/features/inventory/presentation/transfer_screen.dart';
import 'package:app_definitiva/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeTransferRepository implements TransferRepository {
  _FakeTransferRepository({
    required this.setup,
    required this.stock,
    this.failures = 0,
  });

  final TransferSetup setup;
  final TransferProductStock stock;
  int failures;
  final List<TransferRequest> requests = [];
  final List<({String productoId, String origenId})> stockCalls = [];

  @override
  Future<TransferSetup> loadSetup() async => setup;

  @override
  Future<TransferProductStock> loadProductStock({
    required String productoId,
    required String origenId,
  }) async {
    stockCalls.add((productoId: productoId, origenId: origenId));
    return stock;
  }

  @override
  Future<void> register(TransferRequest request) async {
    requests.add(request);
    if (failures > 0) {
      failures -= 1;
      throw const TransferRepositoryException(TransferErrorKind.unknown);
    }
  }
}

TransferSetup _setup() {
  return const TransferSetup(
    locations: [
      TransferLocation(id: 'tienda-1', nombre: 'Tienda Central', tipo: 'tienda'),
      TransferLocation(
        id: 'almacen-1',
        nombre: 'Almacén Principal',
        tipo: 'almacen',
      ),
    ],
    reasons: [
      TransferReason(
        id: 'r-repo',
        codigo: 'reposicion_tienda',
        nombreEs: 'Reposición tienda',
      ),
      TransferReason(
        id: 'r-dev',
        codigo: 'devolucion_almacen',
        nombreEs: 'Devolución a almacén',
      ),
      TransferReason(
        id: 'r-otro',
        codigo: 'otro',
        nombreEs: 'Otro',
        esOtro: true,
      ),
    ],
  );
}

InventoryList _inventory({
  String? ubicacionId,
  String? itemId,
  int cantidad = 10,
  int stockAlmacen = 3,
}) {
  final id = itemId ?? 'p-1';
  return InventoryList(
    ubicacionId: ubicacionId,
    items: [
      InventoryItem(
        id: id,
        nombre: 'Quinua Real',
        sku: 'ALI-QUI-001',
        codigoBarras: '12345678',
        codigos: const ['EXTRA-9'],
        categoriaNombre: 'Alimentos',
        unidadMedida: 'kg',
        cantidad: ubicacionId == 'almacen-1' ? stockAlmacen : cantidad,
      ),
      const InventoryItem(
        id: 'p-2',
        nombre: 'Aceite Vegetal',
        sku: 'ALI-ACE-002',
        categoriaNombre: 'Alimentos',
        unidadMedida: 'Bot',
        cantidad: 6,
      ),
    ],
  );
}

Widget _app(
  _FakeTransferRepository repository, {
  String? initialOrigenId,
}) {
  final tienda = _inventory(ubicacionId: 'tienda-1');
  final almacen = _inventory(ubicacionId: 'almacen-1');
  return ProviderScope(
    overrides: [
      transferSetupProvider.overrideWith((ref) async => repository.setup),
      transferRepositoryProvider.overrideWithValue(repository),
      inventoryListProvider.overrideWith((ref, tipo) async {
        return tipo == 'almacen' ? almacen : tienda;
      }),
      productPhotoUrlProvider.overrideWith((ref, path) async => null),
    ],
    child: MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      home: TransferScreen(initialOrigenId: initialOrigenId),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  _FakeTransferRepository repository, {
  String? initialOrigenId,
}) async {
  await tester.binding.setSurfaceSize(const Size(800, 3000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    _app(repository, initialOrigenId: initialOrigenId),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _pickProduct(WidgetTester tester, String itemId) async {
  final choose = find.byKey(const Key('transferSelectProductButton'));
  final change = find.byKey(const Key('transferChangeProduct'));
  await tester.tap(choose.evaluate().isNotEmpty ? choose : change);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(find.byKey(ValueKey('transferPickerItem-$itemId')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

Future<void> _enterQuantity(WidgetTester tester, String value) async {
  await tester.enterText(
    find.byKey(const Key('transferQuantityField')),
    value,
  );
  await tester.pump();
}

void main() {
  testWidgets('confirma y envía origen, destino y cantidad', (tester) async {
    final repository = _FakeTransferRepository(
      setup: _setup(),
      stock: const TransferProductStock(
        controlaVencimiento: false,
        stockByLocation: {'tienda-1': 10, 'almacen-1': 3},
        rackByLocation: {'tienda-1': 'A-01'},
      ),
    );
    await _pump(tester, repository, initialOrigenId: 'tienda-1');

    expect(find.text('Transferir stock'), findsOneWidget);
    expect(find.text('Origen: Tienda Central'), findsOneWidget);
    expect(find.textContaining('TRF'), findsNothing);

    await _pickProduct(tester, 'p-1');
    expect(find.text('Quinua Real'), findsOneWidget);
    expect(repository.stockCalls.last.origenId, 'tienda-1');

    await _enterQuantity(tester, '4');
    await tester.tap(find.byKey(const Key('transferConfirmButton')));
    await tester.pump();
    await tester.pump();

    expect(repository.requests, hasLength(1));
    final request = repository.requests.single;
    expect(request.origenId, 'tienda-1');
    expect(request.destinoId, 'almacen-1');
    expect(request.motivoId, 'r-dev');
    expect(request.lineas.single.productoId, 'p-1');
    expect(request.lineas.single.cantidad, 4);

    expect(find.text('Transferencia registrada'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('el reintento tras error usa el mismo movimientoId', (
    tester,
  ) async {
    final repository = _FakeTransferRepository(
      setup: _setup(),
      stock: const TransferProductStock(
        controlaVencimiento: false,
        stockByLocation: {'tienda-1': 10, 'almacen-1': 3},
      ),
      failures: 1,
    );
    await _pump(tester, repository, initialOrigenId: 'tienda-1');

    await _pickProduct(tester, 'p-1');
    await _enterQuantity(tester, '2');
    await tester.tap(find.byKey(const Key('transferConfirmButton')));
    await tester.pump();
    await tester.pump();
    expect(repository.requests, hasLength(1));

    await tester.tap(find.byKey(const Key('transferConfirmButton')));
    await tester.pump();
    await tester.pump();
    expect(repository.requests, hasLength(2));
    expect(
      repository.requests[1].movimientoId,
      repository.requests[0].movimientoId,
    );
    expect(
      repository.requests[1].claveIdempotencia,
      repository.requests[0].claveIdempotencia,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('vencidos piden confirmación', (tester) async {
    final repository = _FakeTransferRepository(
      setup: _setup(),
      stock: const TransferProductStock(
        controlaVencimiento: true,
        stockByLocation: {'tienda-1': 5, 'almacen-1': 0},
        originLots: [
          TransferLot(
            fechaVencimiento: '2020-01-01',
            codigoLote: 'L-1',
            cantidad: 5,
          ),
        ],
      ),
    );
    await _pump(tester, repository, initialOrigenId: 'tienda-1');

    await _pickProduct(tester, 'p-1');
    await _enterQuantity(tester, '2');
    await tester.tap(find.byKey(const Key('transferConfirmButton')));
    await tester.pump();
    await tester.pump();

    expect(find.text('Confirmar transferencia con vencidos'), findsOneWidget);
    expect(repository.requests, isEmpty);

    await tester.tap(find.byKey(const Key('transferExpiredConfirmButton')));
    await tester.pump();
    await tester.pump();

    expect(repository.requests, hasLength(1));
    expect(repository.requests.single.lineas.single.fechaVencimiento, '2020-01-01');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
