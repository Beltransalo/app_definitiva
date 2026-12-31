import 'package:app_definitiva/core/database/app_database.dart';
import 'package:app_definitiva/features/inventory/data/inventory_list.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

CatalogData _catalog() {
  return const CatalogData(
    ubicaciones: [
      CatalogLocation(
        id: 'loc-t2',
        nombre: 'Tienda Sur',
        tipo: 'tienda',
        activa: true,
      ),
      CatalogLocation(
        id: 'loc-t1',
        nombre: 'Tienda Centro',
        tipo: 'tienda',
        activa: true,
      ),
      CatalogLocation(
        id: 'loc-vieja',
        nombre: 'Tienda Vieja',
        tipo: 'tienda',
        activa: false,
      ),
      CatalogLocation(
        id: 'loc-a',
        nombre: 'Almacén',
        tipo: 'almacen',
        activa: true,
      ),
    ],
    categorias: [
      CatalogCategory(
        id: 'cat-b',
        categoriaPadreId: null,
        nombre: 'Bebidas',
        activa: true,
      ),
      CatalogCategory(
        id: 'cat-a',
        categoriaPadreId: null,
        nombre: 'Abarrotes',
        activa: true,
      ),
      CatalogCategory(
        id: 'cat-oculta',
        categoriaPadreId: null,
        nombre: 'Oculta',
        activa: false,
      ),
      CatalogCategory(
        id: 'sub-a',
        categoriaPadreId: 'cat-a',
        nombre: 'Granos',
        activa: true,
      ),
    ],
    productos: [
      CatalogProduct(
        id: 'p-normal',
        nombre: 'Zanahoria',
        sku: 'ZAN-1',
        codigoBarras: '111',
        categoriaId: 'cat-a',
        unidadMedida: 'kg',
        fotoRuta: 'foto.jpg',
        stockMinimo: 5,
        activo: true,
      ),
      CatalogProduct(
        id: 'p-bajo',
        nombre: 'Café molido',
        sku: 'CAF-1',
        codigoBarras: '222',
        categoriaId: 'cat-b',
        stockMinimo: 4,
        activo: true,
      ),
      CatalogProduct(
        id: 'p-agotado',
        nombre: 'Agua',
        sku: 'AGU-1',
        categoriaId: 'cat-b',
        stockMinimo: 2,
        activo: true,
      ),
      CatalogProduct(
        id: 'p-inactivo',
        nombre: 'Inactivo',
        sku: 'INA-1',
        activo: false,
      ),
    ],
    precios: [
      CatalogPrice(
        id: 'pr-2',
        productoId: 'p-bajo',
        desde: 6,
        precioMicros: 8000000,
        etiqueta: 'Mayor',
      ),
      CatalogPrice(
        id: 'pr-1',
        productoId: 'p-bajo',
        desde: 1,
        precioMicros: 10000000,
        etiqueta: 'Normal',
      ),
    ],
    stock: [
      CatalogStock(
        productoId: 'p-normal',
        ubicacionId: 'loc-t1',
        cantidad: 10,
      ),
      CatalogStock(
        productoId: 'p-bajo',
        ubicacionId: 'loc-t1',
        cantidad: 3,
      ),
      CatalogStock(
        productoId: 'p-normal',
        ubicacionId: 'loc-t2',
        cantidad: 100,
      ),
    ],
    configs: [
      CatalogProductConfig(
        productoId: 'p-normal',
        ubicacionId: 'loc-t1',
        stockMinimo: 8,
      ),
      CatalogProductConfig(
        productoId: 'p-normal',
        ubicacionId: 'loc-t2',
        stockMinimo: 99,
      ),
      CatalogProductConfig(
        productoId: 'p-bajo',
        ubicacionId: 'loc-t1',
        stockMinimo: null,
      ),
    ],
    posiciones: [
      CatalogPosition(
        id: 'pos-1',
        productoId: 'p-bajo',
        ubicacionId: 'loc-t1',
        posicion: 'Estante A',
      ),
      CatalogPosition(
        id: 'pos-2',
        productoId: 'p-normal',
        ubicacionId: 'loc-t1',
        posicion: 'Mostrador',
      ),
      CatalogPosition(
        id: 'pos-3',
        productoId: 'p-normal',
        ubicacionId: 'loc-t2',
        posicion: 'Depósito',
      ),
    ],
    codigos: [
      CatalogProductCode(productoId: 'p-bajo', codigo: 'EXTRA-999'),
    ],
  );
}

