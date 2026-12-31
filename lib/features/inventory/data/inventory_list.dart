import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/database/app_database.dart';
import '../../../core/supabase/supabase_provider.dart';
import '../../catalog/data/catalog_remote.dart';
import '../../catalog/data/catalog_sync.dart';
import '../../company/data/company_repository.dart';

enum InventoryStatus { agotado, bajo, normal }

class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.nombre,
    this.sku,
    this.codigoBarras,
    this.codigos = const [],
    this.categoriaId,
    this.categoriaNombre,
    this.unidadMedida,
    this.fotoRuta,
    this.posicion,
    this.cantidad = 0,
    this.stockMinimo = 0,
    this.precios = const [],
    this.costoCentavos,
    this.estado = InventoryStatus.normal,
  });

  final String id;
  final String nombre;
  final String? sku;
  final String? codigoBarras;
  final List<String> codigos;
  final String? categoriaId;
  final String? categoriaNombre;
  final String? unidadMedida;
  final String? fotoRuta;
  final String? posicion;
  final int cantidad;
  final int stockMinimo;
  final List<CatalogPrice> precios;
  final int? costoCentavos;
  final InventoryStatus estado;
}

class InventoryList {
  const InventoryList({
    this.items = const [],
    this.categorias = const [],
    this.puedeVerCostos = false,
    this.valorCostoCentavos,
    this.ubicaciones = const [],
    this.ubicacionId,
  });

  final List<InventoryItem> items;
  final List<CatalogCategory> categorias;
  final bool puedeVerCostos;
  final int? valorCostoCentavos;
  final List<CatalogLocation> ubicaciones;
  final String? ubicacionId;
}

class InventoryCosts {
  const InventoryCosts({required this.canView, this.byProduct});

  final bool canView;
  final Map<String, int>? byProduct;
}

InventoryList buildInventoryList(
  CatalogData data,
  String tipoUbicacion,
  InventoryCosts costs, {
  String? ubicacionId,
}) {
  final locations =
      data.ubicaciones
          .where((item) => item.activa && item.tipo == tipoUbicacion)
          .toList()
        ..sort((a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));
  CatalogLocation? requested;
  if (ubicacionId != null) {
    for (final location in locations) {
      if (location.id == ubicacionId) {
        requested = location;
        break;
      }
    }
  }
  final locationId =
      requested?.id ?? (locations.isEmpty ? null : locations.first.id);

  final categoryNames = {
    for (final category in data.categorias) category.id: category.nombre,
  };
  final rootCategories =
      data.categorias
          .where((item) => item.activa && item.categoriaPadreId == null)
          .toList()
        ..sort((a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));

  final stockByProduct = <String, int>{};
  if (locationId != null) {
    for (final item in data.stock) {
      if (item.ubicacionId == locationId) {
        stockByProduct[item.productoId] = item.cantidad;
      }
    }
  }

  final minByProduct = <String, int?>{};
  if (locationId != null) {
    for (final item in data.configs) {
      if (item.ubicacionId == locationId) {
        minByProduct[item.productoId] = item.stockMinimo;
      }
    }
  }

  final positionByProduct = <String, String>{};
  if (locationId != null) {
    for (final item in data.posiciones) {
      if (item.ubicacionId == locationId) {
        positionByProduct.putIfAbsent(item.productoId, () => item.posicion);
      }
    }
  }

  final codesByProduct = <String, List<String>>{};
  for (final item in data.codigos) {
    codesByProduct.putIfAbsent(item.productoId, () => []).add(item.codigo);
  }

  final pricesByProduct = <String, List<CatalogPrice>>{};
  for (final item in data.precios) {
    pricesByProduct.putIfAbsent(item.productoId, () => []).add(item);
  }
  for (final prices in pricesByProduct.values) {
    prices.sort((a, b) => a.desde.compareTo(b.desde));
  }

  final products =
      data.productos.where((item) => item.activo).toList()
        ..sort((a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));

  final canViewCosts = costs.canView;
  final costsMap = canViewCosts ? costs.byProduct : null;

  final items = <InventoryItem>[];
  for (final product in products) {
    final cantidad = stockByProduct[product.id] ?? 0;
    final configMin = minByProduct[product.id];
    final minimo = configMin ?? product.stockMinimo;
    final estado = cantidad == 0
        ? InventoryStatus.agotado
        : cantidad <= minimo
        ? InventoryStatus.bajo
        : InventoryStatus.normal;
    items.add(
      InventoryItem(
        id: product.id,
        nombre: product.nombre,
        sku: product.sku,
        codigoBarras: product.codigoBarras,
        codigos: List.unmodifiable(codesByProduct[product.id] ?? const []),
        categoriaId: product.categoriaId,
        categoriaNombre: product.categoriaId == null
            ? null
            : categoryNames[product.categoriaId],
        unidadMedida: product.unidadMedida,
        fotoRuta: product.fotoRuta,
        posicion: positionByProduct[product.id],
        cantidad: cantidad,
        stockMinimo: minimo,
        precios: List.unmodifiable(pricesByProduct[product.id] ?? const []),
        costoCentavos: costsMap?[product.id],
        estado: estado,
      ),
    );
  }

  int? valorCostoCentavos;
  if (canViewCosts && costsMap != null) {
    var total = 0;
    for (final item in items) {
      total += item.cantidad * (item.costoCentavos ?? 0);
    }
    valorCostoCentavos = total;
  }

  return InventoryList(
    items: List.unmodifiable(items),
    categorias: List.unmodifiable(rootCategories),
    puedeVerCostos: canViewCosts,
    valorCostoCentavos: valorCostoCentavos,
    ubicaciones: List.unmodifiable(locations),
    ubicacionId: locationId,
  );
}

