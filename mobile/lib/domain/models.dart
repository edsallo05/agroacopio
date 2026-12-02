/// Modelos de dominio de la app. No dependen de PocketBase ni de Drift.
library;

/// Etapas del lote. El valor coincide con el campo `estado` del servidor.
enum EtapaLote {
  anunciado('anunciado', 'Anunciado'),
  recibido('recibido', 'Recibido'),
  enControl('en_control', 'En control'),
  aceptado('aceptado', 'Aceptado'),
  rechazado('rechazado', 'Rechazado'),
  cancelado('cancelado', 'Cancelado');

  const EtapaLote(this.valor, this.etiqueta);

  final String valor;
  final String etiqueta;

  static EtapaLote desde(String valor) =>
      EtapaLote.values.firstWhere((e) => e.valor == valor, orElse: () => EtapaLote.anunciado);
}

/// Factor que paga cada calidad sobre el precio por kilo (A 100 %, B 70 %, C 40 %).
double factorCalidad(String? calidad) => switch (calidad) {
      'A' => 1.0,
      'B' => 0.7,
      'C' => 0.4,
      _ => 0.0,
    };

class Lot {
  Lot({
    required this.id,
    required this.codigo,
    required this.productorId,
    required this.productoId,
    required this.productoNombre,
    required this.etapa,
    required this.cantidadEstimadaKg,
    required this.fechaPrevista,
    this.fechaRecepcion,
    this.pesoBruto,
    this.pesoRecipiente,
    this.calidad,
    this.precioKg,
    this.motivoRechazo,
    this.fotos = const [],
  });

  final String id;
  final String codigo;
  final String productorId;
  final String productoId;
  final String productoNombre;
  final EtapaLote etapa;
  final double cantidadEstimadaKg;
  final DateTime fechaPrevista;
  final DateTime? fechaRecepcion;
  final double? pesoBruto;
  final double? pesoRecipiente;
  final String? calidad;
  final double? precioKg;
  final String? motivoRechazo;
  final List<String> fotos;

  /// Peso neto: bruto menos recipiente. Se calcula, no se guarda.
  double? get pesoNeto => pesoBruto == null || pesoRecipiente == null ? null : pesoBruto! - pesoRecipiente!;

  /// Valor del lote: neto x precio x factor de calidad. Se calcula, no se guarda.
  double? get valor {
    final neto = pesoNeto;
    if (neto == null || precioKg == null || calidad == null) return null;
    return neto * precioKg! * factorCalidad(calidad);
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'codigo': codigo,
        'productorId': productorId,
        'productoId': productoId,
        'productoNombre': productoNombre,
        'etapa': etapa.valor,
        'cantidad': cantidadEstimadaKg,
        'fechaPrevista': fechaPrevista.toIso8601String(),
        'fechaRecepcion': fechaRecepcion?.toIso8601String(),
        'pesoBruto': pesoBruto,
        'pesoRecipiente': pesoRecipiente,
        'calidad': calidad,
        'precioKg': precioKg,
        'motivo': motivoRechazo,
        'fotos': fotos,
      };

  factory Lot.fromMap(Map<String, dynamic> m) => Lot(
        id: m['id'] as String,
        codigo: m['codigo'] as String,
        productorId: m['productorId'] as String,
        productoId: m['productoId'] as String,
        productoNombre: m['productoNombre'] as String,
        etapa: EtapaLote.desde(m['etapa'] as String),
        cantidadEstimadaKg: (m['cantidad'] as num).toDouble(),
        fechaPrevista: DateTime.parse(m['fechaPrevista'] as String),
        fechaRecepcion: m['fechaRecepcion'] == null ? null : DateTime.parse(m['fechaRecepcion'] as String),
        pesoBruto: (m['pesoBruto'] as num?)?.toDouble(),
        pesoRecipiente: (m['pesoRecipiente'] as num?)?.toDouble(),
        calidad: m['calidad'] as String?,
        precioKg: (m['precioKg'] as num?)?.toDouble(),
        motivoRechazo: m['motivo'] as String?,
        fotos: (m['fotos'] as List).cast<String>(),
      );
}

