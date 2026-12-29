import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/database/app_database.dart';
import '../../../core/supabase/supabase_provider.dart';
import 'cached_company_repository.dart';

class Membership {
  const Membership({
    required this.companyName,
    required this.countryCode,
    required this.currency,
    required this.memberName,
    required this.role,
    required this.locationName,
    required this.locationType,
  });

  final String companyName;
  final String countryCode;
  final String currency;
  final String memberName;
  final String role;
  final String locationName;
  final String locationType;
}

abstract class CompanyRepository {
  Future<Membership?> loadMembership();
  Future<void> createCompany({
    required String companyId,
    required String warehouseId,
    required String storeId,
    required String memberId,
    required String companyName,
    required String ownerName,
    required String country,
  });
}

class SupabaseCompanyRepository implements CompanyRepository {
  SupabaseCompanyRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Membership?> loadMembership() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return null;
    }
    final row = await _client
        .from('miembros_empresa')
        .select(
          'nombre, rol, empresas!empresa_id(nombre, pais, moneda), '
          'ubicaciones!miembros_empresa_ubicacion_fk(nombre, tipo)',
        )
        .eq('usuario_id', user.id)
        .eq('activo', true)
        .maybeSingle();
    if (row == null) {
      return null;
    }
    final company = _asMap(row['empresas']);
    final location = _asMap(row['ubicaciones']);
    return Membership(
      companyName: company?['nombre'] as String? ?? '',
      countryCode: company?['pais'] as String? ?? '',
      currency: company?['moneda'] as String? ?? '',
      memberName: row['nombre'] as String? ?? '',
      role: row['rol'] as String? ?? '',
      locationName: location?['nombre'] as String? ?? '',
      locationType: location?['tipo'] as String? ?? '',
    );
  }

  @override
  Future<void> createCompany({
    required String companyId,
    required String warehouseId,
    required String storeId,
    required String memberId,
    required String companyName,
    required String ownerName,
    required String country,
  }) {
    return _client.rpc(
      'crear_empresa',
      params: {
        'p_empresa_id': companyId,
        'p_nombre': companyName,
        'p_almacen_id': warehouseId,
        'p_tienda_id': storeId,
        'p_miembro_id': memberId,
        'p_nombre_dueno': ownerName,
        'p_pais': country,
      },
    );
  }

  Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is List && value.isNotEmpty && value.first is Map) {
      return Map<String, dynamic>.from(value.first as Map);
    }
    return null;
  }
}

class UnconfiguredCompanyRepository implements CompanyRepository {
  const UnconfiguredCompanyRepository();

  @override
  Future<Membership?> loadMembership() async {
    return null;
  }

  @override
  Future<void> createCompany({
    required String companyId,
    required String warehouseId,
    required String storeId,
    required String memberId,
    required String companyName,
    required String ownerName,
    required String country,
  }) async {
    throw StateError('Supabase is not configured');
  }
}

final companyRepositoryProvider = Provider<CompanyRepository>((ref) {
  if (!Env.isConfigured) {
    return const UnconfiguredCompanyRepository();
  }
  final client = ref.watch(supabaseClientProvider);
  final remote = SupabaseCompanyRepository(client);
  if (kIsWeb) {
    return remote;
  }
  return CachedCompanyRepository(
    remote,
    ref.watch(appDatabaseProvider),
    () => client.auth.currentUser?.id,
  );
});

final membershipProvider =
    FutureProvider.autoDispose<Membership?>((ref) async {
  return ref.watch(companyRepositoryProvider).loadMembership();
}, retry: (_, _) => null);

String newUuidV4() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  String hex(int value) => value.toRadixString(16).padLeft(2, '0');
  final raw = bytes.map(hex).join();
  return '${raw.substring(0, 8)}-${raw.substring(8, 12)}-'
      '${raw.substring(12, 16)}-${raw.substring(16, 20)}-'
      '${raw.substring(20)}';
}
