/// Traduce los datos del formulario a la lista que lee
/// `guardar_productos_nuevos`. Cada variante es un producto aparte.
List<Map<String, dynamic>> buildProductRows(Map<String, dynamic> form) {
  final base = Map<String, dynamic>.of(form);
  void rename(String from, String to) {
    if (base.containsKey(from)) base[to] = base.remove(from);
  }

  rename('botones_venta_rapida', 'botones');
  rename('control_lote', 'controla_lote');
  rename('control_serie', 'controla_serie');
  rename('control_vencimiento', 'controla_vencimiento');
  rename('lote_inicial', 'codigo_lote');
  rename('informacion_tecnica', 'info_tecnica');
  base.remove('moneda');
  if (base['impuesto'] == 'sin_impuesto') base['impuesto'] = 'ninguno';
  // El switch de precio del Almacén no debe deshabilitar la venta del producto.
  if (!base.containsKey('disponible_pos')) base.remove('venta_habilitada');

  final variants = base.remove('variantes') as List?;
  final attribute = base.remove('atributo_variante');
  if (variants == null || variants.isEmpty) return [base];

  final baseId = base['id'] as String;
  return [
    for (var i = 0; i < variants.length; i++)
      _variantRow(base, variants[i] as Map, attribute, baseId, i),
  ];
}

Map<String, dynamic> _variantRow(
  Map<String, dynamic> base,
  Map variant,
  Object? attribute,
  String baseId,
  int index,
) {
  final row = Map<String, dynamic>.of(base)..remove('codigos');
  // Id estable: un reintento envía los mismos.
  final suffix = index.toRadixString(16).padLeft(2, '0');
  row['id'] = baseId.substring(0, baseId.length - 2) + suffix;
  row['nombre'] = '${base['nombre']} - ${variant['nombre']}';
  row['sku'] = variant['sku'];
  row['cantidad'] = variant['stock'] ?? 0;
  row['grupo_variantes'] = baseId;
  row['variante_atributo'] = attribute;
  row['variante_valor'] = variant['nombre'];
  if (variant['costo_centavos'] != null) {
    row['costo_centavos'] = variant['costo_centavos'];
  }
  if (variant['precio_micros'] != null) {
    final prices = [...?(base['precios'] as List?)];
    prices.removeWhere((price) => (price as Map)['desde'] == 1);
    row['precios'] = [
      {'desde': 1, 'precio_micros': variant['precio_micros']},
      ...prices,
    ];
  }
  return row;
}
