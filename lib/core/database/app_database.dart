import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

class CatalogLocation {
  const CatalogLocation({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.activa,
  });

  final String id;
  final String nombre;
  final String tipo;
  final bool activa;
}

class CatalogCategory {
  const CatalogCategory({
    required this.id,
    required this.categoriaPadreId,
    required this.nombre,
    required this.activa,
  });

  final String id;
  final String? categoriaPadreId;
  final String nombre;
  final bool activa;
}

class CatalogProduct {
  const CatalogProduct({
    required this.id,
    required this.nombre,
    this.sku,
    this.codigoBarras,
    this.categoriaId,
    this.subcategoriaId,
    this.unidadMedida,
    this.marca,
    this.stockMinimo = 0,
    this.fotoRuta,
    this.activo = true,
    this.busqueda,
  });

  final String id;
  final String nombre;
  final String? sku;
  final String? codigoBarras;
  final String? categoriaId;
  final String? subcategoriaId;
  final String? unidadMedida;
  final String? marca;
  final int stockMinimo;
  final String? fotoRuta;
  final bool activo;
  final String? busqueda;
}

class CatalogPrice {
  const CatalogPrice({
    required this.id,
    required this.productoId,
    required this.desde,
    required this.precioMicros,
    this.etiqueta,
  });

  final String id;
  final String productoId;
  final int desde;
  final int precioMicros;
  final String? etiqueta;
}

class CatalogStock {
  const CatalogStock({
    required this.productoId,
    required this.ubicacionId,
    required this.cantidad,
  });

  final String productoId;
  final String ubicacionId;
  final int cantidad;
}

class CatalogProductConfig {
  const CatalogProductConfig({
    required this.productoId,
    required this.ubicacionId,
    this.stockMinimo,
    this.stockMaximo,
    this.stockObjetivo,
    this.puntoReposicion,
  });

  final String productoId;
  final String ubicacionId;
  final int? stockMinimo;
  final int? stockMaximo;
  final int? stockObjetivo;
  final int? puntoReposicion;
}

class CatalogPosition {
  const CatalogPosition({
    required this.id,
    required this.productoId,
    required this.ubicacionId,
    required this.posicion,
  });

  final String id;
  final String productoId;
  final String ubicacionId;
  final String posicion;
}

class CatalogProductCode {
  const CatalogProductCode({
    required this.productoId,
    required this.codigo,
  });

  final String productoId;
  final String codigo;
}

class CatalogData {
  const CatalogData({
    this.ubicaciones = const [],
    this.categorias = const [],
    this.productos = const [],
    this.precios = const [],
    this.stock = const [],
    this.configs = const [],
    this.posiciones = const [],
    this.codigos = const [],
  });

  final List<CatalogLocation> ubicaciones;
  final List<CatalogCategory> categorias;
  final List<CatalogProduct> productos;
  final List<CatalogPrice> precios;
  final List<CatalogStock> stock;
  final List<CatalogProductConfig> configs;
  final List<CatalogPosition> posiciones;
  final List<CatalogProductCode> codigos;
}

class ProductSearchResult {
  const ProductSearchResult({
    required this.product,
    required this.prices,
    required this.stock,
  });

  final CatalogProduct product;
  final List<CatalogPrice> prices;
  final List<CatalogStock> stock;
}

class CachedMemberships extends Table {
  TextColumn get userId => text()();
  TextColumn get companyName => text()();
  TextColumn get countryCode => text()();
  TextColumn get currency => text()();
  TextColumn get memberName => text()();
  TextColumn get role => text()();
  TextColumn get locationName => text()();
  TextColumn get locationType => text()();
  DateTimeColumn get syncedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {userId};
}

@DataClassName('LocalUbicacion')
class Ubicaciones extends Table {
  TextColumn get id => text()();
  TextColumn get nombre => text()();
  TextColumn get tipo => text()();
  BoolColumn get activa => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LocalCategoria')
class Categorias extends Table {
  TextColumn get id => text()();
  TextColumn get categoriaPadreId => text().nullable()();
  TextColumn get nombre => text()();
  BoolColumn get activa => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LocalProducto')
class Productos extends Table {
  TextColumn get id => text()();
  TextColumn get nombre => text()();
  TextColumn get sku => text().nullable()();
  TextColumn get codigoBarras => text().nullable()();
  TextColumn get categoriaId => text().nullable()();
  TextColumn get subcategoriaId => text().nullable()();
  TextColumn get unidadMedida => text().nullable()();
  TextColumn get marca => text().nullable()();
  IntColumn get stockMinimo => integer()();
  TextColumn get fotoRuta => text().nullable()();
  BoolColumn get activo => boolean()();
  TextColumn get busqueda => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LocalProductoPrecio')
class ProductoPrecios extends Table {
  TextColumn get id => text()();
  TextColumn get productoId => text()();
  IntColumn get desde => integer()();
  IntColumn get precioMicros => integer()();
  TextColumn get etiqueta => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LocalProductoUbicacionConfig')
class ProductoUbicacionConfig extends Table {
  TextColumn get productoId => text()();
  TextColumn get ubicacionId => text()();
  IntColumn get stockMinimo => integer().nullable()();
  IntColumn get stockMaximo => integer().nullable()();
  IntColumn get stockObjetivo => integer().nullable()();
  IntColumn get puntoReposicion => integer().nullable()();

