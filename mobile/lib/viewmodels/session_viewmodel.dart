import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketbase/pocketbase.dart';

import '../config/app_config.dart';
import '../data/providers.dart';
import '../domain/models.dart';

final sessionProvider = AsyncNotifierProvider<SessionViewModel, SessionState>(SessionViewModel.new);

/// Identificación del productor con su código y configuración de la URL del servidor.
class SessionViewModel extends AsyncNotifier<SessionState> {
  @override
  Future<SessionState> build() async {
    final guardada = await ref.read(sessionRepositoryProvider).cargar();
    // La verificación corre en segundo plano: no retrasa el arranque, aunque no haya red.
    if (guardada.estaIdentificado) Future.microtask(() => _verificarProductor(guardada));
    return guardada;
  }

  /// Si el servidor se reinició y el productor ya no existe, cierra la sesión.
  Future<void> _verificarProductor(SessionState s) async {
    try {
      await PocketBase(s.servidorUrl)
          .collection('productores')
          .getOne(s.productorId!)
          .timeout(const Duration(seconds: 3));
    } on ClientException catch (e) {
      if (e.statusCode != 404) return;
      final limpia = s.cerrarSesion();
      await ref.read(sessionRepositoryProvider).guardar(limpia);
      state = AsyncData(limpia);
    } catch (_) {
      // Sin conexión: se mantiene la sesión local.
    }
  }

  SessionState get _actual => state.valueOrNull ?? SessionState(servidorUrl: AppConfig.defaultServerUrl);

  /// Devuelve null si el ingreso fue correcto, o el mensaje de error para mostrar.
  Future<String?> ingresar(String codigo) async {
    final limpio = codigo.trim().toUpperCase();
    if (limpio.isEmpty) return 'Escribe tu código de productor.';
    try {
      final productor = await PocketBase(_actual.servidorUrl)
          .collection('productores')
          .getFirstListItem('codigo = "${_escapar(limpio)}"')
          .timeout(AppConfig.timeout);
      final nuevo = _actual.copyWith(codigo: limpio, productorId: productor.id);
      await ref.read(sessionRepositoryProvider).guardar(nuevo);
      state = AsyncData(nuevo);
      return null;
    } on ClientException catch (e) {
      if (e.statusCode == 404) return 'No encontramos ese código. Consúltalo en el centro de acopio.';
      return 'Sin conexión con el servidor. Revisa que el teléfono esté en la misma red que la laptop y que el servidor esté encendido.';
    } catch (e) {
      return 'Sin conexión con el servidor. Revisa que el teléfono esté en la misma red que la laptop y que el servidor esté encendido.';
    }
  }

  Future<void> guardarServidor(String url) async {
    final nuevo = _actual.copyWith(servidorUrl: url.trim());
    await ref.read(sessionRepositoryProvider).guardar(nuevo);
    state = AsyncData(nuevo);
  }

  Future<void> cerrarSesion() async {
    final nuevo = _actual.cerrarSesion();
    await ref.read(sessionRepositoryProvider).guardar(nuevo);
    state = AsyncData(nuevo);
  }

  static String _escapar(String texto) => texto.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
}
