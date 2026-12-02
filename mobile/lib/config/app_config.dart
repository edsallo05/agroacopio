/// Valores de configuración de la app.
abstract final class AppConfig {
  /// Dirección por defecto del servidor en la red local (ver `ipconfig` en la laptop).
  /// El productor puede cambiarla en Configuración sin recompilar el APK.
  static const defaultServerUrl = 'http://192.168.1.25:8090';

  /// Tiempo máximo de espera antes de considerar que no hay conexión.
  static const timeout = Duration(seconds: 3);
}
