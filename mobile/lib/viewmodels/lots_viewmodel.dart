import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../data/repositories/lot_repository.dart';
import '../data/repositories/offline_cache.dart';
import '../domain/models.dart';
import 'session_viewmodel.dart';

class LotsState {
  LotsState({
    this.lotes = const [],
    this.filtro,
    this.cargando = false,
    this.desactualizado = false,
    this.actualizadoEn,
    this.error,
  });

  final List<Lot> lotes;
  final EtapaLote? filtro;
  final bool cargando;
  final bool desactualizado;
  final DateTime? actualizadoEn;
  final String? error;

  List<Lot> get visibles => filtro == null ? lotes : lotes.where((l) => l.etapa == filtro).toList();

  LotsState copyWith({
    List<Lot>? lotes,
    EtapaLote? Function()? filtro,
    bool? cargando,
    bool? desactualizado,
    DateTime? actualizadoEn,
    String? Function()? error,
  }) =>
      LotsState(
        lotes: lotes ?? this.lotes,
        filtro: filtro != null ? filtro() : this.filtro,
        cargando: cargando ?? this.cargando,
        desactualizado: desactualizado ?? this.desactualizado,
        actualizadoEn: actualizadoEn ?? this.actualizadoEn,
        error: error != null ? error() : this.error,
      );
}

final lotsProvider = NotifierProvider<LotsViewModel, LotsState>(LotsViewModel.new);

/// Carga los lotes y se suscribe a sus cambios: cuando el centro cambia una etapa, la lista se actualiza sola.
class LotsViewModel extends Notifier<LotsState> {
  late LotRepository _repo;
  String? _productorId;
  Future<void> Function()? _cancelarEscucha;

  @override
  LotsState build() {
    _repo = ref.watch(lotRepositoryProvider);
    _productorId = ref.watch(sessionProvider.select((s) => s.valueOrNull?.productorId));
    ref.onDispose(() {
      _cancelarEscucha?.call();
      _cancelarEscucha = null;
    });
    if (_productorId == null) return LotsState();
    Future.microtask(cargar);
    return LotsState(cargando: true);
  }

  Future<void> cargar() async {
    final pid = _productorId;
    if (pid == null) return;
    state = state.copyWith(cargando: true, error: () => null);
    try {
      final f = await _repo.lotes(pid);
      ref.read(conexionProvider.notifier).state = !f.desactualizado;
      state = state.copyWith(
        lotes: f.data,
        cargando: false,
        desactualizado: f.desactualizado,
        actualizadoEn: f.actualizadoEn,
      );
      if (!f.desactualizado) await _escuchar(pid);
    } on SinDatosException {
      ref.read(conexionProvider.notifier).state = false;
      state = state.copyWith(cargando: false, error: () => 'Sin conexión y sin datos guardados.');
    } catch (_) {
      state = state.copyWith(cargando: false, error: () => 'No se pudieron cargar los lotes.');
    }
  }

  Future<void> _escuchar(String pid) async {
    await _cancelarEscucha?.call();
    _cancelarEscucha = null;
    try {
      _cancelarEscucha = await _repo.suscribir(pid, _alCambiar);
    } catch (_) {
      // Sin tiempo real: la lista se actualiza al arrastrar hacia abajo.
    }
  }

  void _alCambiar(Lot lote, String accion) {
    final lista = [...state.lotes];
    final i = lista.indexWhere((l) => l.id == lote.id);
    if (accion == 'delete') {
      if (i >= 0) lista.removeAt(i);
    } else if (i >= 0) {
      lista[i] = lote;
    } else {
      lista.insert(0, lote);
    }
    state = state.copyWith(lotes: lista);
    _repo.guardarLotes(_productorId!, lista);
  }

  void filtrar(EtapaLote? etapa) => state = state.copyWith(filtro: () => etapa);

  /// Cancela un anuncio y recarga. Lanza excepción si no hay red o el servidor rechaza el cambio.
  Future<void> cancelar(Lot lote) async {
    await _repo.cancelar(lote.id);
    await cargar();
  }
}
