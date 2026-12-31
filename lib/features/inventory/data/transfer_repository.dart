import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../company/data/company_repository.dart';

enum TransferErrorKind {
  insufficientStock,
  sameLocation,
  textRequired,
  invalid,
  forbidden,
  offline,
  unknown,
}

class TransferRepositoryException implements Exception {
  const TransferRepositoryException(this.kind, {this.cause});

  final TransferErrorKind kind;
  final Object? cause;

  @override
  String toString() => 'TransferRepositoryException($kind)';
}

class TransferLocation {
  const TransferLocation({
    required this.id,
    required this.nombre,
    required this.tipo,
  });

  final String id;
  final String nombre;
  final String tipo;
}

class TransferReason {
  const TransferReason({
    required this.id,
    this.codigo,
    required this.nombreEs,
    this.nombreEn,
    this.esOtro = false,
  });

  final String id;
  final String? codigo;
  final String nombreEs;
  final String? nombreEn;
  final bool esOtro;
}

class TransferSetup {
  const TransferSetup({required this.locations, required this.reasons});

  final List<TransferLocation> locations;
  final List<TransferReason> reasons;
}

class TransferLot {
  const TransferLot({
    required this.fechaVencimiento,
    required this.codigoLote,
    required this.cantidad,
  });

  final String fechaVencimiento;
  final String codigoLote;
  final int cantidad;
}

class TransferProductStock {
  const TransferProductStock({
    required this.controlaVencimiento,
    this.stockByLocation = const {},
    this.originLots = const [],
    this.rackByLocation = const {},
  });

  final bool controlaVencimiento;
  final Map<String, int> stockByLocation;
  final List<TransferLot> originLots;
  final Map<String, String> rackByLocation;
}

class TransferLine {
  const TransferLine({
    required this.id,
    required this.productoId,
    required this.cantidad,
    this.fechaVencimiento,
    this.codigoLote,
  });

  final String id;
  final String productoId;
  final int cantidad;
  final String? fechaVencimiento;
  final String? codigoLote;
}

class TransferRequest {
  const TransferRequest({
    required this.movimientoId,
    required this.claveIdempotencia,
    required this.motivoId,
    required this.origenId,
    required this.destinoId,
    required this.lineas,
    this.textoLibre,
  });

  final String movimientoId;
  final String claveIdempotencia;
  final String motivoId;
  final String origenId;
  final String destinoId;
  final List<TransferLine> lineas;
  final String? textoLibre;

  Map<String, dynamic> toRpcParams(String empresaId) {
    return {
      'p_empresa_id': empresaId,
      'p_movimiento_id': movimientoId,
      'p_clave_idempotencia': claveIdempotencia,
      'p_motivo_id': motivoId,
      'p_origen_ubicacion_id': origenId,
      'p_destino_ubicacion_id': destinoId,
      'p_lineas': [
        for (final line in lineas)
          {
            'id': line.id,
            'producto_id': line.productoId,
            'cantidad': line.cantidad,
            if (line.fechaVencimiento != null) ...{
              'fecha_vencimiento': line.fechaVencimiento,
              'codigo_lote': line.codigoLote,
            },
          },
      ],
      'p_texto_libre': textoLibre,
    };
  }
}

TransferReason? suggestReason(
  List<TransferReason> reasons, {
  required String origenTipo,
  required String destinoTipo,
}) {
  String? codigo;
  if (origenTipo == 'almacen' && destinoTipo == 'tienda') {
    codigo = 'reposicion_tienda';
  } else if (origenTipo == 'tienda' && destinoTipo == 'almacen') {
    codigo = 'devolucion_almacen';
  } else if (origenTipo == destinoTipo) {
    codigo = 'reorganizacion';
  }
  if (codigo != null) {
    for (final reason in reasons) {
      if (reason.codigo == codigo) {
        return reason;
      }
    }
  }
  for (final reason in reasons) {
    if (!reason.esOtro) {
      return reason;
    }
  }
  return null;
}

/// Solo la devolución a almacén puede mover lotes vencidos (igual que el SQL).
bool allowsExpired(TransferReason reason) {
  return reason.codigo == 'devolucion_almacen';
}

/// Para pedir confirmación antes de registrar.
bool includesExpired(TransferRequest request, DateTime today) {
  final todayDate = _dateOnly(today);
  return request.lineas.any((line) {
    final fecha = line.fechaVencimiento;
    return fecha != null && _parseDate(fecha).isBefore(todayDate);
  });
}

DateTime _dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

DateTime _parseDate(String value) {
  final parsed = DateTime.tryParse(value);
  if (parsed == null) {
    return DateTime(9999, 12, 31);
  }
  return _dateOnly(parsed);
}

