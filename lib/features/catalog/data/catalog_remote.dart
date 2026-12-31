import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/database/app_database.dart';

abstract class CatalogRemote {
  Future<CatalogData> fetchCatalog();
}

class SupabaseCatalogRemote implements CatalogRemote {
  SupabaseCatalogRemote(this._client);

  static const _pageSize = 1000;

  final SupabaseClient _client;

  @override
  Future<CatalogData> fetchCatalog() async {
    final ubicaciones = await _fetchTable(
      'ubicaciones',
      orderBy: const ['id'],
    );
    final categorias = await _fetchTable(
      'categorias',
      orderBy: const ['id'],
    );
    final productos = await _fetchTable(
      'productos',
      orderBy: const ['id'],
    );
    final precios = await _fetchTable(
      'producto_precios',
      orderBy: const ['id'],
    );
    final stock = await _fetchTable(
      'stock',
      orderBy: const ['producto_id', 'ubicacion_id'],
    );
    final config = await _fetchTable(
      'producto_ubicacion_config',
      orderBy: const ['producto_id', 'ubicacion_id'],
    );
    final posiciones = await _fetchTable(
      'producto_posiciones',
      orderBy: const ['id'],
    );
    final codigos = await _fetchTable(
      'producto_codigos',
      orderBy: const ['codigo'],
    );

    return CatalogData(
      ubicaciones: [
        for (final row in ubicaciones)
          CatalogLocation(
            id: row['id'] as String? ?? '',
            nombre: row['nombre'] as String? ?? '',
            tipo: row['tipo'] as String? ?? '',
            activa: _asBool(row['activa']),
          ),
      ],
      categorias: [
        for (final row in categorias)
          CatalogCategory(
            id: row['id'] as String? ?? '',
            categoriaPadreId: _asString(row['categoria_padre_id']),
            nombre: row['nombre'] as String? ?? '',
            activa: _asBool(row['activa']),
          ),
      ],
      productos: [
        for (final row in productos)
          CatalogProduct(
            id: row['id'] as String? ?? '',
            nombre: row['nombre'] as String? ?? '',
            sku: _asString(row['sku']),
            codigoBarras: _asString(row['codigo_barras']),
            categoriaId: _asString(row['categoria_id']),
            subcategoriaId: _asString(row['subcategoria_id']),
            unidadMedida: _asString(row['unidad_medida']),
            marca: _asString(row['marca']),
            stockMinimo: _asInt(row['stock_minimo']),
            fotoRuta: _asString(row['foto_ruta']),
            activo: _asBool(row['activo']),
            busqueda: _asString(row['busqueda']),
          ),
      ],
      precios: [
        for (final row in precios)
          CatalogPrice(
            id: row['id'] as String? ?? '',
            productoId: row['producto_id'] as String? ?? '',
            desde: _asInt(row['desde']),
            precioMicros: _asInt(row['precio_micros']),
            etiqueta: _asString(row['etiqueta']),
          ),
      ],
      stock: [
        for (final row in stock)
          CatalogStock(
            productoId: row['producto_id'] as String? ?? '',
            ubicacionId: row['ubicacion_id'] as String? ?? '',
            cantidad: _asInt(row['cantidad']),
          ),
      ],
      configs: [
        for (final row in config)
          CatalogProductConfig(
            productoId: row['producto_id'] as String? ?? '',
            ubicacionId: row['ubicacion_id'] as String? ?? '',
            stockMinimo: _asNullableInt(row['stock_minimo']),
            stockMaximo: _asNullableInt(row['stock_maximo']),
            stockObjetivo: _asNullableInt(row['stock_objetivo']),
            puntoReposicion: _asNullableInt(row['punto_reposicion']),
          ),
      ],
      posiciones: [
        for (final row in posiciones)
          CatalogPosition(
            id: row['id'] as String? ?? '',
            productoId: row['producto_id'] as String? ?? '',
            ubicacionId: row['ubicacion_id'] as String? ?? '',
            posicion: row['posicion'] as String? ?? '',
          ),
      ],
      codigos: [
        for (final row in codigos)
          CatalogProductCode(
            productoId: row['producto_id'] as String? ?? '',
            codigo: row['codigo'] as String? ?? '',
          ),
      ],
    );
  }

  Future<List<Map<String, dynamic>>> _fetchTable(
    String table, {
    required List<String> orderBy,
  }) async {
    final rows = <Map<String, dynamic>>[];
    var offset = 0;
    while (true) {
      final page = await _fetchPage(
        table,
        orderBy,
        offset,
        offset + _pageSize - 1,
      );
      rows.addAll(page);
      if (page.length < _pageSize) {
        break;
      }
      offset += _pageSize;
    }
    return rows;
  }

  Future<List<Map<String, dynamic>>> _fetchPage(
    String table,
    List<String> orderBy,
    int from,
    int to,
  ) async {
    if (orderBy.length == 1) {
      final page = await _client
          .from(table)
          .select()
          .order(orderBy[0], ascending: true)
          .range(from, to);
      return page;
    }
    final page = await _client
        .from(table)
        .select()
        .order(orderBy[0], ascending: true)
        .order(orderBy[1], ascending: true)
        .range(from, to);
    return page;
  }

  String? _asString(Object? value) {
    return value is String ? value : value?.toString();
  }

  int _asInt(Object? value) {
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse('$value') ?? 0;
  }

  int? _asNullableInt(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse('$value');
  }

  bool _asBool(Object? value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    return value == true;
  }
}
