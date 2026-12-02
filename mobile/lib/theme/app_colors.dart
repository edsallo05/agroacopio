import 'package:flutter/material.dart';

import '../domain/models.dart';

/// Paleta del sistema de diseño (claro y oscuro).
/// `oscuro` lo fija main.dart antes de construir la interfaz.
abstract final class AppColors {
  static bool oscuro = false;

  static Color _c(Color claro, Color dark) => oscuro ? dark : claro;

  static Color get primary => _c(const Color(0xFF005F3E), const Color(0xFF6FD3A4));
  static Color get primaryContainer => _c(const Color(0xFF0E7A52), const Color(0xFF1F7A55));
  static Color get onPrimary => _c(const Color(0xFFFFFFFF), const Color(0xFF0F1A15));
  static Color get onPrimaryContainer => const Color(0xFFFFFFFF);

  static Color get secondaryContainer => _c(const Color(0xFFE8F5EF), const Color(0xFF1E3B2F));
  static Color get onSecondaryContainer => _c(const Color(0xFF005F3E), const Color(0xFFC8F2DD));

  static Color get surface => _c(const Color(0xFFF6FBF5), const Color(0xFF0F1512));
  static Color get surfaceContainerLowest => _c(const Color(0xFFFFFFFF), const Color(0xFF17201C));
  static Color get surfaceContainerLow => _c(const Color(0xFFF0F5EF), const Color(0xFF1C2722));
  static Color get surfaceContainerHigh => _c(const Color(0xFFE5E9E4), const Color(0xFF2A3731));
  static Color get surfaceContainerHighest => _c(const Color(0xFFDFE4DE), const Color(0xFF34423B));
  static Color get onSurface => _c(const Color(0xFF181D19), const Color(0xFFE3EBE6));
  static Color get onSurfaceVariant => _c(const Color(0xFF4B554E), const Color(0xFFB7C4BC));
  static Color get outline => _c(const Color(0xFF6E7A72), const Color(0xFF8A9790));
  static Color get outlineVariant => _c(const Color(0xFFDCE4DE), const Color(0xFF36443D));

  static Color get error => _c(const Color(0xFFDC2626), const Color(0xFFFF6B6B));
  static Color get onError => _c(const Color(0xFFFFFFFF), const Color(0xFF2A0A0A));
  static Color get errorContainer => _c(const Color(0xFFFEF2F2), const Color(0xFF4A1717));
  static Color get onErrorContainer => _c(const Color(0xFF991B1B), const Color(0xFFFFD6D6));

  static Color get warningContainer => _c(const Color(0xFFFEF3C7), const Color(0xFF4A3A10));
  static Color get onWarningContainer => _c(const Color(0xFF78350F), const Color(0xFFFDE9A9));

  /// Color de texto e icono de cada etapa del lote.
  static Color stageFg(EtapaLote e) {
    if (oscuro) {
      return switch (e) {
        EtapaLote.anunciado => const Color(0xFF93C5FD),
        EtapaLote.recibido => const Color(0xFF5EEAD4),
        EtapaLote.enControl => const Color(0xFFFCD34D),
        EtapaLote.aceptado => const Color(0xFF6FD3A4),
        EtapaLote.rechazado => const Color(0xFFFCA5A5),
        EtapaLote.cancelado => const Color(0xFFCBD5E1),
      };
    }
    return switch (e) {
      EtapaLote.anunciado => const Color(0xFF1D4ED8),
      EtapaLote.recibido => const Color(0xFF0F766E),
      EtapaLote.enControl => const Color(0xFFB45309),
      EtapaLote.aceptado => const Color(0xFF0E7A52),
      EtapaLote.rechazado => const Color(0xFFB91C1C),
      EtapaLote.cancelado => const Color(0xFF64748B),
    };
  }

  /// Fondo suave de cada etapa (chips, etiquetas).
  static Color stageBg(EtapaLote e) {
    if (oscuro) {
      return switch (e) {
        EtapaLote.anunciado => const Color(0xFF1E3A5F),
        EtapaLote.recibido => const Color(0xFF143B37),
        EtapaLote.enControl => const Color(0xFF4A3A10),
        EtapaLote.aceptado => const Color(0xFF1E3B2F),
        EtapaLote.rechazado => const Color(0xFF4A1717),
        EtapaLote.cancelado => const Color(0xFF293341),
      };
    }
    return switch (e) {
      EtapaLote.anunciado => const Color(0xFFEFF6FF),
      EtapaLote.recibido => const Color(0xFFF0FDFA),
      EtapaLote.enControl => const Color(0xFFFFFBEB),
      EtapaLote.aceptado => const Color(0xFFE8F5EF),
      EtapaLote.rechazado => const Color(0xFFFEF2F2),
      EtapaLote.cancelado => const Color(0xFFF1F5F9),
    };
  }

  static List<BoxShadow> get sombraTarjeta => [
        BoxShadow(
          color: oscuro ? const Color(0x66000000) : const Color(0x0D005F3E),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ];
}
