import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../data/providers.dart';
import '../domain/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../viewmodels/lots_viewmodel.dart';
import 'announce_view.dart';
import 'lot_detail_view.dart';
import 'settings_view.dart';
import 'widgets/common.dart';

/// Pantalla 2: "Mis lotes", con filtros por etapa, tarjetas y cancelación.
class LotsView extends ConsumerWidget {
  const LotsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(lotsProvider);
    final vm = ref.read(lotsProvider.notifier);
    final sinConexion = !ref.watch(conexionProvider);
    final visibles = estado.visibles;

    return Column(
      children: [
        EncabezadoTab(
          titulo: 'Mis lotes',
          acciones: [
            IconButton(
              tooltip: 'Configuración',
              onPressed: () => abrirConfiguracion(context),
              icon: const MsIcon('settings'),
            ),
          ],
        ),
        
        Expanded(
          child: RefreshIndicator(
            onRefresh: vm.cargar,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                _FiltrosEtapa(seleccionado: estado.filtro, onSeleccion: vm.filtrar),
                const SizedBox(height: 16),
                if (estado.cargando && estado.lotes.isEmpty)
                  for (var i = 0; i < 3; i++) ...[
                    const Pulso(child: _TarjetaEsqueleto()),
                    const SizedBox(height: 12),
                  ]
                else if (estado.error != null && estado.lotes.isEmpty)
                  Center(child: Text(estado.error!, style: AppText.bodyMd))
                else if (estado.lotes.isEmpty)
                  EstadoVacio(
                    icono: 'inventory_2',
                    texto: 'Aún no tienes lotes. Anuncia tu primera entrega.',
                    accion: BotonPrincipal(
                      texto: 'Anunciar entrega',
                      icono: 'add',
                      ancho: false,
                      onPressed: sinConexion ? null : () => abrirAnunciarEntrega(context),
                    ),
                  )
                else if (visibles.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Text('No hay lotes en esta etapa.', style: AppText.bodyMd, textAlign: TextAlign.center),
                  )
                else
                  for (final lote in visibles) ...[
                    _TarjetaLote(
                      lote: lote,
                      sinConexion: sinConexion,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => LotDetailView(loteId: lote.id)),
                      ),
                      onCancelar: () => _cancelar(context, ref, lote),
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _cancelar(BuildContext context, WidgetRef ref, Lot lote) async {
    final ok = await confirmar(
      context,
      titulo: '¿Cancelar anuncio?',
      mensaje: 'El lote ${lote.codigo} se cancelará. Esta acción no se puede deshacer.',
      textoAfirmar: 'Sí, cancelar',
    );
    if (!ok || !context.mounted) return;
    try {
      await ref.read(lotsProvider.notifier).cancelar(lote);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo cancelar. Revisa tu conexión.')),
      );
    }
  }
}

/// Fila horizontal de filtros por etapa: se desliza para ver los últimos.
class _FiltrosEtapa extends StatelessWidget {
  const _FiltrosEtapa({required this.seleccionado, required this.onSeleccion});

  final EtapaLote? seleccionado;
  final ValueChanged<EtapaLote?> onSeleccion;

  @override
  Widget build(BuildContext context) {
    final opciones = <EtapaLote?>[null, ...EtapaLote.values];
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: opciones.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final etapa = opciones[i];
          return Center(
            child: _ChipEtapa(
              etiqueta: etapa?.etiqueta ?? 'Todos',
              activo: etapa == seleccionado,
              onTap: () => onSeleccion(etapa),
            ),
          );
        },
      ),
    );
  }
}

class _ChipEtapa extends StatelessWidget {
  const _ChipEtapa({required this.etiqueta, required this.activo, required this.onTap});

  final String etiqueta;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: activo ? AppColors.primaryContainer : AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: activo ? AppColors.primaryContainer : AppColors.outlineVariant),
          ),
          child: Text(
            etiqueta,
            style: AppText.labelMd.copyWith(
              color: activo ? AppColors.onPrimaryContainer : AppColors.onSurfaceVariant,
            ),
          ),
        ),
      );
}

/// Tarjeta de un lote. Toda la tarjeta es tocable; "Cancelar" solo aparece en anunciado.
class _TarjetaLote extends StatelessWidget {
  const _TarjetaLote({
    required this.lote,
    required this.sinConexion,
    required this.onTap,
    required this.onCancelar,
  });

  final Lot lote;
  final bool sinConexion;
  final VoidCallback onTap;
  final VoidCallback onCancelar;

  @override
  Widget build(BuildContext context) {
    final anunciado = lote.etapa == EtapaLote.anunciado;
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), boxShadow: AppColors.sombraTarjeta),
      child: Material(
        color: AppColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.outlineVariant),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(lote.codigo, style: AppText.monoMd.copyWith(color: AppColors.onSurfaceVariant)),
                          Text(lote.productoNombre, style: AppText.titleMd),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    EtapaBadge(lote.etapa),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(lote.pesoNeto != null ? 'Neto ${kilos(lote.pesoNeto!)} · est. ${kilos(lote.cantidadEstimadaKg)}' : 'Est. ${kilos(lote.cantidadEstimadaKg)}',
                        style: AppText.bodyMd.copyWith(color: AppColors.onSurface, fontWeight: FontWeight.w500)),
                    Text(fechaCorta(lote.fechaRecepcion ?? lote.fechaPrevista), style: AppText.bodyMd),
                  ],
                ),
                if (anunciado) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: BotonPrincipal(
                      texto: 'Cancelar',
                      ancho: false,
                      estilo: AppText.labelMd,
                      fondo: sinConexion ? AppColors.surfaceContainerHigh : AppColors.errorContainer,
                      colorTexto: sinConexion ? AppColors.outline : AppColors.onErrorContainer,
                      onPressed: sinConexion ? null : onCancelar,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta de carga (skeleton) con las mismas medidas que una tarjeta real.
class _TarjetaSkeletonBloque extends StatelessWidget {
  const _TarjetaSkeletonBloque({required this.ancho, required this.alto, this.color});

  final double ancho;
  final double alto;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        width: ancho,
        height: alto,
        decoration: BoxDecoration(color: color ?? AppColors.surfaceContainerHigh, borderRadius: BorderRadius.circular(4)),
      );
}

class _TarjetaEsqueleto extends StatelessWidget {
  const _TarjetaEsqueleto();

  @override
  Widget build(BuildContext context) => TarjetaBlanca(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const _TarjetaSkeletonBloque(ancho: 80, alto: 16),
                  const SizedBox(height: 8),
                  _TarjetaSkeletonBloque(ancho: 112, alto: 20, color: AppColors.surfaceContainerHighest),
                ]),
                const _TarjetaSkeletonBloque(ancho: 96, alto: 28),
              ],
            ),
            const SizedBox(height: 12),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _TarjetaSkeletonBloque(ancho: 64, alto: 16),
                _TarjetaSkeletonBloque(ancho: 96, alto: 16),
              ],
            ),
          ],
        ),
      );
}
