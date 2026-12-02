import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../data/providers.dart';
import '../domain/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../viewmodels/lot_detail_viewmodel.dart';
import '../viewmodels/lots_viewmodel.dart';
import 'widgets/common.dart';

/// Pantalla 4: detalle de un lote con su línea de tiempo, clasificación y fotos.
class LotDetailView extends ConsumerWidget {
  const LotDetailView({super.key, required this.loteId});

  final String loteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lote = lotePorId(ref.watch(lotsProvider).lotes, loteId);
    final eventos = ref.watch(eventosProvider(loteId));
    final sinConexion = !ref.watch(conexionProvider);

    if (lote == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(children: [
            EncabezadoSubpagina(titulo: Text('Lote', style: AppText.headlineMd)),
            const Expanded(child: Center(child: Text('Este lote ya no está disponible.'))),
          ]),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            EncabezadoSubpagina(
              titulo: Text(lote.codigo, style: AppText.monoMd.copyWith(fontWeight: FontWeight.w700, fontSize: 20)),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _ResumenLote(lote: lote),
                  const SizedBox(height: 16),
                  if (eventos.valueOrNull?.desactualizado ?? false) ...[
                    BannerAvisoCerrable(
                      icono: 'schedule',
                      texto: 'Datos posiblemente desactualizados · última actualización ${horaDeActualizacion(eventos.valueOrNull?.actualizadoEn)}',
                    ),
                    const SizedBox(height: 16),
                  ],
                  _LineaDeTiempo(lote: lote, eventos: eventos.valueOrNull?.data ?? []),
                  const SizedBox(height: 16),
                  if (lote.etapa == EtapaLote.rechazado)
                    _AvisoRechazo(motivo: lote.motivoRechazo ?? 'Sin motivo registrado')
                  else if (lote.calidad != null)
                    _Clasificacion(lote: lote),
                  if (lote.fotos.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _Fotos(urls: lote.fotos),
                  ],
                  if (lote.etapa == EtapaLote.anunciado) ...[
                    const SizedBox(height: 24),
                    BotonPrincipal(
                      texto: 'Cancelar anuncio',
                      fondo: sinConexion ? AppColors.surfaceContainerHigh : AppColors.error,
                      colorTexto: sinConexion ? AppColors.outline : AppColors.onError,
                      onPressed: sinConexion ? null : () => _cancelar(context, ref, lote),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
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
      if (context.mounted) Navigator.pop(context);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo cancelar. Revisa tu conexión.')),
      );
    }
  }
}

/// Producto, kilos estimados, fecha y etiqueta de etapa destacada.
class _ResumenLote extends StatelessWidget {
  const _ResumenLote({required this.lote});

  final Lot lote;

  @override
  Widget build(BuildContext context) => TarjetaBlanca(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lote.productoNombre, style: AppText.headlineSm),
                  const SizedBox(height: 2),
                  Text(
                    lote.pesoNeto != null ? 'Peso neto ${kilos(lote.pesoNeto!)} · estimado ${kilos(lote.cantidadEstimadaKg)}' : 'Estimado ${kilos(lote.cantidadEstimadaKg)} · ${fechaCorta(lote.fechaPrevista)}',
                    style: AppText.bodyMd,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            EtapaBadge(lote.etapa, grande: true),
          ],
        ),
      );
}

const _terminales = {EtapaLote.aceptado, EtapaLote.rechazado, EtapaLote.cancelado};

/// Un punto por etapa, con la fecha en que el lote llegó a ella.
/// Se ignoran los repetidos y cualquier evento posterior a una etapa final.
List<Evento> _pasosLimpios(List<Evento> eventos) {
  final pasos = <Evento>[];
  for (final e in eventos) {
    if (pasos.any((p) => p.aEstado == e.aEstado)) continue;
    pasos.add(e);
    if (_terminales.contains(e.aEstado)) break;
  }
  return pasos;
}

/// Pasos del lote con fecha y hora. El último paso es el actual.
class _LineaDeTiempo extends StatelessWidget {
  const _LineaDeTiempo({required this.lote, required this.eventos});

  final Lot lote;
  final List<Evento> eventos;

