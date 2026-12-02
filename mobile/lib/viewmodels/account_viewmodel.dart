import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../domain/models.dart';
import 'lots_viewmodel.dart';
import 'session_viewmodel.dart';

class DatosCuenta {
  DatosCuenta({required this.resumen, required this.pagos, this.desactualizado = false, this.actualizadoEn});

  final ResumenCuenta resumen;
  final List<Pago> pagos;
  final bool desactualizado;
  final DateTime? actualizadoEn;
}

/// Cuenta del productor: acreditado (lotes aceptados), pagado y saldo. Se recalcula al cambiar un lote.
final accountProvider = FutureProvider<DatosCuenta?>((ref) async {
  final productorId = ref.watch(sessionProvider.select((s) => s.valueOrNull?.productorId));
  final lotes = ref.watch(lotsProvider.select((s) => s.lotes));
  final sinConexion = !ref.watch(conexionProvider);
  if (productorId == null) return null;

  final pagos = await ref.watch(catalogRepositoryProvider).pagos(productorId);
  return DatosCuenta(
    resumen: calcularResumen(lotes, pagos.data),
    pagos: pagos.data,
    desactualizado: pagos.desactualizado || sinConexion,
    actualizadoEn: pagos.actualizadoEn,
  );
});
