import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../domain/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../viewmodels/prices_viewmodel.dart';
import 'settings_view.dart';
import 'widgets/common.dart';

/// Factor que paga cada calidad: A 100 %, B 70 %, C 40 % (ver enunciado).
const _factores = [('A', 1.0), ('B', 0.7), ('C', 0.4)];

const _anchoColumna = 72.0;

/// Pantalla 6: precios por kilo de cada producto en las calidades A, B y C.
class PricesView extends ConsumerWidget {
  const PricesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productos = ref.watch(productosProvider);
    return Column(
      children: [
        EncabezadoTab(
          titulo: 'Precios vigentes',
          acciones: [
            IconButton(
              tooltip: 'Configuración',
              onPressed: () => abrirConfiguracion(context),
              icon: const MsIcon('settings'),
            ),
          ],
        ),
        Expanded(
          child: productos.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Center(child: Text('No se pudieron cargar los precios.')),
            data: (f) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (f.desactualizado) ...[
                  BannerAvisoCerrable(
                    icono: 'schedule',
                    texto: 'Datos posiblemente desactualizados · última actualización ${horaDeActualizacion(f.actualizadoEn)}',
                  ),
                  const SizedBox(height: 16),
                ],
                TarjetaBlanca(
                  padding: EdgeInsets.zero,
                  child: ExpansionTile(
                    leading: MsIcon('info', color: AppColors.primaryContainer),
                    title: Text('¿Qué son las calidades A, B y C?', style: AppText.labelLg),
                    shape: const Border(),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'A, B y C son las calidades que el centro asigna a cada entrega al clasificarla. '
                        'A es la mejor y se paga el 100 % del precio; B se paga el 70 %; C, el 40 %. '
                        'Todos los precios son por kilogramo.',
                        style: AppText.bodyMd,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TarjetaBlanca(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      const _Cabecera(),
                      for (final p in f.data) ...[
                        const Divider(height: 1),
                        _FilaPrecio(producto: p),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Encabezado de la tabla: unidad y factor de cada calidad.
class _Cabecera extends StatelessWidget {
  const _Cabecera();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Expanded(child: Text('Precio por kg', style: AppText.labelSm.copyWith(color: AppColors.onSurfaceVariant))),
            for (final (calidad, factor) in _factores)
              SizedBox(
                width: _anchoColumna,
                child: Column(
                  children: [
                    Text(calidad, style: AppText.titleMd),
                    Text('${(factor * 100).round()} %', style: AppText.labelSm.copyWith(color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
          ],
        ),
      );
}

/// Una fila: producto y su precio por kilo en cada calidad.
class _FilaPrecio extends StatelessWidget {
  const _FilaPrecio({required this.producto});

  final Producto producto;

  @override
  Widget build(BuildContext context) {
    final (icono, colorFg, colorBg) = _estiloDe(producto.nombre);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: colorBg, borderRadius: BorderRadius.circular(10)),
            child: Center(child: MsIcon(icono, size: 18, color: colorFg)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(producto.nombre, style: AppText.labelLg)),
          for (final (_, factor) in _factores)
            SizedBox(
              width: _anchoColumna,
              child: Text(
                moneda(producto.precioKg * factor),
                textAlign: TextAlign.center,
                style: AppText.bodyLg.copyWith(color: AppColors.primaryContainer, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }

  /// Ícono y colores de cada producto, como en el diseño de referencia.
  static (String, Color, Color) _estiloDe(String nombre) => switch (nombre.toLowerCase()) {
        'tomate' => ('nutrition', AppColors.stageFg(EtapaLote.rechazado), AppColors.stageBg(EtapaLote.rechazado)),
        'plátano' || 'platano' => ('eco', AppColors.stageFg(EtapaLote.enControl), AppColors.stageBg(EtapaLote.enControl)),
        'yuca' => ('grass', AppColors.stageFg(EtapaLote.recibido), AppColors.stageBg(EtapaLote.recibido)),
        'mango' => ('spa', AppColors.stageFg(EtapaLote.anunciado), AppColors.stageBg(EtapaLote.anunciado)),
        _ => ('psychiatry', AppColors.stageFg(EtapaLote.aceptado), AppColors.stageBg(EtapaLote.aceptado)),
      };
}