  @override
  Widget build(BuildContext context) {
    final pasos = eventos.isEmpty
        ? [Evento(aEstado: lote.etapa, fecha: lote.fechaRecepcion ?? lote.fechaPrevista)]
        : _pasosLimpios(eventos);
    return TarjetaBlanca(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Línea de tiempo', style: AppText.titleMd),
          const SizedBox(height: 12),
          for (var i = 0; i < pasos.length; i++)
            _PasoLinea(
              evento: pasos[i],
              esActual: i == pasos.length - 1,
              esUltimo: i == pasos.length - 1,
            ),
        ],
      ),
    );
  }
}

class _PasoLinea extends StatelessWidget {
  const _PasoLinea({required this.evento, required this.esActual, required this.esUltimo});

  final Evento evento;
  final bool esActual;
  final bool esUltimo;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.stageFg(evento.aEstado);
    final punto = esActual ? 16.0 : 14.0;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 16,
            child: Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  width: punto,
                  height: punto,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: esActual ? [BoxShadow(color: AppColors.stageBg(evento.aEstado), spreadRadius: 4)] : null,
                  ),
                ),
                if (!esUltimo)
                  Expanded(child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 4), color: AppColors.outlineVariant)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: esUltimo ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    esActual ? '${evento.aEstado.etiqueta} (actual)' : evento.aEstado.etiqueta,
                    style: AppText.labelLg.copyWith(color: esActual ? color : AppColors.onSurface),
                  ),
                  Text(fechaHora(evento.fecha), style: AppText.bodyMd.copyWith(fontFeatures: [const ui.FontFeature.tabularFigures()])),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Peso neto, calidad, precio por kilo y valor. Solo cuando el lote ya fue clasificado.
class _Clasificacion extends StatelessWidget {
  const _Clasificacion({required this.lote});

  final Lot lote;

  @override
  Widget build(BuildContext context) => TarjetaBlanca(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Clasificación', style: AppText.titleMd),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.2,
              children: [
                _Dato(etiqueta: 'Peso neto', valor: kilos(lote.pesoNeto ?? 0)),
                _Dato(etiqueta: 'Calidad', valor: lote.calidad ?? '-', colorValor: AppColors.primaryContainer),
                _Dato(etiqueta: 'Precio por kilo', valor: precioKg(lote.precioKg ?? 0)),
                _Dato(
                  etiqueta: 'Valor',
                  valor: moneda(lote.valor ?? 0),
                  fondo: AppColors.secondaryContainer,
                  colorEtiqueta: AppColors.onSecondaryContainer,
                ),
              ],
            ),
          ],
        ),
      );
}

class _Dato extends StatelessWidget {
  const _Dato({
    required this.etiqueta,
    required this.valor,
    this.fondo,
    this.colorEtiqueta,
    this.colorValor,
  });

  final String etiqueta;
  final String valor;
  final Color? fondo;
  final Color? colorEtiqueta;
  final Color? colorValor;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: fondo ?? AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(etiqueta, style: AppText.bodyMd.copyWith(color: colorEtiqueta ?? AppColors.onSurfaceVariant)),
            Text(valor, style: AppText.headlineSm.copyWith(color: colorValor ?? AppColors.onSurface)),
          ],
        ),
      );
}

/// Variante de lote rechazado: aviso con el motivo en lugar de la clasificación.
class _AvisoRechazo extends StatelessWidget {
  const _AvisoRechazo({required this.motivo});

  final String motivo;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.errorContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MsIcon('error', relleno: true, color: AppColors.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Lote rechazado', style: AppText.titleMd.copyWith(color: AppColors.onErrorContainer)),
                  const SizedBox(height: 4),
                  Text('Motivo del rechazo: $motivo', style: AppText.bodyLg.copyWith(color: AppColors.onErrorContainer)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _Fotos extends StatelessWidget {
  const _Fotos({required this.urls});

  final List<String> urls;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fotos', style: AppText.titleMd),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              for (final url in urls)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => ColoredBox(
                      color: AppColors.surfaceContainerLow,
                      child: Center(child: MsIcon('image', color: AppColors.outline)),
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
}
