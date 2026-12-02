import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Icono de Material Symbols (la misma familia que usa el diseño de referencia).
class MsIcon extends StatelessWidget {
  const MsIcon(this.nombre, {super.key, this.size = 24, this.color, this.relleno = false});

  final String nombre;
  final double size;
  final Color? color;
  final bool relleno;

  @override
  Widget build(BuildContext context) => Text(
        nombre,
        softWrap: false,
        style: TextStyle(
          fontFamily: 'MaterialSymbolsOutlined',
          fontSize: size,
          height: 1,
          color: color ?? AppColors.onSurface,
          fontVariations: [ui.FontVariation('FILL', relleno ? 1 : 0)],
        ),
      );
}

/// Botón tipo píldora de 48 px mínimo. Sin `onPressed` se muestra deshabilitado en gris.
class BotonPrincipal extends StatelessWidget {
  const BotonPrincipal({
    super.key,
    required this.texto,
    required this.onPressed,
    this.icono,
    this.fondo,
    this.colorTexto,
    this.estilo,
    this.ancho = true,
  });

  final String texto;
  final VoidCallback? onPressed;
  final String? icono;
  final Color? fondo;
  final Color? colorTexto;
  final TextStyle? estilo;
  final bool ancho;

  @override
  Widget build(BuildContext context) {
    final activo = onPressed != null;
    final bg = fondo ?? (activo ? AppColors.primaryContainer : AppColors.surfaceContainerHigh);
    final fg = colorTexto ?? (activo ? AppColors.onPrimaryContainer : AppColors.outline);
    final boton = Material(
      color: bg,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              mainAxisSize: ancho ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icono != null) ...[MsIcon(icono!, size: 20, color: fg), const SizedBox(width: 8)],
                Text(texto, style: (estilo ?? AppText.labelLg).copyWith(color: fg)),
              ],
            ),
          ),
        ),
      ),
    );
    return ancho ? SizedBox(width: double.infinity, child: boton) : boton;
  }
}

/// Etiqueta de etapa con su color (fondo suave y texto del color de la etapa).
class EtapaBadge extends StatelessWidget {
  const EtapaBadge(this.etapa, {super.key, this.grande = false});

  final EtapaLote etapa;
  final bool grande;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: grande ? 16 : 12, vertical: grande ? 6 : 4),
        decoration: BoxDecoration(color: AppColors.stageBg(etapa), borderRadius: BorderRadius.circular(999)),
        child: Text(
          etapa.etiqueta,
          style: (grande ? AppText.labelLg : AppText.labelSm).copyWith(color: AppColors.stageFg(etapa)),
        ),
      );
}

/// Aviso de color cálido (sin conexión o datos desactualizados).
class BannerAviso extends StatelessWidget {
  const BannerAviso({super.key, required this.icono, required this.texto});

  final String icono;
  final String texto;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: AppColors.warningContainer, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            MsIcon(icono, size: 20, color: AppColors.onWarningContainer),
            const SizedBox(width: 10),
            Expanded(child: Text(texto, style: AppText.labelMd.copyWith(color: AppColors.onWarningContainer))),
          ],
        ),
      );
}

/// Encabezado de las pestañas principales (título grande y acciones a la derecha).
class EncabezadoTab extends StatelessWidget {
  const EncabezadoTab({super.key, required this.titulo, this.acciones = const []});

  final String titulo;
  final List<Widget> acciones;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
        ),
        child: Row(
          children: [
            Expanded(child: Text(titulo, style: AppText.headlineLg)),
            ...acciones,
          ],
        ),
      );
}

/// Encabezado de las pantallas secundarias (flecha de regreso y título).
class EncabezadoSubpagina extends StatelessWidget {
  const EncabezadoSubpagina({super.key, required this.titulo});

  final Widget titulo;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Volver',
              onPressed: () => Navigator.maybePop(context),
              icon: const MsIcon('arrow_back'),
            ),
            const SizedBox(width: 8),
            Expanded(child: titulo),
          ],
        ),
      );
}

/// Barra inferior con las tres pestañas: Lotes, Cuenta y Precios.
class BarraNavegacion extends StatelessWidget {
  const BarraNavegacion({super.key, required this.indice, required this.onTap});

  final int indice;
  final ValueChanged<int> onTap;

