import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../data/repositories/offline_cache.dart';
import 'lots_viewmodel.dart';
import 'session_viewmodel.dart';

const maximoFotos = 3;

class EstadoAnuncio {
  EstadoAnuncio({
    this.productoId,
    this.cantidadTexto = '',
    this.fecha,
    this.fotos = const [],
    this.enviando = false,
    this.error,
    this.errores = const {},
  });

  final String? productoId;
  final String cantidadTexto;
  final DateTime? fecha;
  final List<String> fotos;
  final bool enviando;
  /// Error general (por ejemplo, sin conexión al enviar).
  final String? error;
  /// Errores por campo: 'producto', 'cantidad' y 'fecha'.
  final Map<String, String> errores;

  EstadoAnuncio copyWith({
    String? Function()? productoId,
    String? cantidadTexto,
    DateTime? fecha,
    List<String>? fotos,
    bool? enviando,
    String? Function()? error,
    Map<String, String>? errores,
  }) =>
      EstadoAnuncio(
        productoId: productoId != null ? productoId() : this.productoId,
        cantidadTexto: cantidadTexto ?? this.cantidadTexto,
        fecha: fecha ?? this.fecha,
        fotos: fotos ?? this.fotos,
        enviando: enviando ?? this.enviando,
        error: error != null ? error() : this.error,
        errores: errores ?? this.errores,
      );
}

/// Mensaje para la cantidad. Solo acepta números enteros mayores que cero.
String? errorDeCantidad(String texto) {
  final t = texto.trim();
  if (t.isEmpty) return 'Escribe la cantidad estimada en kilos.';
  final n = int.tryParse(t);
  if (n == null) return 'Escribe solo números enteros, por ejemplo 350.';
  if (n <= 0) return 'La cantidad debe ser mayor que cero.';
  if (n > 999999) return 'La cantidad máxima es 999 999 kg.';
  return null;
}

final announceProvider = NotifierProvider.autoDispose<AnnounceViewModel, EstadoAnuncio>(AnnounceViewModel.new);

/// Formulario de "Anunciar entrega". Se descarta al cerrar la pantalla.
class AnnounceViewModel extends AutoDisposeNotifier<EstadoAnuncio> {
  @override
  EstadoAnuncio build() {
    final hoy = DateTime.now();
    return EstadoAnuncio(fecha: DateTime(hoy.year, hoy.month, hoy.day).add(const Duration(days: 1)));
  }

  Map<String, String> _sin(String campo) => Map.of(state.errores)..remove(campo);

  void setProducto(String? id) =>
      state = state.copyWith(productoId: () => id, errores: _sin('producto'));

  void setCantidad(String texto) =>
      state = state.copyWith(cantidadTexto: texto, errores: _sin('cantidad'));

  void setFecha(DateTime fecha) => state = state.copyWith(fecha: fecha, errores: _sin('fecha'));

  void agregarFotos(List<String> rutas) =>
      state = state.copyWith(fotos: [...state.fotos, ...rutas].take(maximoFotos).toList());

  void quitarFoto(int indice) {
    final nuevas = [...state.fotos]..removeAt(indice);
    state = state.copyWith(fotos: nuevas);
  }

  /// Revisa todos los campos y devuelve un mensaje por cada uno que falte o esté mal.
  Map<String, String> validar() {
    final errores = <String, String>{};
    if (state.productoId == null) errores['producto'] = 'Selecciona un producto de la lista.';
    final mensajeCantidad = errorDeCantidad(state.cantidadTexto);
    if (mensajeCantidad != null) errores['cantidad'] = mensajeCantidad;
    if (state.fecha == null) errores['fecha'] = 'Selecciona la fecha esperada de llegada.';
    return errores;
  }

  /// Envía el anuncio. Devuelve el código del lote creado, o null si falló.
  Future<String?> enviar() async {
    final errores = validar();
    if (errores.isNotEmpty) {
      state = state.copyWith(errores: errores, error: () => null);
      return null;
    }
    final productorId = ref.read(sessionProvider).valueOrNull?.productorId;
    if (productorId == null) {
      state = state.copyWith(error: () => 'No hay sesión activa. Vuelve a ingresar.');
      return null;
    }
    state = state.copyWith(enviando: true, error: () => null, errores: {});
    try {
      final lote = await ref.read(lotRepositoryProvider).anunciar(
            productorId: productorId,
            productoId: state.productoId!,
            cantidadKg: double.parse(state.cantidadTexto.trim()),
            fechaPrevista: state.fecha!,
            rutasFotos: state.fotos,
          );
      state = state.copyWith(enviando: false);
      await ref.read(lotsProvider.notifier).cargar();
      return lote.codigo;
    } catch (e) {
      final mensaje = esErrorDeRed(e)
          ? 'Sin conexión. No se pudo enviar el anuncio.'
          : 'No se pudo enviar el anuncio. Intenta de nuevo.';
      state = state.copyWith(enviando: false, error: () => mensaje);
      return null;
    }
  }
}
