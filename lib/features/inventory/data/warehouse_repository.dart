import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../company/data/company_repository.dart';

enum WarehouseErrorKind { duplicate, invalidName, forbidden, offline, unknown }

class WarehouseRepositoryException implements Exception {
  const WarehouseRepositoryException(this.kind, {this.cause});

  final WarehouseErrorKind kind;
  final Object? cause;

  @override
  String toString() => 'WarehouseRepositoryException($kind)';
}

abstract class WarehouseRepository {
  Future<String> createWarehouse({required String nombre});
}

class SupabaseWarehouseRepository implements WarehouseRepository {
  SupabaseWarehouseRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<String> createWarehouse({required String nombre}) async {
    final trimmed = nombre.trim();
    if (trimmed.isEmpty || trimmed.length > 80) {
      throw const WarehouseRepositoryException(
        WarehouseErrorKind.invalidName,
      );
    }
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw const WarehouseRepositoryException(WarehouseErrorKind.forbidden);
      }
      final memberRow = await _client
          .from('miembros_empresa')
          .select('empresa_id')
          .eq('usuario_id', user.id)
          .eq('activo', true)
          .limit(1)
          .maybeSingle();
      final empresaId = memberRow?['empresa_id'] as String?;
      if (empresaId == null) {
        throw const WarehouseRepositoryException(WarehouseErrorKind.forbidden);
      }
      final id = newUuidV4();
      await _client.from('ubicaciones').insert({
        'id': id,
        'empresa_id': empresaId,
        'nombre': trimmed,
        'tipo': 'almacen',
      });
      return id;
    } catch (error) {
      throw _toException(error);
    }
  }

  WarehouseRepositoryException _toException(Object error) {
    if (error is WarehouseRepositoryException) {
      return error;
    }
    if (error is PostgrestException) {
      if (error.code == '23505') {
        return WarehouseRepositoryException(
          WarehouseErrorKind.duplicate,
          cause: error,
        );
      }
      if (error.code == '42501') {
        return WarehouseRepositoryException(
          WarehouseErrorKind.forbidden,
          cause: error,
        );
      }
      final text = '${error.message} ${error.details ?? ''}';
      if (_looksOffline(text)) {
        return WarehouseRepositoryException(
          WarehouseErrorKind.offline,
          cause: error,
        );
      }
      return WarehouseRepositoryException(
        WarehouseErrorKind.unknown,
        cause: error,
      );
    }
    if (_looksOffline(error.toString())) {
      return WarehouseRepositoryException(
        WarehouseErrorKind.offline,
        cause: error,
      );
    }
    return WarehouseRepositoryException(
      WarehouseErrorKind.unknown,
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

final warehouseRepositoryProvider = Provider<WarehouseRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseWarehouseRepository(client);
});
