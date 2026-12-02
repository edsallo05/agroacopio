import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../viewmodels/conexion_viewmodel.dart';
import '../viewmodels/lots_viewmodel.dart';
import 'account_view.dart';
import 'announce_view.dart';
import 'lots_view.dart';
import 'prices_view.dart';
import 'widgets/common.dart';

/// Contenedor de las tres pestañas. El diseño se arma con una columna explícita
/// (contenido + barra) en lugar de los slots del Scaffold, para que la altura
/// del contenido y la posición de la barra no dependan del Scaffold.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _indice = 0;

  @override
  Widget build(BuildContext context) {
    final sinConexion = !ref.watch(conexionProvider);
    ref.watch(estadoServidorProvider); // mantiene viva la revisión del servidor
    final sinLotes = ref.watch(lotsProvider.select((s) => s.lotes.isEmpty && !s.cargando && s.error == null));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (sinConexion)
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: BannerAvisoCerrable(icono: 'cloud_off', texto: 'Sin conexión con el servidor. Mostrando datos guardados.'),
              ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: IndexedStack(
                      index: _indice,
                      children: const [LotsView(), AccountView(), PricesView()],
                    ),
                  ),
                  if (_indice == 0 && !sinLotes)
                    Positioned(
                      right: 16,
                      bottom: 16,
                      child: FloatingActionButton.extended(
                        heroTag: 'anunciar',
                        onPressed: sinConexion ? null : () => abrirAnunciarEntrega(context),
                        backgroundColor: sinConexion ? AppColors.surfaceContainerHigh : AppColors.primaryContainer,
                        foregroundColor: sinConexion ? AppColors.outline : AppColors.onPrimaryContainer,
                        elevation: 4,
                        icon: MsIcon('add', size: 20, color: sinConexion ? AppColors.outline : AppColors.onPrimaryContainer),
                        label: Text(
                          'Anunciar entrega',
                          style: AppText.labelLg.copyWith(
                            color: sinConexion ? AppColors.outline : AppColors.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            BarraNavegacion(
              indice: _indice,
              onTap: (i) => setState(() => _indice = i),
            ),
          ],
        ),
      ),
    );
  }
}
