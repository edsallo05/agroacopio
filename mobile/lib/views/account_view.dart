import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../domain/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../viewmodels/account_viewmodel.dart';
import 'pago_detail_view.dart';
import 'settings_view.dart';
import 'widgets/common.dart';

/// Pantalla 5: resumen de la cuenta y pagos recibidos.
class AccountView extends ConsumerWidget {
  const AccountView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cuenta = ref.watch(accountProvider);
    return Column(
      children: [
        EncabezadoTab(
          titulo: 'Mi cuenta',
          acciones: [
            IconButton(
              tooltip: 'Configuración',
              onPressed: () => abrirConfiguracion(context),
              icon: const MsIcon('settings'),
            ),
          ],
        ),
        Expanded(
          child: cuenta.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Center(child: Text('No se pudo cargar tu cuenta.')),
            data: (datos) => datos == null
                ? const SizedBox.shrink()
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (datos.desactualizado) ...[
                        BannerAvisoCerrable(
                          icono: 'schedule',
                          texto: 'Datos posiblemente desactualizados · última actualización ${horaDeActualizacion(datos.actualizadoEn)}',
                        ),
                        const SizedBox(height: 16),
                      ],
                      _SaldoPendiente(saldo: datos.resumen.saldo),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _TotalCard(
                              etiqueta: 'Total acreditado',
                              valor: moneda(datos.resumen.acreditado),
                              colorValor: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _TotalCard(
                              etiqueta: 'Total pagado',
                              valor: moneda(datos.resumen.pagado),
                              colorValor: AppColors.primaryContainer,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _BarraPagado(acreditado: datos.resumen.acreditado, pagado: datos.resumen.pagado),
                      const SizedBox(height: 24),
                      Text('Pagos recibidos', style: AppText.titleMd),
                      const SizedBox(height: 8),
                      _ListaPagos(pagos: datos.pagos),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

/// Tarjeta destacada en degradado con el saldo pendiente.
class _SaldoPendiente extends StatelessWidget {
  const _SaldoPendiente({required this.saldo});

  final double saldo;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryContainer],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.12), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Saldo pendiente', style: AppText.labelLg.copyWith(color: AppColors.onPrimary.withValues(alpha: 0.9))),
                MsIcon('account_balance_wallet', size: 22, color: AppColors.onPrimary.withValues(alpha: 0.9)),
              ],
            ),
            const SizedBox(height: 6),
            Text(moneda(saldo), style: AppText.displayMobile.copyWith(color: AppColors.onPrimary)),
          ],
        ),
      );
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.etiqueta, required this.valor, required this.colorValor});

  final String etiqueta;
  final String valor;
  final Color colorValor;

  @override
  Widget build(BuildContext context) => TarjetaBlanca(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(etiqueta, style: AppText.bodyMd),
            const SizedBox(height: 4),
            Text(valor, style: AppText.headlineSm.copyWith(color: colorValor)),
          ],
        ),
      );
}

/// Lista de pagos. Cada fila abre el detalle del pago.
class _ListaPagos extends StatelessWidget {
  const _ListaPagos({required this.pagos});

  final List<Pago> pagos;

  @override
  Widget build(BuildContext context) {
    if (pagos.isEmpty) {
      return TarjetaBlanca(
        child: Text('Aún no tienes pagos registrados.', style: AppText.bodyMd, textAlign: TextAlign.center),
      );
    }
    return TarjetaBlanca(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < pagos.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PagoDetalleView(pago: pagos[i])),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(color: AppColors.secondaryContainer, shape: BoxShape.circle),
                            child: Center(
                              child: MsIcon('payments', size: 20, color: AppColors.onSecondaryContainer),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(pagos[i].referencia, style: AppText.monoMd),
                                Text(fechaCorta(pagos[i].fecha), style: AppText.bodyMd),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(moneda(pagos[i].monto), style: AppText.titleMd.copyWith(color: AppColors.primaryContainer)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Barra que se llena con lo pagado frente a lo acreditado (100 % = todo pagado).
class _BarraPagado extends StatelessWidget {
  const _BarraPagado({required this.acreditado, required this.pagado});

  final double acreditado;
  final double pagado;

  @override
  Widget build(BuildContext context) {
    final fraccion = acreditado <= 0 ? 0.0 : (pagado / acreditado).clamp(0.0, 1.0);
    final porcentaje = (fraccion * 100).round();
    return TarjetaBlanca(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Pagado', style: AppText.titleMd),
              Text('$porcentaje %', style: AppText.titleMd.copyWith(color: AppColors.primaryContainer)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 12,
              color: AppColors.surfaceContainerHigh,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: fraccion,
                child: Container(color: AppColors.primaryContainer),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('${moneda(pagado)} de ${moneda(acreditado)} acreditados', style: AppText.bodyMd),
        ],
      ),
    );
  }
}