/// Un cambio de etapa de un lote (fila de la línea de tiempo).
class Evento {
  Evento({this.deEstado, required this.aEstado, required this.fecha});

  final EtapaLote? deEstado;
  final EtapaLote aEstado;
  final DateTime fecha;

  Map<String, dynamic> toMap() => {
        'deEstado': deEstado?.valor,
        'aEstado': aEstado.valor,
        'fecha': fecha.toIso8601String(),
      };

  factory Evento.fromMap(Map<String, dynamic> m) => Evento(
        deEstado: m['deEstado'] == null ? null : EtapaLote.desde(m['deEstado'] as String),
        aEstado: EtapaLote.desde(m['aEstado'] as String),
        fecha: DateTime.parse(m['fecha'] as String),
      );
}

class Producto {
  Producto({required this.id, required this.nombre, required this.precioKg, required this.vidaUtilDias});

  final String id;
  final String nombre;
  final double precioKg;
  final int vidaUtilDias;

  Map<String, dynamic> toMap() => {'id': id, 'nombre': nombre, 'precioKg': precioKg, 'vidaUtilDias': vidaUtilDias};

  factory Producto.fromMap(Map<String, dynamic> m) => Producto(
        id: m['id'] as String,
        nombre: m['nombre'] as String,
        precioKg: (m['precioKg'] as num).toDouble(),
        vidaUtilDias: m['vidaUtilDias'] as int,
      );
}

class Pago {
  Pago({
    required this.id,
    required this.referencia,
    required this.monto,
    required this.fecha,
    this.concepto = '',
    this.lotes = const [],
    this.productos = const [],
  });

  final String id;
  final String referencia;
  final double monto;
  final DateTime fecha;
  final String concepto;
  /// Códigos de los lotes que cubre el pago (LOT-0006...).
  final List<String> lotes;
  /// Nombres de los productos de esos lotes.
  final List<String> productos;

  Map<String, dynamic> toMap() => {
        'id': id,
        'referencia': referencia,
        'monto': monto,
        'fecha': fecha.toIso8601String(),
        'concepto': concepto,
        'lotes': lotes,
        'productos': productos,
      };

  factory Pago.fromMap(Map<String, dynamic> m) => Pago(
        id: m['id'] as String,
        referencia: m['referencia'] as String,
        monto: (m['monto'] as num).toDouble(),
        fecha: DateTime.parse(m['fecha'] as String),
        concepto: (m['concepto'] as String?) ?? '',
        lotes: ((m['lotes'] as List?) ?? []).cast<String>(),
        productos: ((m['productos'] as List?) ?? []).cast<String>(),
      );
}

/// Resumen de la cuenta del productor. Ningún valor se guarda, todo se calcula.
class ResumenCuenta {
  ResumenCuenta({required this.acreditado, required this.pagado});

  final double acreditado;
  final double pagado;

  double get saldo => acreditado - pagado;
}

ResumenCuenta calcularResumen(List<Lot> lotes, List<Pago> pagos) {
  final acreditado = lotes
      .where((l) => l.etapa == EtapaLote.aceptado)
      .fold<double>(0, (suma, l) => suma + (l.valor ?? 0));
  final pagado = pagos.fold<double>(0, (suma, p) => suma + p.monto);
  return ResumenCuenta(acreditado: acreditado, pagado: pagado);
}

/// Sesión local del productor (código, id en el servidor y URL del servidor).
class SessionState {
  SessionState({this.codigo, this.productorId, required this.servidorUrl});

  final String? codigo;
  final String? productorId;
  final String servidorUrl;

  bool get estaIdentificado => productorId != null;

  SessionState copyWith({String? codigo, String? productorId, String? servidorUrl}) => SessionState(
        codigo: codigo ?? this.codigo,
        productorId: productorId ?? this.productorId,
        servidorUrl: servidorUrl ?? this.servidorUrl,
      );

  /// Cierra la sesión pero conserva la URL del servidor.
  SessionState cerrarSesion() => SessionState(servidorUrl: servidorUrl);
}
