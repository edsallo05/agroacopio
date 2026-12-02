# AgroAcopio Productores (Flutter, Android)

App móvil de los productores del centro de acopio. Se conecta a PocketBase en la red local.

## Versiones usadas

- Flutter: `3.33` o superior (anotar la versión exacta con `flutter --version` antes de entregar)
- Dart: `3.4` o superior
- PocketBase: anotar la versión exacta con `./pocketbase --version` (el backend se documenta en `../backend/README.md`)
- Application id: `com.agroacopio.productores`

## Estructura

```
lib/
  config/        URL por defecto del servidor y tiempo de espera
  core/          formatos (fechas, kilos, moneda en español)
  domain/        modelos puros (Lot, Evento, Producto, Pago, SessionState)
  data/          capa de datos
    local/       Drift: sesión y caché del último dato conocido
    repositories/ acceso a PocketBase con respaldo offline
    mappers.dart  registros de PocketBase -> modelos
    providers.dart Riverpod: cliente, repositorios, conexión
  viewmodels/    lógica de cada pantalla (Notifier / FutureProvider)
  views/         pantallas (solo presentación)
    widgets/     componentes del diseño (botones, badges, banners, barra)
  theme/         colores y tipografía del diseño de Stitch
```

Patrón: MVVM. Las vistas leen estado de los ViewModels y llaman sus métodos. Ninguna vista habla con PocketBase directamente.

## Cómo levantarlo desde cero

1. Instalar Flutter y el SDK de Android, y aceptar las licencias con `flutter doctor --android-licenses`.
2. Descargar las fuentes y colocarlas en `assets/fonts/` (ver lista abajo).
3. Instalar dependencias:
   ```bash
   flutter pub get
   ```
4. Generar el código de Drift:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
5. Configurar el Android (ver sección siguiente).
6. Arrancar el servidor en la laptop (ver `backend/README.md`) y ejecutar la app:
   ```bash
   flutter run
   ```

### Fuentes que hay que colocar en `assets/fonts/`

Descargar desde Google Fonts y copiar con estos nombres exactos:

| Archivo | Familia en Flutter |
|---|---|
| PlusJakartaSans-Regular.ttf, -Medium.ttf, -SemiBold.ttf, -Bold.ttf | PlusJakartaSans |
| Rubik-Regular.ttf, -Medium.ttf, -SemiBold.ttf | Rubik |
| FiraCode-Medium.ttf | FiraCode |
| MaterialSymbolsOutlined.ttf | MaterialSymbolsOutlined (iconos) |

Las fuentes van dentro del APK. Así la app no necesita internet para mostrarse.

## Configuración de Android (obligatoria)

En `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>  <!-- solo si se usa la cámara -->

<application
    android:label="AgroAcopio"
    android:usesCleartextTraffic="true"
    ...>
```

- `INTERNET` debe estar en el manifest principal. El manifest de debug lo agrega solo, y el APK release no hace peticiones sin él.
- `usesCleartextTraffic="true"` permite HTTP en la red local. Es una decisión consciente y se explica en la limitación de seguridad del proyecto.

En `android/app/build.gradle` (o `build.gradle.kts`) fijar el id:

```gradle
defaultConfig {
    applicationId "com.agroacopio.productores"
}
```

## Generar el APK release

```bash
flutter build apk --release
```

El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`. Se instala en el teléfono copiándolo o con `adb install`.

## Cambiar la IP del servidor

No hace falta recompilar. En la app: **Configuración → URL del servidor**, por ejemplo `http://192.168.1.25:8090`. La URL por defecto está en `lib/config/app_config.dart`.

## Modo sin conexión

- Drift guarda la sesión y el último dato de lotes, eventos, productos y pagos.
- Si una consulta no responde en 6 segundos, la app muestra la caché con el aviso "Datos posiblemente desactualizados · última actualización HH:mm".
- Las acciones que requieren servidor (anunciar, cancelar) se deshabilitan sin conexión.

## Cambios en vivo

`LotsViewModel` se suscribe a la colección `lotes` del productor con el SDK de Dart. Cuando el centro cambia una etapa, la lista y el detalle se actualizan sin refrescar.

## Contrato con PocketBase

La app espera estas colecciones y campos (nombres en snake_case):

| Colección | Campos que lee la app |
|---|---|
| `productores` | `codigo` (texto, único) |
| `productos` | `nombre`, `precio_kg`, `vida_util_dias` |
| `lotes` | `codigo`, `productor` (relación), `producto` (relación), `estado`, `cantidad_estimada_kg`, `fecha_prevista`, `fecha_recepcion`, `peso_bruto`, `peso_recipiente`, `calidad`, `precio_kg`, `motivo_rechazo`, `fotos` (archivo múltiple) |
| `eventos` | `lote` (relación), `de_estado`, `a_estado`, `fecha` |
| `pagos` | `productor` (relación), `monto`, `referencia`, `fecha` |

Valores de `estado`: `anunciado`, `recibido`, `en_control`, `aceptado`, `rechazado`, `cancelado`.

## Limitación de seguridad

No hay autenticación. El código de productor es solo una barrera mínima de comodidad: quien conozca la dirección del servidor y el código de otro productor puede ver sus datos. Para cerrarlo hacen falta autenticación real con usuarios y roles en PocketBase, y reglas de acceso por colección.