List<TransferLot> allocateFefo(
  List<TransferLot> lots,
  int cantidad,
  DateTime today, {
  bool includeExpired = false,
}) {
  if (cantidad <= 0) return const [];
  final todayDate = _dateOnly(today);
  final candidates = lots
      .where(
        (lot) =>
            lot.cantidad > 0 &&
            (includeExpired ||
                !_parseDate(lot.fechaVencimiento).isBefore(todayDate)),
      )
      .toList()
    ..sort((a, b) {
      final byDate = _parseDate(
        a.fechaVencimiento,
      ).compareTo(_parseDate(b.fechaVencimiento));
      if (byDate != 0) return byDate;
      return a.codigoLote.compareTo(b.codigoLote);
    });

  var remaining = cantidad;
  final result = <TransferLot>[];
  for (final lot in candidates) {
    if (remaining <= 0) break;
    final take = math.min(remaining, lot.cantidad);
    if (take <= 0) continue;
    result.add(
      TransferLot(
        fechaVencimiento: lot.fechaVencimiento,
        codigoLote: lot.codigoLote,
        cantidad: take,
      ),
    );
    remaining -= take;
  }
  if (remaining > 0) return const [];
  return result;
}

int availableQuantity(
  TransferProductStock stock,
  String origenId,
  DateTime today, {
  bool includeExpired = false,
}) {
  if (!stock.controlaVencimiento) {
    return stock.stockByLocation[origenId] ?? 0;
  }
  final todayDate = _dateOnly(today);
  var total = 0;
  for (final lot in stock.originLots) {
    if (lot.cantidad > 0 &&
        (includeExpired ||
            !_parseDate(lot.fechaVencimiento).isBefore(todayDate))) {
      total += lot.cantidad;
    }
  }
  return total;
}

TransferRequest buildTransferRequest({
  required String productoId,
  required int cantidad,
  required TransferProductStock stock,
  required TransferReason motivo,
  required String origenId,
  required String destinoId,
  String? textoLibre,
  required DateTime today,
  String Function() newId = newUuidV4,
}) {
  if (origenId == destinoId) {
    throw const TransferRepositoryException(TransferErrorKind.sameLocation);
  }
  if (cantidad <= 0) {
    throw const TransferRepositoryException(TransferErrorKind.invalid);
  }
  final includeExpired = allowsExpired(motivo);
  final available = availableQuantity(
    stock,
    origenId,
    today,
    includeExpired: includeExpired,
  );
  if (cantidad > available) {
    throw const TransferRepositoryException(
      TransferErrorKind.insufficientStock,
    );
  }
  final trimmedText = textoLibre?.trim();
  final normalizedText = trimmedText == null || trimmedText.isEmpty
      ? null
      : trimmedText;
  if (motivo.esOtro && normalizedText == null) {
    throw const TransferRepositoryException(TransferErrorKind.textRequired);
  }
  if (normalizedText != null && normalizedText.length > 500) {
    throw const TransferRepositoryException(TransferErrorKind.invalid);
  }

  final movimientoId = newId();
  final lineas = <TransferLine>[];
  if (!stock.controlaVencimiento) {
    lineas.add(
      TransferLine(
        id: newId(),
        productoId: productoId,
        cantidad: cantidad,
      ),
    );
  } else {
    final allocated = allocateFefo(
      stock.originLots,
      cantidad,
      today,
      includeExpired: includeExpired,
    );
    if (allocated.isEmpty) {
      throw const TransferRepositoryException(
        TransferErrorKind.insufficientStock,
      );
    }
    for (final lot in allocated) {
      lineas.add(
        TransferLine(
          id: newId(),
          productoId: productoId,
          cantidad: lot.cantidad,
          fechaVencimiento: lot.fechaVencimiento,
          codigoLote: lot.codigoLote,
        ),
      );
    }
  }

  return TransferRequest(
    movimientoId: movimientoId,
    claveIdempotencia: 'transferencia-$movimientoId',
    motivoId: motivo.id,
    origenId: origenId,
    destinoId: destinoId,
    lineas: List.unmodifiable(lineas),
    textoLibre: normalizedText,
  );
}

abstract class TransferRepository {
  Future<TransferSetup> loadSetup();

  Future<TransferProductStock> loadProductStock({
    required String productoId,
    required String origenId,
  });

  Future<void> register(TransferRequest request);
}

class SupabaseTransferRepository implements TransferRepository {
  SupabaseTransferRepository(this._client);

  final SupabaseClient _client;