void main() {
  test('buildInventoryList calcula estados, mínimos por ubicación y costos', () {
    final catalog = _catalog();

    final withoutCosts = buildInventoryList(
      catalog,
      'tienda',
      const InventoryCosts(
        canView: false,
        byProduct: {'p-normal': 100, 'p-bajo': 50},
      ),
    );

    expect(withoutCosts.items, hasLength(3));
    expect(
      withoutCosts.items.map((item) => item.nombre).toList(),
      ['Agua', 'Café molido', 'Zanahoria'],
    );
    expect(
      withoutCosts.categorias.map((item) => item.nombre).toList(),
      ['Abarrotes', 'Bebidas'],
    );
    expect(withoutCosts.puedeVerCostos, isFalse);
    expect(withoutCosts.valorCostoCentavos, isNull);

    final agua = withoutCosts.items.firstWhere((item) => item.id == 'p-agotado');
    expect(agua.cantidad, 0);
    expect(agua.stockMinimo, 2);
    expect(agua.estado, InventoryStatus.agotado);
    expect(agua.posicion, isNull);
    expect(agua.codigos, isEmpty);
    expect(agua.costoCentavos, isNull);

    final cafe = withoutCosts.items.firstWhere((item) => item.id == 'p-bajo');
    expect(cafe.cantidad, 3);
    expect(cafe.stockMinimo, 4);
    expect(cafe.estado, InventoryStatus.bajo);
    expect(cafe.posicion, 'Estante A');
    expect(cafe.codigos, ['EXTRA-999']);
    expect(cafe.categoriaNombre, 'Bebidas');
    expect(cafe.precios.map((price) => price.desde).toList(), [1, 6]);
    expect(cafe.precios.first.etiqueta, 'Normal');
    expect(cafe.costoCentavos, isNull);

    final zanahoria = withoutCosts.items.firstWhere(
      (item) => item.id == 'p-normal',
    );
    expect(zanahoria.cantidad, 10);
    expect(zanahoria.stockMinimo, 8);
    expect(zanahoria.estado, InventoryStatus.normal);
    expect(zanahoria.posicion, 'Mostrador');
    expect(zanahoria.fotoRuta, 'foto.jpg');
    expect(zanahoria.unidadMedida, 'kg');

    final withCosts = buildInventoryList(
      catalog,
      'tienda',
      const InventoryCosts(
        canView: true,
        byProduct: {'p-normal': 100, 'p-bajo': 50},
      ),
    );
    expect(withCosts.puedeVerCostos, isTrue);
    expect(withCosts.valorCostoCentavos, 1150);
    expect(
      withCosts.items.firstWhere((item) => item.id == 'p-bajo').costoCentavos,
      50,
    );
    expect(
      withCosts.items
          .firstWhere((item) => item.id == 'p-normal')
          .costoCentavos,
      100,
    );
    expect(
      withCosts.items
          .firstWhere((item) => item.id == 'p-agotado')
          .costoCentavos,
      isNull,
    );
  });

  test('buildInventoryList elige la ubicación por id y respalda a la primera', () {
    final catalog = _catalog();

    final chosen = buildInventoryList(
      catalog,
      'tienda',
      const InventoryCosts(canView: false),
      ubicacionId: 'loc-t2',
    );
    expect(chosen.ubicacionId, 'loc-t2');
    expect(
      chosen.ubicaciones.map((location) => location.id).toList(),
      ['loc-t1', 'loc-t2'],
    );
    final chosenNormal = chosen.items.firstWhere(
      (item) => item.id == 'p-normal',
    );
    expect(chosenNormal.cantidad, 100);
    expect(chosenNormal.stockMinimo, 99);
    expect(chosenNormal.posicion, 'Depósito');

    for (final invalidId in ['loc-vieja', 'no-existe']) {
      final fallback = buildInventoryList(
        catalog,
        'tienda',
        const InventoryCosts(canView: false),
        ubicacionId: invalidId,
      );
      expect(fallback.ubicacionId, 'loc-t1');
      expect(
        fallback.items
            .firstWhere((item) => item.id == 'p-normal')
            .cantidad,
        10,
      );
    }

    final wrongType = buildInventoryList(
      catalog,
      'tienda',
      const InventoryCosts(canView: false),
      ubicacionId: 'loc-a',
    );
    expect(wrongType.ubicacionId, 'loc-t1');
  });

  test('groupByAisle agrupa por inicial en mayúscula y deja sin posición al final', () {
    const items = [
      InventoryItem(id: '1', nombre: 'Uno', posicion: 'estante A'),
      InventoryItem(id: '2', nombre: 'Dos'),
      InventoryItem(id: '3', nombre: 'Tres', posicion: 'Bodega'),
      InventoryItem(id: '4', nombre: 'Cuatro', posicion: '  '),
      InventoryItem(id: '5', nombre: 'Cinco', posicion: 'Anaquel'),
    ];

    final groups = groupByAisle(items);

    expect(groups.keys.toList(), ['A', 'B', 'E', null]);
    expect(groups['A']!.map((item) => item.id).toList(), ['5']);
    expect(groups['B']!.map((item) => item.id).toList(), ['3']);
    expect(groups['E']!.map((item) => item.id).toList(), ['1']);
    expect(groups[null]!.map((item) => item.id).toList(), ['2', '4']);
  });

  test('filterInventoryItems busca por texto, código extra, posición y filtros', () {
    final inventory = buildInventoryList(
      _catalog(),
      'tienda',
      const InventoryCosts(canView: false),
    );

    expect(
      filterInventoryItems(inventory.items, texto: '  CAFE  ')
          .map((item) => item.id)
          .toList(),
      ['p-bajo'],
    );
    expect(
      filterInventoryItems(inventory.items, texto: 'extra-999')
          .map((item) => item.id)
          .toList(),
      ['p-bajo'],
    );
    expect(
      filterInventoryItems(inventory.items, texto: 'ESTANTE A')
          .map((item) => item.id)
          .toList(),
      ['p-bajo'],
    );
    expect(
      filterInventory(inventory, estado: InventoryStatus.bajo)
          .map((item) => item.id)
          .toList(),
      ['p-bajo'],
    );
    expect(
      filterInventoryItems(inventory.items, categoriaId: 'cat-a')
          .map((item) => item.id)
          .toList(),
      ['p-normal'],
    );
    expect(
      filterInventoryItems(
        inventory.items,
        texto: 'cafe',
        estado: InventoryStatus.agotado,
      ),
      isEmpty,
    );
  });

  test('readCatalog devuelve null sin sincronización y luego todo el catálogo', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    expect(await database.readCatalog('usuario-1'), isNull);

    await database.replaceCatalog('usuario-1', _catalog());
    final result = await database.readCatalog('usuario-1');

    expect(result, isNotNull);
    expect(result!.ubicaciones, hasLength(4));
    expect(result.categorias, hasLength(4));
    expect(result.productos, hasLength(4));
    expect(result.precios, hasLength(2));
    expect(
      result.precios.firstWhere((price) => price.id == 'pr-2').etiqueta,
      'Mayor',
    );
    expect(result.stock, hasLength(3));
    expect(result.configs, hasLength(3));
    expect(
      result.configs
          .firstWhere((config) => config.productoId == 'p-bajo')
          .stockMinimo,
      isNull,
    );
    expect(result.posiciones, hasLength(3));
    expect(result.codigos, hasLength(1));
    expect(result.codigos.single.codigo, 'EXTRA-999');
    expect(await database.readCatalog('usuario-2'), isNull);
  });
}