  @override
  Set<Column> get primaryKey => {productoId, ubicacionId};
}

@DataClassName('LocalProductoPosicion')
class ProductoPosiciones extends Table {
  TextColumn get id => text()();
  TextColumn get productoId => text()();
  TextColumn get ubicacionId => text()();
  TextColumn get posicion => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LocalProductoCodigo')
class ProductoCodigos extends Table {
  TextColumn get productoId => text()();
  TextColumn get codigo => text()();

  @override
  Set<Column> get primaryKey => {codigo};
}

@DataClassName('LocalStock')
class Stock extends Table {
  TextColumn get productoId => text()();
  TextColumn get ubicacionId => text()();
  IntColumn get cantidad => integer()();

  @override
  Set<Column> get primaryKey => {productoId, ubicacionId};
}

@DataClassName('CatalogSyncInfoRow')
class CatalogSyncInfo extends Table {
  TextColumn get userId => text()();
  DateTimeColumn get syncedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {userId};
}

@DriftDatabase(
  tables: [
    CachedMemberships,
    Ubicaciones,
    Categorias,
    Productos,
    ProductoPrecios,
    ProductoUbicacionConfig,
    ProductoPosiciones,
    ProductoCodigos,
    Stock,
    CatalogSyncInfo,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'app_definitiva'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(ubicaciones);
            await m.createTable(categorias);
            await m.createTable(productos);
            await m.createTable(productoPrecios);
            await m.createTable(stock);
            await m.createTable(catalogSyncInfo);
          }
          if (from < 3) {
            await m.createTable(productoUbicacionConfig);
            await m.createTable(productoPosiciones);
            await m.createTable(productoCodigos);
          }
          if (from == 2) {
            await m.addColumn(productoPrecios, productoPrecios.etiqueta);
          }
        },
      );

  Future<void> saveMembership({
    required String userId,
    required String companyName,
    required String countryCode,
    required String currency,
    required String memberName,
    required String role,
    required String locationName,
    required String locationType,
    DateTime? syncedAt,
  }) async {
    await into(cachedMemberships).insertOnConflictUpdate(
      CachedMembershipsCompanion.insert(
        userId: userId,
        companyName: companyName,
        countryCode: countryCode,
        currency: currency,
        memberName: memberName,
        role: role,
        locationName: locationName,
        locationType: locationType,
        syncedAt: syncedAt ?? DateTime.now(),
      ),
    );
  }

  Future<CachedMembership?> readMembership(String userId) {
    return (select(cachedMemberships)
          ..where((table) => table.userId.equals(userId)))
        .getSingleOrNull();
  }

  Future<void> deleteMembership(String userId) async {
    await (delete(cachedMemberships)
          ..where((table) => table.userId.equals(userId)))
        .go();
  }

