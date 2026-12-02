import 'package:flutter/material.dart';

import '../core/format.dart';
import '../domain/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'widgets/common.dart';

/// Detalle de un pago recibido: qué cubre, de qué productos y lotes. Solo lectura.
class PagoDetalleView extends StatelessWidget {
  const PagoDetalleView({super.key, required this.pago});

  final Pago pago;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              EncabezadoSubpagina(titulo: Text('Detalle del pago', style: AppText.headlineMd)),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    TarjetaBlanca(
                      child: Column(
                        children: [
                          Text('Monto pagado', style: AppText.bodyMd),
                          const SizedBox(height: 4),
                          Text(moneda(pago.monto),
                              style: AppText.displayMobile.copyWith(color: AppColors.primaryContainer)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TarjetaBlanca(
                      child: Column(
                        children: [
                          _Fila(etiqueta: 'Referencia', valor: pago.referencia, mono: true),
                          const Divider(height: 24),
                          _Fila(etiqueta: 'Fecha', valor: fechaCorta(pago.fecha)),
                          const Divider(height: 24),
                          _Fila(etiqueta: 'Hora', valor: hora(pago.fecha)),
                          const Divider(height: 24),
                          _Fila(
                            etiqueta: 'Concepto',
                            valor: pago.concepto.isEmpty ? 'Sin concepto registrado' : pago.concepto,
                          ),
                          const Divider(height: 24),
                          _Fila(
                            etiqueta: 'Productos',
                            valor: pago.productos.isEmpty ? 'Sin productos' : pago.productos.join(', '),
                          ),
                          if (pago.lotes.isNotEmpty) ...[
                            const Divider(height: 24),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Lotes incluidos', style: AppText.bodyMd),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final codigo in pago.lotes)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceContainerLow,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(codigo, style: AppText.monoMd),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Este pago lo registró el centro de acopio. Desde la app no se puede modificar.',
                      style: AppText.bodyMd,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _Fila extends StatelessWidget {
  const _Fila({required this.etiqueta, required this.valor, this.mono = false});

  final String etiqueta;
  final String valor;
  final bool mono;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiqueta, style: AppText.bodyMd),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              valor,
              textAlign: TextAlign.end,
              style: mono ? AppText.monoMd : AppText.titleMd,
            ),
          ),
        ],
      );
}
