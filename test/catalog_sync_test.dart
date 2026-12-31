import 'package:app_definitiva/core/database/app_database.dart';
import 'package:app_definitiva/features/catalog/data/catalog_remote.dart';
import 'package:app_definitiva/features/catalog/data/catalog_sync.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeCatalogRemote implements CatalogRemote {
  CatalogData? data;
  Object? error;
  int calls = 0;

  @override
  Future<CatalogData> fetchCatalog() async {
    calls++;
    if (error != null) {
      throw error!;
    }
    return data ?? const CatalogData();
  }
}

CatalogData _data({
  required List<CatalogProduct> products,
  List<CatalogPrice>? precios,
  List<CatalogProductConfig> configs = const [],
  List<CatalogPosition> posiciones = const [],
  List<CatalogProductCode> codigos = const [],
}) {
  return CatalogData(
    ubicaciones: const [
      CatalogLocation(
        id: 'loc-1',
        nombre: 'Tienda central',
        tipo: 'tienda',
        activa: true,
      ),
    ],
    categorias: const [
      CatalogCategory(
        id: 'cat-1',
        categoriaPadreId: null,
        nombre: 'Bebidas',
        activa: true,
      ),
    ],
    productos: products,
    precios:
        precios ??
        const [
          CatalogPrice(
            id: 'price-1',
            productoId: 'prod-1',
            desde: 1,
            precioMicros: 7500000,
          ),
        ],
    stock: const [
      CatalogStock(
        productoId: 'prod-1',
        ubicacionId: 'loc-1',
        cantidad: 12,
      ),
    ],
    configs: configs,
    posiciones: posiciones,
    codigos: codigos,
  );
}

CatalogProduct _product1() {
  return const CatalogProduct(
    id: 'prod-1',
    nombre: 'Café molido',
    sku: 'CAF-1',
    codigoBarras: '123456789',
    categoriaId: 'cat-1',
    unidadMedida: 'unidad',
    marca: 'Marca',
    stockMinimo: 2,
    activo: true,
    busqueda: 'cafe molido marca caf-1',
  );
}

AppDatabase _openDatabase() {
  final database = AppDatabase(NativeDatabase.memory());
  addTearDown(database.close);
  return database;
}

