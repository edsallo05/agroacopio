import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:pocketbase/pocketbase.dart';

import '../../config/app_config.dart';
import '../local/app_database.dart';

/// Resultado de una consulta: el dato y si viene de la caché (desactualizado).
class Fetched<T> {
  Fetched(this.data, {this.desactualizado = false, this.actualizadoEn});

  final T data;
  final bool desactualizado;
  final DateTime? actualizadoEn;
}

class SinDatosException implements Exception {
  @override
  String toString() => 'Sin conexión y sin datos guardados';
}

/// Errores que significan "no hay conexión con el servidor".
bool esErrorDeRed(Object e) =>
    e is TimeoutException || e is SocketException || (e is ClientException && e.statusCode == 0);

/// Pide los datos al servidor. Si falla la red, devuelve el último dato guardado en Drift.
Future<Fetched<List<T>>> leerConRespaldo<T>({
  required AppDatabase db,
  required String clave,
  required Future<List<T>> Function() remoto,
  required Map<String, dynamic> Function(T) aMapa,
  required T Function(Map<String, dynamic>) desdeMapa,
}) async {
  try {
    final datos = await remoto().timeout(AppConfig.timeout);
    await db.guardarCache(clave, jsonEncode(datos.map(aMapa).toList()));
    return Fetched(datos);
  } catch (e) {
    if (!esErrorDeRed(e)) rethrow;
    final cache = await db.leerCache(clave);
    if (cache == null) throw SinDatosException();
    final lista = (jsonDecode(cache.contenido) as List).cast<Map<String, dynamic>>().map(desdeMapa).toList();
    return Fetched(lista, desactualizado: true, actualizadoEn: cache.actualizado);
  }
}
