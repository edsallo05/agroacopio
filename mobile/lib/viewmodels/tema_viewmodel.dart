import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';

/// Preferencia de tema: sistema, claro u oscuro. Se guarda en Drift.
final temaProvider = NotifierProvider<TemaViewModel, ThemeMode>(TemaViewModel.new);

class TemaViewModel extends Notifier<ThemeMode> {
  static const _clave = 'ajustes:tema';

  @override
  ThemeMode build() {
    Future.microtask(_cargar);
    return ThemeMode.system;
  }

  Future<void> _cargar() async {
    final guardado = await ref.read(databaseProvider).leerCache(_clave);
    if (guardado == null) return;
    state = ThemeMode.values.firstWhere(
      (m) => m.name == guardado.contenido,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> cambiar(ThemeMode modo) async {
    state = modo;
    await ref.read(databaseProvider).guardarCache(_clave, modo.name);
  }
}
