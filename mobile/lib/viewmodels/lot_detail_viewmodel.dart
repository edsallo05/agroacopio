import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../data/repositories/offline_cache.dart';
import '../domain/models.dart';
import 'lots_viewmodel.dart';

/// Línea de tiempo de un lote. Se vuelve a pedir cuando cambia su etapa en la lista en vivo.
final eventosProvider = FutureProvider.family<Fetched<List<Evento>>, String>((ref, loteId) {
  ref.watch(lotsProvider.select((s) => _etapaDe(s.lotes, loteId)));
  return ref.watch(lotRepositoryProvider).eventos(loteId);
});

EtapaLote? _etapaDe(List<Lot> lotes, String id) {
  for (final l in lotes) {
    if (l.id == id) return l.etapa;
  }
  return null;
}

/// Busca un lote por id en la lista ya cargada (así el detalle también se actualiza en vivo).
Lot? lotePorId(List<Lot> lotes, String id) {
  for (final l in lotes) {
    if (l.id == id) return l;
  }
  return null;
}