void main() {
  test('guarda y busca por nombre normalizado y por código', () async {
    final database = _openDatabase();
    final remote = _FakeCatalogRemote()
      ..data = _data(products: [_product1()]);

    await CatalogSync(remote, database).sync('usuario-1');

    final byName = await database.searchProducts('usuario-1', '  CAFÉ  ');
    expect(byName, hasLength(1));
    expect(byName.single.product.id, 'prod-1');
    expect(byName.single.product.nombre, 'Café molido');
    expect(byName.single.prices, hasLength(1));
    expect(byName.single.prices.single.precioMicros, 7500000);
    expect(byName.single.stock, hasLength(1));
    expect(byName.single.stock.single.cantidad, 12);

    final byCode = await database.searchProducts('usuario-1', '123456');
    expect(byCode, hasLength(1));
    expect(byCode.single.product.id, 'prod-1');
  });

  test('un fallo a mitad conserva lo anterior', () async {
    final database = _openDatabase();
    final remote = _FakeCatalogRemote()
      ..data = _data(products: [_product1()]);

    await CatalogSync(remote, database).sync('usuario-1');
    remote.error = Exception('sin conexión');

    await CatalogSync(remote, database).sync('usuario-1');

    final results = await database.searchProducts('usuario-1', 'cafe');
    expect(results, hasLength(1));
    expect(results.single.product.id, 'prod-1');
    expect(remote.calls, 2);
  });

  test('otro usuario no ve los datos', () async {
    final database = _openDatabase();
    final remote = _FakeCatalogRemote()
      ..data = _data(products: [_product1()]);

    await CatalogSync(remote, database).sync('usuario-1');

    final results = await database.searchProducts('usuario-2', 'cafe');
    expect(results, isEmpty);
  });

  test('un producto eliminado desaparece al sincronizar', () async {
    final database = _openDatabase();
    final remote = _FakeCatalogRemote()
      ..data = _data(
        products: [
          _product1(),
          const CatalogProduct(
            id: 'prod-2',
            nombre: 'Agua',
            busqueda: 'agua',
          ),
        ],
      );

    await CatalogSync(remote, database).sync('usuario-1');
    expect(await database.searchProducts('usuario-1', 'agua'), hasLength(1));

    remote.data = _data(products: [_product1()]);
    await CatalogSync(remote, database).sync('usuario-1');

    expect(await database.searchProducts('usuario-1', 'agua'), isEmpty);
    expect(
      await database.searchProducts('usuario-1', 'cafe'),
      hasLength(1),
    );
  });

  test('busca por código extra sin duplicar y devuelve la etiqueta', () async {
    final database = _openDatabase();
    final remote = _FakeCatalogRemote()
      ..data = _data(
        products: [_product1()],
        precios: const [
          CatalogPrice(
            id: 'price-1',
            productoId: 'prod-1',
            desde: 1,
            precioMicros: 7500000,
            etiqueta: 'Precio normal',
          ),
        ],
        codigos: const [
          CatalogProductCode(productoId: 'prod-1', codigo: 'cafe-extra'),
        ],
      );

    await CatalogSync(remote, database).sync('usuario-1');

    final byExtraCode = await database.searchProducts(
      'usuario-1',
      'extra',
    );
    expect(byExtraCode, hasLength(1));
    expect(byExtraCode.single.product.id, 'prod-1');
    expect(byExtraCode.single.prices.single.etiqueta, 'Precio normal');

    final byNameAndCode = await database.searchProducts('usuario-1', 'cafe');
    expect(byNameAndCode, hasLength(1));
    expect(byNameAndCode.single.prices.single.etiqueta, 'Precio normal');
  });

  test('guarda config y posiciones y las reemplaza en la siguiente descarga', () async {
    final database = _openDatabase();
    final remote = _FakeCatalogRemote()
      ..data = _data(
        products: [_product1()],
        configs: const [
          CatalogProductConfig(
            productoId: 'prod-1',
            ubicacionId: 'loc-1',
            stockMinimo: null,
            stockMaximo: 20,
            stockObjetivo: 10,
            puntoReposicion: 3,
          ),
        ],
        posiciones: const [
          CatalogPosition(
            id: 'pos-1',
            productoId: 'prod-1',
            ubicacionId: 'loc-1',
            posicion: 'Estante A',
          ),
        ],
      );

    await CatalogSync(remote, database).sync('usuario-1');

    final configs = await database
        .select(database.productoUbicacionConfig)
        .get();
    expect(configs, hasLength(1));
    expect(configs.single.productoId, 'prod-1');
    expect(configs.single.ubicacionId, 'loc-1');
    expect(configs.single.stockMinimo, isNull);
    expect(configs.single.stockMaximo, 20);
    expect(configs.single.stockObjetivo, 10);
    expect(configs.single.puntoReposicion, 3);

    final posiciones = await database.select(database.productoPosiciones).get();
    expect(posiciones, hasLength(1));
    expect(posiciones.single.id, 'pos-1');
    expect(posiciones.single.posicion, 'Estante A');

    remote.data = _data(
      products: [_product1()],
      configs: const [
        CatalogProductConfig(
          productoId: 'prod-1',
          ubicacionId: 'loc-1',
          stockMinimo: 1,
        ),
      ],
      posiciones: const [
        CatalogPosition(
          id: 'pos-2',
          productoId: 'prod-1',
          ubicacionId: 'loc-1',
          posicion: 'Mostrador',
        ),
      ],
    );
    await CatalogSync(remote, database).sync('usuario-1');

    final replacedConfigs = await database
        .select(database.productoUbicacionConfig)
        .get();
    expect(replacedConfigs, hasLength(1));
    expect(replacedConfigs.single.stockMinimo, 1);
    expect(replacedConfigs.single.stockMaximo, isNull);
    expect(replacedConfigs.single.stockObjetivo, isNull);
    expect(replacedConfigs.single.puntoReposicion, isNull);

    final replacedPosiciones = await database
        .select(database.productoPosiciones)
        .get();
    expect(replacedPosiciones, hasLength(1));
    expect(replacedPosiciones.single.id, 'pos-2');
    expect(replacedPosiciones.single.posicion, 'Mostrador');
  });
}
