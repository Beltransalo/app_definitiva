import 'package:app_definitiva/features/inventory/data/transfer_repository.dart';
import 'package:flutter_test/flutter_test.dart';

const _reasons = [
  TransferReason(
    id: 'r-repo',
    codigo: 'reposicion_tienda',
    nombreEs: 'Reposición a tienda',
  ),
  TransferReason(
    id: 'r-dev',
    codigo: 'devolucion_almacen',
    nombreEs: 'Devolución a almacén',
  ),
  TransferReason(
    id: 'r-reorg',
    codigo: 'reorganizacion',
    nombreEs: 'Reorganización',
  ),
  TransferReason(
    id: 'r-otro',
    codigo: 'otro',
    nombreEs: 'Otro',
    esOtro: true,
  ),
];

void main() {
  test('suggestReason elige el motivo según origen y destino', () {
    expect(
      suggestReason(
        _reasons,
        origenTipo: 'almacen',
        destinoTipo: 'tienda',
      )?.codigo,
      'reposicion_tienda',
    );
    expect(
      suggestReason(
        _reasons,
        origenTipo: 'tienda',
        destinoTipo: 'almacen',
      )?.codigo,
      'devolucion_almacen',
    );
    expect(
      suggestReason(
        _reasons,
        origenTipo: 'almacen',
        destinoTipo: 'almacen',
      )?.codigo,
      'reorganizacion',
    );
    expect(
      suggestReason(
        const [
          TransferReason(
            id: 'r-otro',
            codigo: 'otro',
            nombreEs: 'Otro',
            esOtro: true,
          ),
          TransferReason(id: 'r-1', nombreEs: 'General'),
        ],
        origenTipo: 'almacen',
        destinoTipo: 'tienda',
      )?.id,
      'r-1',
    );
    expect(
      suggestReason(
        const [
          TransferReason(
            id: 'r-otro',
            codigo: 'otro',
            nombreEs: 'Otro',
            esOtro: true,
          ),
        ],
        origenTipo: 'almacen',
        destinoTipo: 'tienda',
      ),
      isNull,
    );
  });

  test('allocateFefo excluye vencidos, usa el más próximo y falla si no alcanza', () {
    final today = DateTime(2026, 1, 15);
    const lots = [
      TransferLot(
        fechaVencimiento: '2026-01-14',
        codigoLote: 'VENCIDO',
        cantidad: 100,
      ),
      TransferLot(
        fechaVencimiento: '2026-01-20',
        codigoLote: 'B',
        cantidad: 10,
      ),
      TransferLot(
        fechaVencimiento: '2026-01-15',
        codigoLote: 'A',
        cantidad: 3,
      ),
    ];

    final result = allocateFefo(lots, 5, today);
    expect(result, hasLength(2));
    expect(result[0].codigoLote, 'A');
    expect(result[0].cantidad, 3);
    expect(result[1].codigoLote, 'B');
    expect(result[1].cantidad, 2);

    expect(allocateFefo(lots, 14, today), isEmpty);
    expect(allocateFefo(lots, 0, today), isEmpty);
  });

  test('buildTransferRequest sin vencimiento omite claves de lote y usa toRpcParams', () {
    var counter = 0;
    String nextId() => 'id-${++counter}';

    final request = buildTransferRequest(
      productoId: 'prod-1',
      cantidad: 4,
      stock: const TransferProductStock(
        controlaVencimiento: false,
        stockByLocation: {'origen': 10},
      ),
      motivo: _reasons.first,
      origenId: 'origen',
      destinoId: 'destino',
      textoLibre: '  nota  ',
      today: DateTime(2026, 1, 15),
      newId: nextId,
    );

    expect(request.movimientoId, 'id-1');
    expect(request.claveIdempotencia, 'transferencia-id-1');
    expect(request.textoLibre, 'nota');
    expect(request.lineas, hasLength(1));
    expect(request.lineas.single.id, 'id-2');
    expect(request.lineas.single.cantidad, 4);
    expect(request.lineas.single.fechaVencimiento, isNull);
    expect(request.lineas.single.codigoLote, isNull);

    final params = request.toRpcParams('empresa-1');
    expect(params['p_empresa_id'], 'empresa-1');
    expect(params['p_movimiento_id'], 'id-1');
    expect(params['p_clave_idempotencia'], 'transferencia-id-1');
    expect(params['p_motivo_id'], 'r-repo');
    expect(params['p_origen_ubicacion_id'], 'origen');
    expect(params['p_destino_ubicacion_id'], 'destino');
    expect(params['p_texto_libre'], 'nota');
    final lineas = params['p_lineas'] as List;
    final line = lineas.single as Map<String, dynamic>;
    expect(line['id'], 'id-2');
    expect(line['producto_id'], 'prod-1');
    expect(line['cantidad'], 4);
    expect(line.containsKey('fecha_vencimiento'), isFalse);
    expect(line.containsKey('codigo_lote'), isFalse);
  });

  test('buildTransferRequest valida misma ubicación, stock y texto obligatorio', () {
    const stock = TransferProductStock(
      controlaVencimiento: false,
      stockByLocation: {'origen': 5},
    );
    final today = DateTime(2026, 1, 15);

    expect(
      () => buildTransferRequest(
        productoId: 'prod-1',
        cantidad: 1,
        stock: stock,
        motivo: _reasons.first,
        origenId: 'origen',
        destinoId: 'origen',
        today: today,
      ),
      throwsA(
        isA<TransferRepositoryException>().having(
          (error) => error.kind,
          'kind',
          TransferErrorKind.sameLocation,
        ),
      ),
    );
    expect(
      () => buildTransferRequest(
        productoId: 'prod-1',
        cantidad: 6,
        stock: stock,
        motivo: _reasons.first,
        origenId: 'origen',
        destinoId: 'destino',
        today: today,
      ),
      throwsA(
        isA<TransferRepositoryException>().having(
          (error) => error.kind,
          'kind',
          TransferErrorKind.insufficientStock,
        ),
      ),
    );
    expect(
      () => buildTransferRequest(
        productoId: 'prod-1',
        cantidad: 1,
        stock: stock,
        motivo: _reasons.last,
        origenId: 'origen',
        destinoId: 'destino',
        textoLibre: '   ',
        today: today,
      ),
      throwsA(
        isA<TransferRepositoryException>().having(
          (error) => error.kind,
          'kind',
          TransferErrorKind.textRequired,
        ),
      ),
    );
  });

  test('los vencidos solo salen con devolución a almacén', () {
    const stock = TransferProductStock(
      controlaVencimiento: true,
      originLots: [
        TransferLot(
          fechaVencimiento: '2026-01-10',
          codigoLote: 'V',
          cantidad: 2,
        ),
      ],
    );
    final today = DateTime(2026, 1, 15);
    TransferRequest build(TransferReason motivo) => buildTransferRequest(
      productoId: 'prod-1',
      cantidad: 2,
      stock: stock,
      motivo: motivo,
      origenId: 'origen',
      destinoId: 'destino',
      today: today,
    );

    expect(() => build(_reasons.first), throwsA(isA<TransferRepositoryException>()));
    final request = build(_reasons[1]);
    expect(request.lineas.single.codigoLote, 'V');
    expect(includesExpired(request, today), isTrue);
  });
}
