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

CatalogData _data({required List<CatalogProduct> products}) {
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
    precios: const [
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
}
