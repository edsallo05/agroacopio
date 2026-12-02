import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Estilos de texto del sistema de diseño (Plus Jakarta Sans, Rubik y Fira Code).
/// Son getters porque el color depende del tema claro u oscuro.
abstract final class AppText {
  static TextStyle get displayMobile => TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 28, fontWeight: FontWeight.w700, height: 34 / 28, letterSpacing: -0.25, color: AppColors.onSurface);
  static TextStyle get headlineLg => TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 24, fontWeight: FontWeight.w700, height: 30 / 24, letterSpacing: -0.25, color: AppColors.onSurface);
  static TextStyle get headlineMd => TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 20, fontWeight: FontWeight.w700, height: 26 / 20, letterSpacing: -0.15, color: AppColors.onSurface);
  static TextStyle get headlineSm => TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 18, fontWeight: FontWeight.w600, height: 24 / 18, color: AppColors.onSurface);
  static TextStyle get titleMd => TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 16, fontWeight: FontWeight.w600, height: 22 / 16, color: AppColors.onSurface);
  static TextStyle get bodyLg => TextStyle(fontFamily: 'Rubik', fontSize: 16, fontWeight: FontWeight.w400, height: 24 / 16, color: AppColors.onSurface);
  static TextStyle get bodyMd => TextStyle(fontFamily: 'Rubik', fontSize: 14, fontWeight: FontWeight.w400, height: 20 / 14, color: AppColors.onSurfaceVariant);
  static TextStyle get labelLg => TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 14, fontWeight: FontWeight.w600, height: 20 / 14, letterSpacing: 0.1, color: AppColors.onSurface);
  static TextStyle get labelMd => TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13, fontWeight: FontWeight.w600, height: 18 / 13, letterSpacing: 0.1, color: AppColors.onSurface);
  static TextStyle get labelSm => TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 12, fontWeight: FontWeight.w500, height: 16 / 12, letterSpacing: 0.2, color: AppColors.onSurface);
  static TextStyle get monoMd => TextStyle(fontFamily: 'FiraCode', fontSize: 14, fontWeight: FontWeight.w500, height: 20 / 14, color: AppColors.onSurface);
}

abstract final class AppTheme {
  static ThemeData construir(bool oscuro) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme(
          brightness: oscuro ? Brightness.dark : Brightness.light,
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          secondary: AppColors.primaryContainer,
          onSecondary: AppColors.onPrimaryContainer,
          error: AppColors.error,
          onError: AppColors.onError,
          surface: AppColors.surface,
          onSurface: AppColors.onSurface,
          primaryContainer: AppColors.primaryContainer,
          onPrimaryContainer: AppColors.onPrimaryContainer,
          secondaryContainer: AppColors.secondaryContainer,
          onSecondaryContainer: AppColors.onSecondaryContainer,
          errorContainer: AppColors.errorContainer,
          onErrorContainer: AppColors.onErrorContainer,
          outline: AppColors.outline,
          outlineVariant: AppColors.outlineVariant,
        ),
        scaffoldBackgroundColor: AppColors.surface,
        dividerColor: AppColors.outlineVariant,
      );
}
