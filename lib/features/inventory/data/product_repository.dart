import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../company/data/company_repository.dart';
import 'product_payload.dart';

enum ProductErrorKind { duplicate, forbidden, offline, unknown }

class ProductRepositoryException implements Exception {
  const ProductRepositoryException(this.kind, {this.cause});

  final ProductErrorKind kind;
  final Object? cause;

  @override
  String toString() => 'ProductRepositoryException($kind)';
}

class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.nombre,
    this.categoriaPadreId,
  });

  factory ProductCategory.fromMap(Map<String, dynamic> map) {
    return ProductCategory(
      id: map['id'] as String? ?? '',
      nombre: map['nombre'] as String? ?? '',
      categoriaPadreId: map['categoria_padre_id'] as String?,
    );
  }

  final String id;
  final String nombre;
  final String? categoriaPadreId;
}

class ProductSupplier {
  const ProductSupplier({required this.id, required this.nombre});

  factory ProductSupplier.fromMap(Map<String, dynamic> map) {
    return ProductSupplier(
      id: map['id'] as String? ?? '',
      nombre: map['nombre'] as String? ?? '',
    );
  }

  final String id;
  final String nombre;
}

class ProductFormData {
  const ProductFormData({
    required this.empresaId,
    required this.ubicacionId,
    required this.ubicacionNombre,
    required this.categorias,
    required this.proveedores,
    required this.posiciones,
    this.rol = 'administrador',
  });

  final String empresaId;
  final String ubicacionId;
  final String ubicacionNombre;
  final List<ProductCategory> categorias;
  final List<ProductSupplier> proveedores;
  final List<String> posiciones;
  final String rol;
}

abstract class ProductRepository {
  Future<ProductFormData> loadFormData({
    required String tipoUbicacion,
    String? ubicacionId,
  });

  Future<String> generateBarcode({required String empresaId});

  Future<ProductCategory> createCategory({
    required String empresaId,
    required String nombre,
    String? categoriaPadreId,
  });

  Future<void> saveProduct({
    required String empresaId,
    required String ubicacionId,
    required String operacionId,
    required Map<String, dynamic> product,
  });

  Future<void> uploadPhoto({
    required String empresaId,
    required String productId,
    required Uint8List bytes,
    required String contentType,
  });
}

