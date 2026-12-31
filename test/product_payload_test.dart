import 'package:app_definitiva/features/inventory/data/product_payload.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const id = '8b000000-0000-4000-8000-0000000000ff';

  test('usa los nombres que lee la base', () {
    final row = buildProductRows({
      'id': id,
      'botones_venta_rapida': [
        {'cantidad': 6},
      ],
      'control_vencimiento': true,
      'lote_inicial': 'L1',
      'informacion_tecnica': 'x',
      'impuesto': 'sin_impuesto',
      'moneda': 'BOB',
      'venta_habilitada': false,
    }).single;

    expect(row.keys.toSet(), {
      'id',
      'botones',
      'controla_vencimiento',
      'codigo_lote',
      'info_tecnica',
      'impuesto',
    });
    expect(row['impuesto'], 'ninguno');
  });

  test('cada variante es un producto con id estable', () {
    final form = {
      'id': id,
      'nombre': 'Polera',
      'codigos': ['20000001'],
      'precios': [
        {'desde': 1, 'precio_micros': 10},
        {'desde': 12, 'precio_micros': 8},
      ],
      'atributo_variante': 'Talla',
      'variantes': [
        {'nombre': 'M', 'sku': 'P-M', 'stock': 2},
        {'nombre': 'L', 'sku': 'P-L', 'precio_micros': 11},
      ],
    };
    final rows = buildProductRows(form);

    expect(rows.map((r) => r['nombre']), ['Polera - M', 'Polera - L']);
    expect(rows.map((r) => r['id']).toSet().length, 2);
    expect(rows.first['id'], buildProductRows(form).first['id']);
    expect(rows.first['grupo_variantes'], id);
    expect(rows.first['cantidad'], 2);
    expect(rows.last['cantidad'], 0);
    expect(rows.first.containsKey('codigos'), isFalse);
    expect((rows.last['precios'] as List).first['precio_micros'], 11);
    expect((rows.last['precios'] as List).length, 2);
  });
}
