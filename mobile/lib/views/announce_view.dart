import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../core/format.dart';
import '../data/providers.dart';
import '../domain/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../viewmodels/announce_viewmodel.dart';
import '../viewmodels/prices_viewmodel.dart';
import 'widgets/common.dart';

void abrirAnunciarEntrega(BuildContext context) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AnnounceView()));

/// Pantalla 3: formulario para anunciar una entrega.
class AnnounceView extends ConsumerStatefulWidget {
  const AnnounceView({super.key});

  @override
  ConsumerState<AnnounceView> createState() => _AnnounceViewState();
}

class _AnnounceViewState extends ConsumerState<AnnounceView> {
  final _cantidad = TextEditingController();
  final _picker = ImagePicker();

  @override
  void dispose() {
    _cantidad.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final inicio = DateTime(hoy.year, hoy.month, hoy.day);
    final actual = ref.read(announceProvider).fecha ?? inicio.add(const Duration(days: 1));
    final elegida = await showDatePicker(
      context: context,
      initialDate: actual,
      firstDate: inicio,
      lastDate: inicio.add(const Duration(days: 365)),
    );
    if (elegida != null) ref.read(announceProvider.notifier).setFecha(elegida);
  }

  Future<void> _agregarFotos() async {
    final restantes = maximoFotos - ref.read(announceProvider).fotos.length;
    if (restantes <= 0) return;
    final elegidas = await _picker.pickMultiImage(limit: restantes);
    ref.read(announceProvider.notifier).agregarFotos(elegidas.map((f) => f.path).toList());
  }

  Future<void> _enviar() async {
    final codigo = await ref.read(announceProvider.notifier).enviar();
    if (!mounted) return;
    if (codigo == null) {
      final error = ref.read(announceProvider).error;
      if (error == null) return; // errores de campo: ya se muestran en el formulario
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    await showDialog<void>(
      context: context,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.4),
      builder: (_) => _DialogoConfirmacion(codigo: codigo),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(announceProvider);
    final vm = ref.read(announceProvider.notifier);
    final productos = ref.watch(productosProvider).valueOrNull?.data ?? [];
    final sinConexion = !ref.watch(conexionProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            EncabezadoSubpagina(titulo: Text('Anunciar entrega', style: AppText.headlineMd)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CampoEtiquetado(
                      etiqueta: 'Producto',
                      child: _SelectorProducto(productos: productos, seleccionado: estado.productoId, error: estado.errores['producto'], onChanged: vm.setProducto),
                    ),
                    const SizedBox(height: 16),
                    CampoEtiquetado(
                      etiqueta: 'Cantidad estimada (kg)',
                      child: TextField(
                        controller: _cantidad,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                        style: AppText.bodyLg,
                        decoration: decoracionCampo(sugerencia: '350', error: estado.errores['cantidad']),
                        onChanged: vm.setCantidad,
                      ),
                    ),
                    const SizedBox(height: 16),
                    CampoEtiquetado(
                      etiqueta: 'Fecha esperada de llegada',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: _elegirFecha,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.outlineVariant),
                          ),
                          child: Row(
                            children: [
                              MsIcon('calendar_today', size: 20, color: AppColors.primaryContainer),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  estado.fecha == null ? 'Selecciona una fecha' : fechaCorta(estado.fecha!),
                                  style: AppText.bodyLg,
                                ),
                              ),
                              MsIcon('expand_more', size: 20, color: AppColors.outline),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (estado.errores['fecha'] != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(estado.errores['fecha']!, style: AppText.bodyMd.copyWith(color: AppColors.error)),
                      ),
                    const SizedBox(height: 16),
                    CampoEtiquetado(
                      etiqueta: 'Fotos (hasta $maximoFotos)',
                      child: GridView.count(
                        crossAxisCount: 3,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        children: [
                          for (var i = 0; i < estado.fotos.length; i++)
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(File(estado.fotos[i]), fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                                ),
                                Positioned(
                                  top: -4,
                                  right: -4,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => vm.quitarFoto(i),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(color: AppColors.onSurface.withValues(alpha: 0.7), shape: BoxShape.circle),
                                        child: Center(child: MsIcon('close', size: 16, color: AppColors.surface)),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          if (estado.fotos.length < maximoFotos)
                            InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: _agregarFotos,
                              child: DottedBorder(
                                color: AppColors.outlineVariant,
                                strokeWidth: 2,
                                dashPattern: const [6, 4],
                                borderType: BorderType.RRect,
                                radius: const Radius.circular(12),
                                child: Container(
                                  color: AppColors.surfaceContainerLow,
                                  child: Center(child: MsIcon('add', size: 28, color: AppColors.primaryContainer)),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (estado.error != null) ...[
                      const SizedBox(height: 12),
                      Text(estado.error!, style: AppText.bodyMd.copyWith(color: AppColors.error)),
                    ],
                    const SizedBox(height: 24),
                    BotonPrincipal(
                      texto: 'Enviar anuncio',
                      onPressed: (sinConexion || estado.enviando) ? null : _enviar,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Diálogo que confirma el anuncio y muestra el código del lote.
class _DialogoConfirmacion extends StatelessWidget {
  const _DialogoConfirmacion({required this.codigo});

  final String codigo;

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: AppColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: AppColors.secondaryContainer, shape: BoxShape.circle),
                child: Center(
                  child: MsIcon('check_circle', size: 32, relleno: true, color: AppColors.onSecondaryContainer),
                ),
              ),
              const SizedBox(height: 16),
              Text('Entrega anunciada', style: AppText.headlineSm, textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  style: AppText.bodyLg.copyWith(color: AppColors.onSurfaceVariant),
                  children: [
                    const TextSpan(text: 'Entrega anunciada. Código de lote: '),
                    TextSpan(
                      text: codigo,
                      style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              BotonPrincipal(texto: 'Aceptar', onPressed: () => Navigator.pop(context)),
            ],
          ),
        ),
      );
}

/// Campo de producto: al tocarlo abre una lista desde abajo, con el seleccionado marcado.
class _SelectorProducto extends StatelessWidget {
  const _SelectorProducto({required this.productos, required this.seleccionado, required this.onChanged, this.error});

  final List<Producto> productos;
  final String? seleccionado;
  final ValueChanged<String?> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    Producto? actual;
    for (final p in productos) {
      if (p.id == seleccionado) actual = p;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            final elegido = await showModalBottomSheet<String>(
              context: context,
              showDragHandle: true,
              backgroundColor: AppColors.surfaceContainerLowest,
              builder: (ctx) => SafeArea(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    for (final p in productos)
                      ListTile(
                        title: Text(p.nombre, style: AppText.titleMd),
                        trailing: p.id == seleccionado ? MsIcon('check', color: AppColors.primaryContainer) : null,
                        onTap: () => Navigator.pop(ctx, p.id),
                      ),
                  ],
                ),
              ),
            );
            if (elegido != null) onChanged(elegido);
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: error != null ? AppColors.error : AppColors.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    actual?.nombre ?? 'Selecciona un producto',
                    style: actual == null ? AppText.bodyLg.copyWith(color: AppColors.outline) : AppText.bodyLg,
                  ),
                ),
                MsIcon('expand_more', size: 20, color: AppColors.outline),
              ],
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(error!, style: AppText.bodyMd.copyWith(color: AppColors.error)),
          ),
      ],
    );
  }
}
