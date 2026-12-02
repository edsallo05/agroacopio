import 'package:pocketbase/pocketbase.dart';

import '../domain/models.dart';

/// Convierte registros de PocketBase en modelos de dominio.
/// Los nombres de campo (snake_case) son el contrato con el backend.

DateTime? _fecha(String texto) => texto.isEmpty ? null : DateTime.tryParse(texto)?.toLocal();

double? _positivo(double v) => v > 0 ? v : null;

String _nombreProducto(RecordModel r) =>
    r.get<RecordModel?>('expand.producto')?.getStringValue('nombre') ?? '';

Lot loteDesdeRegistro(RecordModel r, PocketBase pb) {
  final bruto = _positivo(r.getDoubleValue('peso_bruto'));
  final calidad = r.getStringValue('calidad');
  final motivo = r.getStringValue('motivo_rechazo');
  return Lot(
    id: r.id,
    codigo: r.getStringValue('codigo'),
    productorId: r.getStringValue('productor'),
    productoId: r.getStringValue('producto'),
    productoNombre: _nombreProducto(r),
    etapa: EtapaLote.desde(r.getStringValue('estado')),
    cantidadEstimadaKg: r.getDoubleValue('cantidad_estimada_kg'),
    fechaPrevista: _fecha(r.getStringValue('fecha_prevista')) ?? DateTime.now(),
    fechaRecepcion: _fecha(r.getStringValue('fecha_recepcion')),
    pesoBruto: bruto,
    pesoRecipiente: bruto == null ? null : r.getDoubleValue('peso_recipiente'),
    calidad: calidad.isEmpty ? null : calidad,
    precioKg: _positivo(r.getDoubleValue('precio_kg')),
    motivoRechazo: motivo.isEmpty ? null : motivo,
    fotos: r.getListValue<String>('fotos').map((f) => pb.files.getUrl(r, f).toString()).toList(),
  );
}

Evento eventoDesdeRegistro(RecordModel r) {
  final de = r.getStringValue('de_estado');
  return Evento(
    deEstado: de.isEmpty ? null : EtapaLote.desde(de),
    aEstado: EtapaLote.desde(r.getStringValue('a_estado')),
    fecha: _fecha(r.getStringValue('fecha')) ?? DateTime.now(),
  );
}

Producto productoDesdeRegistro(RecordModel r) => Producto(
      id: r.id,
      nombre: r.getStringValue('nombre'),
      precioKg: r.getDoubleValue('precio_kg'),
      vidaUtilDias: r.getIntValue('vida_util_dias'),
    );

Pago pagoDesdeRegistro(RecordModel r) {
  final lotesExpandidos = r.get<List<RecordModel>?>('expand.lotes') ?? [];
  final codigos = lotesExpandidos.map((l) => l.getStringValue('codigo')).toList();
  final productos = lotesExpandidos
      .map((l) => l.get<RecordModel?>('expand.producto')?.getStringValue('nombre') ?? '')
      .where((n) => n.isNotEmpty)
      .toSet()
      .toList();
  return Pago(
    id: r.id,
    referencia: r.getStringValue('referencia'),
    monto: r.getDoubleValue('monto'),
    fecha: _fecha(r.getStringValue('fecha')) ?? DateTime.now(),
    concepto: r.getStringValue('concepto'),
    lotes: codigos,
    productos: productos,
  );
}