  Future<String> _empresaId() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const TransferRepositoryException(TransferErrorKind.forbidden);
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
      throw const TransferRepositoryException(TransferErrorKind.forbidden);
    }
    return empresaId;
  }

  @override
  Future<TransferSetup> loadSetup() async {
    try {
      final empresaId = await _empresaId();
      final locationRows = await _client
          .from('ubicaciones')
          .select('id, nombre, tipo')
          .eq('empresa_id', empresaId)
          .eq('activa', true)
          .order('nombre');
      final reasonRows = await _client
          .from('motivos')
          .select('id, codigo, nombre_es, nombre_en, es_otro')
          .eq('empresa_id', empresaId)
          .eq('tipo', 'transferencia')
          .eq('activo', true);
      final locations = _rows(locationRows).map((row) {
        return TransferLocation(
          id: row['id'] as String? ?? '',
          nombre: row['nombre'] as String? ?? '',
          tipo: row['tipo'] as String? ?? '',
        );
      }).toList();
      final reasons = _rows(reasonRows).map((row) {
        return TransferReason(
          id: row['id'] as String? ?? '',
          codigo: row['codigo'] as String?,
          nombreEs: row['nombre_es'] as String? ?? '',
          nombreEn: row['nombre_en'] as String?,
          esOtro: row['es_otro'] == true,
        );
      }).toList();
      return TransferSetup(
        locations: List.unmodifiable(locations),
        reasons: List.unmodifiable(reasons),
      );
    } catch (error) {
      throw _toException(error);
    }
  }

  @override
  Future<TransferProductStock> loadProductStock({
    required String productoId,
    required String origenId,
  }) async {
    try {
      final empresaId = await _empresaId();
      final productRow = await _client
          .from('productos')
          .select('controla_vencimiento')
          .eq('empresa_id', empresaId)
          .eq('id', productoId)
          .maybeSingle();
      final controlaVencimiento =
          productRow?['controla_vencimiento'] == true;
      final stockRows = await _client
          .from('stock')
          .select('ubicacion_id, cantidad')
          .eq('empresa_id', empresaId)
          .eq('producto_id', productoId);
      final stockByLocation = <String, int>{};
      for (final row in _rows(stockRows)) {
        final ubicacionId = row['ubicacion_id'] as String? ?? '';
        final cantidad = row['cantidad'];
        if (ubicacionId.isNotEmpty) {
          stockByLocation[ubicacionId] = _toInt(cantidad);
        }
      }
      final lots = <TransferLot>[];
      if (controlaVencimiento) {
        final lotRows = await _client
            .from('stock_lotes')
            .select('fecha_vencimiento, codigo_lote, cantidad')
            .eq('empresa_id', empresaId)
            .eq('producto_id', productoId)
            .eq('ubicacion_id', origenId)
            .gt('cantidad', 0);
        for (final row in _rows(lotRows)) {
          lots.add(
            TransferLot(
              fechaVencimiento: _dateText(row['fecha_vencimiento']),
              codigoLote: row['codigo_lote'] as String? ?? '',
              cantidad: _toInt(row['cantidad']),
            ),
          );
        }
      }
      final positionRows = await _client
          .from('producto_posiciones')
          .select('ubicacion_id, posicion')
          .eq('empresa_id', empresaId)
          .eq('producto_id', productoId);
      final rackByLocation = <String, String>{
        for (final row in _rows(positionRows))
          row['ubicacion_id'] as String? ?? '':
              row['posicion'] as String? ?? '',
      };
      return TransferProductStock(
        rackByLocation: Map.unmodifiable(rackByLocation),
        controlaVencimiento: controlaVencimiento,
        stockByLocation: Map.unmodifiable(stockByLocation),
        originLots: List.unmodifiable(lots),
      );
    } catch (error) {
      throw _toException(error);
    }
  }

  @override
  Future<void> register(TransferRequest request) async {
    try {
      final empresaId = await _empresaId();
      await _client.rpc(
        'registrar_transferencia',
        params: request.toRpcParams(empresaId),
      );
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

  int _toInt(Object? value) {
    if (value is num) return value.toInt();
    return int.tryParse('$value') ?? 0;
  }

  String _dateText(Object? value) {
    final text = '$value';
    if (text.length >= 10) return text.substring(0, 10);
    return text;
  }

  TransferRepositoryException _toException(Object error) {
    if (error is TransferRepositoryException) {
      return error;
    }
    if (error is PostgrestException) {
      if (error.code == '23514') {
        final text = '${error.message} ${error.details ?? ''}'.toLowerCase();
        if (text.contains('stock insuficiente')) {
          return TransferRepositoryException(
            TransferErrorKind.insufficientStock,
            cause: error,
          );
        }
        return TransferRepositoryException(
          TransferErrorKind.invalid,
          cause: error,
        );
      }
      if (error.code == '42501') {
        return TransferRepositoryException(
          TransferErrorKind.forbidden,
          cause: error,
        );
      }
      final text = '${error.message} ${error.details ?? ''}';
      if (_looksOffline(text)) {
        return TransferRepositoryException(
          TransferErrorKind.offline,
          cause: error,
        );
      }
      return TransferRepositoryException(
        TransferErrorKind.unknown,
        cause: error,
      );
    }
    if (_looksOffline(error.toString())) {
      return TransferRepositoryException(
        TransferErrorKind.offline,
        cause: error,
      );
    }
    return TransferRepositoryException(
      TransferErrorKind.unknown,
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

final transferRepositoryProvider = Provider<TransferRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseTransferRepository(client);
});

final transferSetupProvider = FutureProvider.autoDispose<TransferSetup>((
  ref,
) async {
  return ref.watch(transferRepositoryProvider).loadSetup();
}, retry: (_, _) => null);
