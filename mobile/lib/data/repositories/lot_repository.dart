import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pocketbase/pocketbase.dart';

import '../local/app_database.dart';
import '../mappers.dart';
import '../../domain/models.dart';
import 'offline_cache.dart';

class LotRepository {
  LotRepository(this._pb, this._db);

  final PocketBase _pb;
  final AppDatabase _db;

  /// Lotes del productor, ordenados del más reciente al más antiguo.
  Future<Fetched<List<Lot>>> lotes(String productorId) => leerConRespaldo<Lot>(
        db: _db,
        clave: 'lotes:$productorId',
        remoto: () async {
          final registros = await _pb.collection('lotes').getFullList(
                filter: 'productor = "$productorId"',
                sort: '-created',
                expand: 'producto',
              );
          return registros.map((r) => loteDesdeRegistro(r, _pb)).toList();
        },
        aMapa: (l) => l.toMap(),
        desdeMapa: Lot.fromMap,
      );

  /// Guarda en caché la lista actualizada (después de un cambio en vivo).
  Future<void> guardarLotes(String productorId, List<Lot> lotes) =>
      _db.guardarCache('lotes:$productorId', jsonEncode(lotes.map((l) => l.toMap()).toList()));

  /// Línea de tiempo de un lote: cada cambio de etapa con su fecha.
  Future<Fetched<List<Evento>>> eventos(String loteId) => leerConRespaldo<Evento>(
        db: _db,
        clave: 'eventos:$loteId',
        remoto: () async {
          final registros = await _pb.collection('eventos').getFullList(
                filter: 'lote = "$loteId"',
                sort: 'fecha',
              );
          return registros.map(eventoDesdeRegistro).toList();
        },
        aMapa: (e) => e.toMap(),
        desdeMapa: Evento.fromMap,
      );

  /// Anuncia una entrega. El servidor genera el código del lote y fija el estado inicial.
  Future<Lot> anunciar({
    required String productorId,
    required String productoId,
    required double cantidadKg,
    required DateTime fechaPrevista,
    List<String> rutasFotos = const [],
  }) async {
    final archivos = await Future.wait(rutasFotos.map((ruta) => http.MultipartFile.fromPath('fotos', ruta)));
    final registro = await _pb.collection('lotes').create(
      body: {
        'productor': productorId,
        'producto': productoId,
        'cantidad_estimada_kg': cantidadKg,
        'fecha_prevista': fechaPrevista.toUtc().toIso8601String(),
      },
      files: archivos,
      expand: 'producto',
    );
    return loteDesdeRegistro(registro, _pb);
  }

  /// Cancela un anuncio. Solo se permite mientras el lote esté en anunciado (lo valida el servidor).
  Future<void> cancelar(String loteId) =>
      _pb.collection('lotes').update(loteId, body: {'estado': 'cancelado'});

  /// Escucha los cambios de los lotes del productor. Devuelve la función para cancelar la escucha.
  Future<Future<void> Function()> suscribir(
    String productorId,
    void Function(Lot lote, String accion) alCambiar,
  ) =>
      _pb.collection('lotes').subscribe(
        '*',
        (e) {
          final registro = e.record;
          if (registro != null) alCambiar(loteDesdeRegistro(registro, _pb), e.action);
        },
        filter: 'productor = "$productorId"',
        expand: 'producto',
      );
}
