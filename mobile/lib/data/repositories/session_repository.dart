import 'package:drift/drift.dart';

import '../../config/app_config.dart';
import '../../domain/models.dart';
import '../local/app_database.dart';

/// Guarda en Drift el código del productor y la URL del servidor.
class SessionRepository {
  SessionRepository(this._db);

  final AppDatabase _db;

  Future<SessionState> cargar() async {
    final fila = await _db.leerSesion();
    return SessionState(
      codigo: fila?.codigo,
      productorId: fila?.productorId,
      servidorUrl: fila?.servidorUrl ?? AppConfig.defaultServerUrl,
    );
  }

  Future<void> guardar(SessionState s) => _db.guardarSesion(
        SesionCompanion(
          id: const Value(1),
          codigo: Value(s.codigo),
          productorId: Value(s.productorId),
          servidorUrl: Value(s.servidorUrl),
        ),
      );
}
