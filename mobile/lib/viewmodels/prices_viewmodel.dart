import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketbase/pocketbase.dart';

import '../config/app_config.dart';
import '../data/providers.dart';
import '../data/repositories/offline_cache.dart';
import '../domain/models.dart';

/// Productos con su precio vigente. Primero usa la caché si no hay red;
/// después escucha cambios para actualizarse sola.
final productosProvider = FutureProvider<Fetched<List<Producto>>>((ref) async {
  final pb = ref.watch(pocketBaseProvider);
  final repo = ref.watch(catalogRepositoryProvider);
  final datos = await repo.productos();

  Future<void> Function()? cancelar;
  ref.onDispose(() => cancelar?.call());
  unawaited(_escucharProductos(pb, () => ref.invalidateSelf()).then((c) => cancelar = c));
  return datos;
});

Future<Future<void> Function()?> _escucharProductos(PocketBase pb, void Function() alCambiar) async {
  try {
    return await pb
        .collection('productos')
        .subscribe('*', (_) => alCambiar())
        .timeout(AppConfig.timeout);
  } catch (_) {
    return null; // sin tiempo real: se actualiza al reabrir la pantalla
  }
}