  static const _items = [
    ('inventory_2', 'Lotes'),
    ('account_balance_wallet', 'Cuenta'),
    ('sell', 'Precios'),
  ];

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          border: Border(top: BorderSide(color: AppColors.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: InkWell(
                      onTap: () => onTap(i),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 48),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MsIcon(
                              _items[i].$1,
                              color: i == indice ? AppColors.primaryContainer : AppColors.onSurfaceVariant,
                              relleno: i == indice,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _items[i].$2,
                              style: AppText.labelSm.copyWith(
                                color: i == indice ? AppColors.primaryContainer : AppColors.onSurfaceVariant,
                                fontWeight: i == indice ? FontWeight.w600 : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}

/// Decoración común de los campos de texto.
InputDecoration decoracionCampo({String? sugerencia, Widget? prefijo, Widget? sufijo, String? error}) => InputDecoration(
      errorText: error,
      hintText: sugerencia,
      hintStyle: AppText.bodyLg.copyWith(color: AppColors.outline),
      prefixIcon: prefijo,
      suffixIcon: sufijo,
      filled: true,
      fillColor: AppColors.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.outlineVariant)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.outlineVariant)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.primary, width: 1.5)),
    );

/// Diálogo de confirmación con dos botones.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  required String textoAfirmar,
}) async {
  final respuesta = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(titulo, style: AppText.headlineSm),
      content: Text(mensaje, style: AppText.bodyLg.copyWith(color: AppColors.onSurfaceVariant)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(textoAfirmar),
        ),
      ],
    ),
  );
  return respuesta ?? false;
}

/// Pulsa la opacidad: usado en las tarjetas de carga (skeleton).
class Pulso extends StatefulWidget {
  const Pulso({super.key, required this.child});

  final Widget child;

  @override
  State<Pulso> createState() => _PulsoState();
}

class _PulsoState extends State<Pulso> with SingleTickerProviderStateMixin {
  late final AnimationController _controlador = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: Tween<double>(begin: 0.45, end: 1).animate(_controlador),
        child: widget.child,
      );
}

/// Ícono de estado vacío: círculo con ícono, texto y acción.
class EstadoVacio extends StatelessWidget {
  const EstadoVacio({super.key, required this.icono, required this.texto, this.accion});

  final String icono;
  final String texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: AppColors.secondaryContainer, shape: BoxShape.circle),
              child: Center(child: MsIcon(icono, size: 32, color: AppColors.onSecondaryContainer)),
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Text(texto, style: AppText.bodyLg, textAlign: TextAlign.center),
            ),
            if (accion != null) ...[const SizedBox(height: 16), accion!],
          ],
        ),
      );
}

/// Etiqueta de campo encima de un control de formulario.
class CampoEtiquetado extends StatelessWidget {
  const CampoEtiquetado({super.key, required this.etiqueta, required this.child});

  final String etiqueta;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiqueta, style: AppText.labelLg),
          const SizedBox(height: 6),
          child,
        ],
      );
}

/// Tarjeta blanca con borde y sombra suave del sistema de diseño.
class TarjetaBlanca extends StatelessWidget {
  const TarjetaBlanca({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radio = 16});

  final Widget child;
  final EdgeInsets padding;
  final double radio;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(radio),
          border: Border.all(color: AppColors.outlineVariant),
          boxShadow: AppColors.sombraTarjeta,
        ),
        child: child,
      );
}

/// Fecha y hora para el aviso "última actualización".
String horaDeActualizacion(DateTime? cuando) => hora(cuando ?? DateTime.now());

/// Aviso que se cierra con la X. Si el estado cambia, el aviso vuelve a aparecer
/// porque se crea de nuevo.
class BannerAvisoCerrable extends StatefulWidget {
  const BannerAvisoCerrable({super.key, required this.icono, required this.texto});

  final String icono;
  final String texto;

  @override
  State<BannerAvisoCerrable> createState() => _BannerAvisoCerrableState();
}

class _BannerAvisoCerrableState extends State<BannerAvisoCerrable> {
  bool _cerrado = false;

  @override
  Widget build(BuildContext context) {
    if (_cerrado) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 4, top: 4, bottom: 4),
      decoration: BoxDecoration(color: AppColors.warningContainer, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          MsIcon(widget.icono, size: 20, color: AppColors.onWarningContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(widget.texto, style: AppText.labelMd.copyWith(color: AppColors.onWarningContainer)),
          ),
          IconButton(
            tooltip: 'Cerrar',
            onPressed: () => setState(() => _cerrado = true),
            icon: MsIcon('close', size: 18, color: AppColors.onWarningContainer),
          ),
        ],
      ),
    );
  }
}