  Future<void> replaceCatalog(String userId, CatalogData data) async {
    await transaction(() async {
      await delete(productoCodigos).go();
      await delete(productoPosiciones).go();
      await delete(productoUbicacionConfig).go();
      await delete(productoPrecios).go();
      await delete(stock).go();
      await delete(productos).go();
      await delete(categorias).go();
      await delete(ubicaciones).go();
      await delete(catalogSyncInfo).go();

      await batch((batch) {
        if (data.ubicaciones.isNotEmpty) {
          batch.insertAll(ubicaciones, [
            for (final item in data.ubicaciones)
              UbicacionesCompanion(
                id: Value(item.id),
                nombre: Value(item.nombre),
                tipo: Value(item.tipo),
                activa: Value(item.activa),
              ),
          ]);
        }
        if (data.categorias.isNotEmpty) {
          batch.insertAll(categorias, [
            for (final item in data.categorias)
              CategoriasCompanion(
                id: Value(item.id),
                categoriaPadreId: Value(item.categoriaPadreId),
                nombre: Value(item.nombre),
                activa: Value(item.activa),
              ),
          ]);
        }
        if (data.productos.isNotEmpty) {
          batch.insertAll(productos, [
            for (final item in data.productos)
              ProductosCompanion(
                id: Value(item.id),
                nombre: Value(item.nombre),
                sku: Value(item.sku),
                codigoBarras: Value(item.codigoBarras),
                categoriaId: Value(item.categoriaId),
                subcategoriaId: Value(item.subcategoriaId),
                unidadMedida: Value(item.unidadMedida),
                marca: Value(item.marca),
                stockMinimo: Value(item.stockMinimo),
                fotoRuta: Value(item.fotoRuta),
                activo: Value(item.activo),
                busqueda: Value(item.busqueda),
              ),
          ]);
        }
        if (data.precios.isNotEmpty) {
          batch.insertAll(productoPrecios, [
            for (final item in data.precios)
              ProductoPreciosCompanion(
                id: Value(item.id),
                productoId: Value(item.productoId),
                desde: Value(item.desde),
                precioMicros: Value(item.precioMicros),
                etiqueta: Value(item.etiqueta),
              ),
          ]);
        }
        if (data.configs.isNotEmpty) {
          batch.insertAll(productoUbicacionConfig, [
            for (final item in data.configs)
              ProductoUbicacionConfigCompanion(
                productoId: Value(item.productoId),
                ubicacionId: Value(item.ubicacionId),
                stockMinimo: Value(item.stockMinimo),
                stockMaximo: Value(item.stockMaximo),
                stockObjetivo: Value(item.stockObjetivo),
                puntoReposicion: Value(item.puntoReposicion),
              ),
          ]);
        }
        if (data.posiciones.isNotEmpty) {
          batch.insertAll(productoPosiciones, [
            for (final item in data.posiciones)
              ProductoPosicionesCompanion(
                id: Value(item.id),
                productoId: Value(item.productoId),
                ubicacionId: Value(item.ubicacionId),
                posicion: Value(item.posicion),
              ),
          ]);
        }
        if (data.codigos.isNotEmpty) {
          batch.insertAll(productoCodigos, [
            for (final item in data.codigos)
              ProductoCodigosCompanion(
                productoId: Value(item.productoId),
                codigo: Value(item.codigo),
              ),
          ]);
        }
        if (data.stock.isNotEmpty) {
          batch.insertAll(stock, [
            for (final item in data.stock)
              StockCompanion(
                productoId: Value(item.productoId),
                ubicacionId: Value(item.ubicacionId),
                cantidad: Value(item.cantidad),
              ),
          ]);
        }
      });

      await into(catalogSyncInfo).insert(
        CatalogSyncInfoCompanion(
          userId: Value(userId),
          syncedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  Future<CatalogData?> readCatalog(String userId) async {
    final syncInfo = await (select(catalogSyncInfo)
          ..where((table) => table.userId.equals(userId)))
        .getSingleOrNull();
    if (syncInfo == null) {
      return null;
    }
    final ubicacionRows = await select(ubicaciones).get();
    final categoriaRows = await select(categorias).get();
    final productoRows = await select(productos).get();
    final precioRows = await select(productoPrecios).get();
    final stockRows = await select(stock).get();
    final configRows = await select(productoUbicacionConfig).get();
    final posicionRows = await select(productoPosiciones).get();
    final codigoRows = await select(productoCodigos).get();

    return CatalogData(
      ubicaciones: [
        for (final row in ubicacionRows)
          CatalogLocation(
            id: row.id,
            nombre: row.nombre,
            tipo: row.tipo,
            activa: row.activa,
          ),
      ],
      categorias: [
        for (final row in categoriaRows)
          CatalogCategory(
            id: row.id,
            categoriaPadreId: row.categoriaPadreId,
            nombre: row.nombre,
            activa: row.activa,
          ),
      ],
      productos: [
        for (final row in productoRows)
          CatalogProduct(
            id: row.id,
            nombre: row.nombre,
            sku: row.sku,
            codigoBarras: row.codigoBarras,
            categoriaId: row.categoriaId,
            subcategoriaId: row.subcategoriaId,
            unidadMedida: row.unidadMedida,
            marca: row.marca,
            stockMinimo: row.stockMinimo,
            fotoRuta: row.fotoRuta,
            activo: row.activo,
            busqueda: row.busqueda,
          ),
      ],
      precios: [
        for (final row in precioRows)
          CatalogPrice(
            id: row.id,
            productoId: row.productoId,
            desde: row.desde,
            precioMicros: row.precioMicros,
            etiqueta: row.etiqueta,
          ),
      ],
      stock: [
        for (final row in stockRows)
          CatalogStock(
            productoId: row.productoId,
            ubicacionId: row.ubicacionId,
            cantidad: row.cantidad,
          ),
      ],
      configs: [
        for (final row in configRows)
          CatalogProductConfig(
            productoId: row.productoId,
            ubicacionId: row.ubicacionId,
            stockMinimo: row.stockMinimo,
            stockMaximo: row.stockMaximo,
            stockObjetivo: row.stockObjetivo,
            puntoReposicion: row.puntoReposicion,
          ),
      ],
      posiciones: [
        for (final row in posicionRows)
          CatalogPosition(
            id: row.id,
            productoId: row.productoId,
            ubicacionId: row.ubicacionId,
            posicion: row.posicion,
          ),
      ],
      codigos: [
        for (final row in codigoRows)
          CatalogProductCode(
            productoId: row.productoId,
            codigo: row.codigo,
          ),
      ],
    );
  }

  Future<List<ProductSearchResult>> searchProducts(
    String userId,
    String texto,
  ) async {
    final syncInfo = await (select(catalogSyncInfo)
          ..where((table) => table.userId.equals(userId)))
        .getSingleOrNull();
    if (syncInfo == null) {
      return const [];
    }
    final raw = texto.trim();
    if (raw.isEmpty) {
      return const [];
    }
    final normalized = normalizeSearchText(raw);
    final codeRows = await (select(productoCodigos)
          ..where((table) => table.codigo.like('%$raw%')))
        .get();
    final codeProductIds = codeRows.map((row) => row.productoId).toSet().toList();
    final rows = await (select(productos)
          ..where((table) {
            final byText =
                table.busqueda.like('%$normalized%') |
                table.codigoBarras.like('%$raw%');
            if (codeProductIds.isEmpty) {
              return byText;
            }
            return byText | table.id.isIn(codeProductIds);
          })
          ..orderBy([
            (table) => OrderingTerm(expression: table.nombre),
          ]))
        .get();
    if (rows.isEmpty) {
      return const [];
    }
    final ids = rows.map((row) => row.id).toList();
    final priceRows = await (select(productoPrecios)
          ..where((table) => table.productoId.isIn(ids))
          ..orderBy([
            (table) => OrderingTerm(expression: table.desde),
          ]))
        .get();
    final stockRows = await (select(stock)
          ..where((table) => table.productoId.isIn(ids))
          ..orderBy([
            (table) => OrderingTerm(expression: table.ubicacionId),
          ]))
        .get();

    final pricesByProduct = <String, List<CatalogPrice>>{};
    for (final row in priceRows) {
      pricesByProduct.putIfAbsent(row.productoId, () => []).add(
            CatalogPrice(
              id: row.id,
              productoId: row.productoId,
              desde: row.desde,
              precioMicros: row.precioMicros,
              etiqueta: row.etiqueta,
            ),
          );
    }
    final stockByProduct = <String, List<CatalogStock>>{};
    for (final row in stockRows) {
      stockByProduct.putIfAbsent(row.productoId, () => []).add(
            CatalogStock(
              productoId: row.productoId,
              ubicacionId: row.ubicacionId,
              cantidad: row.cantidad,
            ),
          );
    }

    return [
      for (final row in rows)
        ProductSearchResult(
          product: CatalogProduct(
            id: row.id,
            nombre: row.nombre,
            sku: row.sku,
            codigoBarras: row.codigoBarras,
            categoriaId: row.categoriaId,
            subcategoriaId: row.subcategoriaId,
            unidadMedida: row.unidadMedida,
            marca: row.marca,
            stockMinimo: row.stockMinimo,
            fotoRuta: row.fotoRuta,
            activo: row.activo,
            busqueda: row.busqueda,
          ),
          prices: pricesByProduct[row.id] ?? const [],
          stock: stockByProduct[row.id] ?? const [],
        ),
    ];
  }
}

String normalizeSearchText(String value) {
  const withAccents = 'áàäâãåéèëêíìïîóòöôõúùüûñç';
  const withoutAccents = 'aaaaaaeeeeiiiiooooouuuunc';
  final input = value.toLowerCase();
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    final index = withAccents.indexOf(char);
    buffer.write(index >= 0 ? withoutAccents[index] : char);
  }
  return buffer.toString();
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
