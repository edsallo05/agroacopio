import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../data/repositories/offline_cache.dart';
import 'session_viewmodel.dart';

/// Nombre del productor que ingresó. Se guarda en caché para verlo sin conexión.
final nombreProductorProvider = FutureProvider<String?>((ref) async {
  final pid = ref.watch(sessionProvider.select((s) => s.valueOrNull?.productorId));
  if (pid == null) return null;
  final pb = ref.watch(pocketBaseProvider);
  final db = ref.watch(databaseProvider);
  final f = await leerConRespaldo<String>(
    db: db,
    clave: 'productor:$pid',
    remoto: () async {
      final registro = await pb.collection('productores').getOne(pid);
      return [registro.getStringValue('nombre')];
    },
    aMapa: (nombre) => <String, dynamic>{'nombre': nombre},
    desdeMapa: (m) => m['nombre'] as String,
  );
  return f.data.isEmpty ? null : f.data.first;
});
