import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import 'lots_viewmodel.dart';

/// Revisa el servidor cada 2 segundos y actualiza conexionProvider.
/// Cuando la conexión vuelve, recarga los lotes.
final estadoServidorProvider = StreamProvider<bool>((ref) {
  final pb = ref.watch(pocketBaseProvider);
  final controlador = StreamController<bool>();
  var anterior = true;
  var cerrado = false;

  Future<void> revisar() async {
    var online = true;
    try {
      await pb.health.check().timeout(const Duration(seconds: 2));
    } catch (_) {
      online = false;
    }
    if (cerrado) return;
    final cambio = anterior != online;
    anterior = online;
    if (ref.read(conexionProvider) != online) {
      ref.read(conexionProvider.notifier).state = online;
    }
    if (cambio && !controlador.isClosed) controlador.add(online);
    if (cambio && online) ref.read(lotsProvider.notifier).cargar();
  }

  revisar();
  final timer = Timer.periodic(const Duration(seconds: 2), (_) => revisar());
  ref.onDispose(() {
    cerrado = true;
    timer.cancel();
    controlador.close();
  });
  return controlador.stream;
});