Map<String?, List<InventoryItem>> groupByAisle(List<InventoryItem> items) {
  final groups = <String, List<InventoryItem>>{};
  final withoutPosition = <InventoryItem>[];
  for (final item in items) {
    final position = item.posicion?.trim() ?? '';
    if (position.isEmpty) {
      withoutPosition.add(item);
      continue;
    }
    final key = position.substring(0, 1).toUpperCase();
    groups.putIfAbsent(key, () => []).add(item);
  }
  final sortedKeys = groups.keys.toList()..sort();
  final result = <String?, List<InventoryItem>>{};
  for (final key in sortedKeys) {
    result[key] = List.unmodifiable(groups[key]!);
  }
  result[null] = List.unmodifiable(withoutPosition);
  return result;
}

List<InventoryItem> filterInventoryItems(
  List<InventoryItem> items, {
  String texto = '',
  InventoryStatus? estado,
  String? categoriaId,
}) {
  final query = normalizeSearchText(texto.trim());
  return items.where((item) {
    if (estado != null && item.estado != estado) {
      return false;
    }
    if (categoriaId != null && item.categoriaId != categoriaId) {
      return false;
    }
    if (query.isEmpty) {
      return true;
    }
    final fields = <String?>[
      item.nombre,
      item.sku,
      item.codigoBarras,
      item.posicion,
      ...item.codigos,
    ];
    return fields.any(
      (field) =>
          field != null && normalizeSearchText(field).contains(query),
    );
  }).toList();
}

List<InventoryItem> filterInventory(
  InventoryList inventory, {
  String texto = '',
  InventoryStatus? estado,
  String? categoriaId,
}) {
  return filterInventoryItems(
    inventory.items,
    texto: texto,
    estado: estado,
    categoriaId: categoriaId,
  );
}

abstract class InventoryCostsSource {
  Future<InventoryCosts> fetchCosts();
}

class SupabaseInventoryCostsSource implements InventoryCostsSource {
  SupabaseInventoryCostsSource(
    this._client, {
    required this._membershipRole,
  });

  static const _pageSize = 1000;

  final SupabaseClient _client;
  final Future<String?> Function() _membershipRole;

  @override
  Future<InventoryCosts> fetchCosts() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        final role = await _membershipRole();
        return InventoryCosts(
          canView: role == 'administrador',
          byProduct: null,
        );
      }
      final rows = await _client
          .from('miembros_empresa')
          .select('rol, ver_costos')
          .eq('usuario_id', userId)
          .eq('activo', true)
          .limit(1);
      final Object? first = rows.isEmpty ? null : rows.first;
      final row = first is Map ? Map<String, dynamic>.from(first) : null;
      final rol = row?['rol'] as String?;
      final canView = rol == 'administrador' || row?['ver_costos'] == true;
      if (!canView) {
        return const InventoryCosts(canView: false, byProduct: null);
      }
      final byProduct = <String, int>{};
      var from = 0;
      while (true) {
        final page = await _client
            .from('producto_costos')
            .select('producto_id, costo_centavos')
            .order('producto_id', ascending: true)
            .range(from, from + _pageSize - 1);
        final items = page as List;
        for (final item in items) {
          final map = Map<String, dynamic>.from(item as Map);
          final productoId = map['producto_id'] as String? ?? '';
          final rawCost = map['costo_centavos'];
          final costo = rawCost is num
              ? rawCost.toInt()
              : int.tryParse('$rawCost');
          if (productoId.isNotEmpty && costo != null) {
            byProduct[productoId] = costo;
          }
        }
        if (items.length < _pageSize) {
          break;
        }
        from += _pageSize;
      }
      return InventoryCosts(canView: true, byProduct: byProduct);
    } catch (_) {
      final role = await _membershipRole();
      return InventoryCosts(
        canView: role == 'administrador',
        byProduct: null,
      );
    }
  }
}

final inventoryUserIdProvider = Provider.autoDispose<String?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.currentUser?.id;
});

final inventoryCatalogRemoteProvider = Provider<CatalogRemote>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseCatalogRemote(client);
});

final inventoryCostsProvider = Provider<InventoryCostsSource>((ref) {
  final client = ref.watch(supabaseClientProvider);

  Future<String?> membershipRole() async {
    try {
      final membership = await ref.read(membershipProvider.future);
      return membership?.role;
    } catch (_) {
      return null;
    }
  }

  return SupabaseInventoryCostsSource(
    client,
    membershipRole: membershipRole,
  );
});

class SelectedWarehouseNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? ubicacionId) => state = ubicacionId;
}

final selectedWarehouseProvider =
    NotifierProvider<SelectedWarehouseNotifier, String?>(
      SelectedWarehouseNotifier.new,
    );

final inventoryListProvider = FutureProvider.autoDispose
    .family<InventoryList, String>((ref, tipoUbicacion) async {
      await ref.watch(catalogSyncProvider.future);
      final selectedWarehouseId = tipoUbicacion == 'almacen'
          ? ref.watch(selectedWarehouseProvider)
          : null;
      final CatalogData data;
      if (kIsWeb) {
        final remote = ref.watch(inventoryCatalogRemoteProvider);
        data = await remote.fetchCatalog();
      } else {
        final database = ref.watch(appDatabaseProvider);
        final userId = ref.watch(inventoryUserIdProvider);
        if (userId == null) {
          throw StateError('missing-user');
        }
        final local = await database.readCatalog(userId);
        if (local == null) {
          throw StateError('catalog-not-synced');
        }
        data = local;
      }
      final costsSource = ref.watch(inventoryCostsProvider);
      final costs = await costsSource.fetchCosts();
      return buildInventoryList(
        data,
        tipoUbicacion,
        costs,
        ubicacionId: selectedWarehouseId,
      );
    }, retry: (_, _) => null);
