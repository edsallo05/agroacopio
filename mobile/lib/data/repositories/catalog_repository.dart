import 'package:pocketbase/pocketbase.dart';

import '../../domain/models.dart';
import '../local/app_database.dart';
import '../mappers.dart';
import 'offline_cache.dart';

/// Catálogo de productos con su precio vigente y pagos del productor (solo lectura).
class CatalogRepository {
  CatalogRepository(this._pb, this._db);

  final PocketBase _pb;
  final AppDatabase _db;

  Future<Fetched<List<Producto>>> productos() => leerConRespaldo<Producto>(
        db: _db,
        clave: 'productos',
        remoto: () async {
          final registros = await _pb.collection('productos').getFullList(sort: 'nombre');
          return registros.map(productoDesdeRegistro).toList();
        },
        aMapa: (p) => p.toMap(),
        desdeMapa: Producto.fromMap,
      );

  Future<Fetched<List<Pago>>> pagos(String productorId) => leerConRespaldo<Pago>(
        db: _db,
        clave: 'pagos:$productorId',
        remoto: () async {
          final registros = await _pb.collection('pagos').getFullList(
                filter: 'productor = "$productorId"',
                sort: '-fecha',
                expand: 'lotes.producto',
              );
          return registros.map(pagoDesdeRegistro).toList();
        },
        aMapa: (p) => p.toMap(),
        desdeMapa: Pago.fromMap,
      );
}