class SupabaseProductRepository implements ProductRepository {
  SupabaseProductRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<ProductFormData> loadFormData({
    required String tipoUbicacion,
    String? ubicacionId,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw const ProductRepositoryException(ProductErrorKind.forbidden);
      }
      final memberRow = await _client
          .from('miembros_empresa')
          .select('empresa_id, rol')
          .eq('usuario_id', user.id)
          .eq('activo', true)
          .limit(1)
          .maybeSingle();
      final empresaId = memberRow?['empresa_id'] as String?;
      if (empresaId == null) {
        throw const ProductRepositoryException(ProductErrorKind.forbidden);
      }
      final rol = (memberRow?['rol'] as String?) ?? 'administrador';
      final locationQuery = _client
          .from('ubicaciones')
          .select('id, nombre')
          .eq('empresa_id', empresaId)
          .eq('tipo', tipoUbicacion)
          .eq('activa', true);
      final locationRow = ubicacionId != null
          ? await locationQuery
                .eq('id', ubicacionId)
                .maybeSingle()
          : await locationQuery
                .order('nombre')
                .limit(1)
                .maybeSingle();
      final idUbicacion = locationRow?['id'] as String?;
      final ubicacionNombre = locationRow?['nombre'] as String? ?? '';
      if (idUbicacion == null) {
        throw const ProductRepositoryException(ProductErrorKind.unknown);
      }
      final categoryRows = await _client
          .from('categorias')
          .select('id, nombre, categoria_padre_id')
          .eq('empresa_id', empresaId)
          .eq('activa', true)
          .order('nombre');
      final supplierRows = await _client
          .from('proveedores')
          .select('id, nombre')
          .eq('empresa_id', empresaId)
          .eq('activo', true)
          .order('nombre');
      final positionRows = await _client
          .from('producto_posiciones')
          .select('posicion')
          .eq('ubicacion_id', idUbicacion);
      final positions = <String>{};
      for (final row in _rows(positionRows)) {
        final value = row['posicion'];
        if (value is String && value.trim().isNotEmpty) {
          positions.add(value.trim());
        }
      }
      final sortedPositions = positions.toList()..sort();
      return ProductFormData(
        empresaId: empresaId,
        ubicacionId: idUbicacion,
        ubicacionNombre: ubicacionNombre,
        categorias: _rows(categoryRows)
            .map(ProductCategory.fromMap)
            .toList(growable: true),
        proveedores: _rows(supplierRows)
            .map(ProductSupplier.fromMap)
            .toList(growable: true),
        posiciones: sortedPositions,
        rol: rol,
      );
    } catch (error) {
      throw _toException(error);
    }
  }

  @override
  Future<String> generateBarcode({required String empresaId}) async {
    try {
      final result = await _client.rpc(
        'generar_codigo_barras',
        params: {'p_empresa_id': empresaId},
      );
      final code = result?.toString().trim() ?? '';
      if (code.isEmpty) {
        throw const ProductRepositoryException(ProductErrorKind.unknown);
      }
      return code;
    } catch (error) {
      throw _toException(error);
    }
  }

  @override
  Future<ProductCategory> createCategory({
    required String empresaId,
    required String nombre,
    String? categoriaPadreId,
  }) async {
    final id = newUuidV4();
    try {
      await _client.from('categorias').insert({
        'id': id,
        'empresa_id': empresaId,
        'categoria_padre_id': categoriaPadreId,
        'nombre': nombre,
      });
      return ProductCategory(
        id: id,
        nombre: nombre,
        categoriaPadreId: categoriaPadreId,
      );
    } catch (error) {
      throw _toException(error);
    }
  }

  @override
  Future<void> saveProduct({
    required String empresaId,
    required String ubicacionId,
    required String operacionId,
    required Map<String, dynamic> product,
  }) async {
    try {
      await _client.rpc(
        'guardar_productos_nuevos',
        params: {
          'p_empresa_id': empresaId,
          'p_ubicacion_id': ubicacionId,
          'p_operacion_id': operacionId,
          'p_productos': buildProductRows(product),
        },
      );
    } catch (error) {
      throw _toException(error);
    }
  }

  @override
  Future<void> uploadPhoto({
    required String empresaId,
    required String productId,
    required Uint8List bytes,
    required String contentType,
  }) async {
    try {
      final path = '$empresaId/$productId/foto';
      await _client.storage
          .from('productos')
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: contentType, upsert: true),
          );
      final rows = await _client
          .from('productos')
          .update({'foto_ruta': path})
          .eq('id', productId)
          .eq('empresa_id', empresaId)
          .select('id');
      if (_rows(rows).isEmpty) {
        throw const ProductRepositoryException(ProductErrorKind.unknown);
      }
    } catch (error) {
      throw _toException(error);
    }
  }

  List<Map<String, dynamic>> _rows(Object? value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    }
    return const [];
  }

  ProductRepositoryException _toException(Object error) {
    if (error is ProductRepositoryException) {
      return error;
    }
    if (error is PostgrestException) {
      if (error.code == '23505') {
        return ProductRepositoryException(
          ProductErrorKind.duplicate,
          cause: error,
        );
      }
      if (error.code == '42501') {
        return ProductRepositoryException(
          ProductErrorKind.forbidden,
          cause: error,
        );
      }
      final text = '${error.message} ${error.details ?? ''}';
      if (_looksOffline(text)) {
        return ProductRepositoryException(
          ProductErrorKind.offline,
          cause: error,
        );
      }
      return ProductRepositoryException(
        ProductErrorKind.unknown,
        cause: error,
      );
    }
    if (_looksOffline(error.toString())) {
      return ProductRepositoryException(
        ProductErrorKind.offline,
        cause: error,
      );
    }
    return ProductRepositoryException(
      ProductErrorKind.unknown,
      cause: error,
    );
  }

  bool _looksOffline(String text) {
    final lower = text.toLowerCase();
    return lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('clientexception') ||
        lower.contains('xmlhttprequest error') ||
        lower.contains('err_internet_disconnected') ||
        lower.contains('connection refused') ||
        lower.contains('connection reset') ||
        lower.contains('connection closed') ||
        lower.contains('network') ||
        lower.contains('offline') ||
        lower.contains('timed out');
  }
}

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseProductRepository(client);
});
