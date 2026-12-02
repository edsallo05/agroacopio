# AgroAcopio

Plataforma de gestión de un centro de acopio agropecuario. Es la prueba final de **Programación para Dispositivos Móviles** y **Programación Web** (Ingeniería Informática, 3.er año), confeccionada por el Ing. Roilán Rodríguez Castillo. Fecha de entrega: 2 de diciembre de 2026.

Tiene tres piezas que comparten los mismos datos a través de un servidor central:

1. **Servidor (PocketBase)**, en `backend/`: guarda la información y hace cumplir las reglas del centro.
2. **Panel web (React)**, en `web/`: **no se desarrolla en esta entrega**. Ver la aclaración de abajo.
3. **App Android (Flutter)**, en `mobile/`: la usan los productores para anunciar entregas, seguir sus lotes y consultar su cuenta.

> **Aclaración sobre la parte web.** La asignatura de Programación Web está convalidada, así que el panel de administración en React no forma parte de este trabajo. La carpeta `web/` existe porque el enunciado pide un repositorio con las tres carpetas (`backend/`, `web/` y `mobile/`), y solo contiene su README y su `.gitignore`. El personal del centro usa, en esta entrega, el panel de administración de PocketBase y los endpoints que describe `backend/README.md`.

---

## Estructura del repositorio

```
agroacopio/
├── .gitignore              # general del repositorio
├── README.md               # este archivo
├── backend/                # servidor PocketBase
│   ├── .gitignore
│   ├── README.md           # detalle del servidor, reglas de negocio y pruebas
│   ├── pb_migrations/      # esquema de colecciones y datos de prueba
│   ├── pb_hooks/           # reglas de negocio (JavaScript)
│   ├── pb_data/            # base de datos con los datos de prueba (se versiona)
│   └── tests/              # pruebas automáticas de las reglas
├── mobile/                 # app Android en Flutter
│   ├── .gitignore
│   ├── README.md           # detalle de la app, Android y APK
│   ├── pubspec.yaml
│   ├── assets/             # icono y fuentes
│   ├── lib/                # código Dart (MVVM con Riverpod y Drift)
│   └── android/            # configuración Android (manifest, Gradle)
└── web/                    # no se desarrolla en esta entrega (convalidada)
    ├── .gitignore
    └── README.md
```

## Requisitos

| Herramienta             | Versión       | Notas                              |
| ----------------------- | ------------- | ---------------------------------- |
| Windows 10/11 (o Linux) | —             | Probado en Windows                 |
| PocketBase              | `0.41.1`      | Descargar el binario oficial       |
| Flutter                 | `3.47.5 `     |                                    |
| Node.js                 | 18 o superior | Solo para las pruebas del servidor |
|aplication id            |`com.agroacopio.agroacopio_productores`             |                                    |
---

## Cómo levantar el proyecto desde cero

Los pasos van en orden: primero el servidor, después la app. Los comandos son de PowerShell.

### Paso 1. Obtener el repositorio

```powershell
git clone https://github.com/edsallo05/agroacopio.git
cd agroacopio
```

### Paso 2. Servidor (PocketBase)

1. Descarga `pocketbase_windows_amd64.zip` desde https://pocketbase.io/docs/ y extrae `pocketbase.exe`.
2. Colócalo dentro de `backend\`, junto a `pb_hooks\` y `pb_migrations\`.
3. Arranca el servidor escuchando en la red local:
   ```powershell
   cd backend
   .\pocketbase.exe serve --http=0.0.0.0:8090
   ```
4. La primera vez se crea `pb_data\` (si no existe) y se aplican las migraciones: el esquema de colecciones y los datos de prueba. En el log no debe aparecer ningún error de migración.
5. Comprueba que responde. En el navegador de la laptop, abre:
   ```
   http://127.0.0.1:8090/api/health
   ```
   Debe mostrar un JSON con `"code": 200`.
6. **Opcional, para el panel de administración de PocketBase:** crea un superusuario en otra ventana de PowerShell (con el servidor encendido):
   ```powershell
   .\pocketbase.exe superuser upsert admin@local.test CONTRASEÑA
   ```
   Después entra a `http://127.0.0.1:8090/_/`.
7. **Opcional, pruebas de las reglas** (requiere Node 18 o superior y el servidor encendido):
   ```powershell
   node --test tests/
   ```
   Las pruebas crean lotes, pagos y despachos, así que cambian los saldos. Para volver a los datos originales: detén el servidor, borra `pb_data\` y vuelve a arrancarlo.

> **Importante:** las migraciones solo se aplican cuando se crea la base. Si cambias un archivo de `pb_migrations\`, hay que borrar `pb_data\` y arrancar de nuevo. Los cambios en `pb_hooks\` se aplican solo con reiniciar el servidor.

### Paso 3. Panel web

**No aplica en esta entrega.** La parte web está convalidada. El personal usa el panel de administración de PocketBase (`http://127.0.0.1:8090/_/`) y los endpoints de `backend/README.md`. Por eso no hay nada que levantar en `web/`.

### Paso 4. App Android (Flutter)

1. Comprueba la versión y las dependencias:

   ```powershell
   cd ..\mobile
   flutter --version
   flutter pub get
   ```

2. **Código de Drift.** Genera el archivo `app_database.g.dart`:

   ```powershell
   dart run build_runner build --delete-conflicting-outputs
   ```

   La base SQLite no se crea aquí: la app la crea en el teléfono la primera vez que se abre.

3. **Configuración Android.** Revisa estos dos puntos:
   - **Id de la aplicación:** `com.agroacopio.productores`. Está en `android\app\build.gradle.kts` (o `build.gradle`), en `applicationId` y en `namespace`.
   - **Manifest:** en `android\app\src\main\AndroidManifest.xml`, fuera de `<application>`, el permiso de Internet:
     ```xml
     <uses-permission android:name="android.permission.INTERNET"/>
     ```
     Y dentro de `<application>`, permitir HTTP en la red local:
     ```xml
     <application
         android:label="Agroacopio"
         android:usesCleartextTraffic="true"
         ...>
     ```
   - Si la carpeta `android\` no existe, créala con:
     ```powershell
     flutter create --platforms=android --project-name agroacopio_productores --org com.agroacopio .
     ```
     Este comando no modifica `lib\` ni `pubspec.yaml`. Después vuelve a revisar el id de la aplicación.

4. **Ejecutar en depuración** (emulador o teléfono con depuración USB):

   ```powershell
   flutter run
   ```

   Los errores de pantalla aparecen en la app, en recuadros rojos. Para reiniciar la app sin recompilar, pulsa `R` en la terminal.

5. **Generar el APK release:**
   ```powershell
   flutter build apk --release
   ```
   El archivo queda en `mobile\build\app\outputs\flutter-apk\app-release.apk`. Para instalarlo en el teléfono, cópialo y ábrelo, o con el teléfono conectado: `flutter install --release`.

### Paso 6. Conectar el teléfono y el servidor

El teléfono y la laptop tienen que verse en la misma red local. No se necesita internet.

**Opción A: red Wi-Fi común.** Conecta ambos a la misma red. En la laptop, ejecuta `ipconfig` y anota la IPv4 del adaptador Wi-Fi (por ejemplo `192.168.1.101`).

**Opción B: hotspot del teléfono.** Activa el punto de acceso Wi-Fi en el teléfono y conecta la laptop a él. Después ejecuta `ipconfig` en la laptop y anota la IPv4 del adaptador Wi-Fi. Es la opción que se probó para la defensa.

**Opción C: hotspot de la laptop** (Windows, Zona Wi-Fi móvil). El teléfono se conecta a esa red. La IP de la laptop suele ser `192.168.137.1`.

En **todas las opciones**:

- Windows puede marcar la red como pública y bloquear el puerto 8090. Márcala como **privada**, o acepta el aviso del firewall la primera vez.
- Desde el navegador del teléfono, abre `http://IP_DE_LA_LAPTOP:8090/api/health`. Debe mostrar `"code": 200`. Si no responde, el problema es de red o de firewall, no de la app.
- En la app, en la pantalla de ingreso, toca el icono de engranaje y escribe `http://IP_DE_LA_LAPTOP:8090`. En el emulador de Android, la URL es `http://10.0.2.2:8090`.

### Paso 7. Entrar y revisar

1. En la app, ingresa con el código **`PRD-0003`** (productor Luis Herrera, con lotes de prueba).
2. Revisa las pestañas: **Lotes** (filtros, anunciar, cancelar un anuncio en estado _anunciado_), **Cuenta** (saldo, pagos y su detalle) y **Precios** (precio base por kilo y precios por calidad A, B y C).
3. En **Configuración**, verifica que aparezca el estado **Online** y la tarjeta de perfil.
4. Para comprobar el modo sin conexión: apaga el servidor (`Ctrl+C`). En unos segundos aparece el aviso de sin conexión y la app muestra los datos guardados. Vuelve a encenderlo y todo se recarga solo.

---

## Datos de prueba

| Código       | Productor        | Situación                                                     |
| ------------ | ---------------- | ------------------------------------------------------------- |
| PRD-0001     | Juan Pérez       | Lotes aceptados y uno recibido, saldo cero                    |
| PRD-0002     | María Gómez      | Lote aceptado vencido, lote anunciado, lote cancelado         |
| **PRD-0003** | **Luis Herrera** | Lote anunciado, lote aceptado con despachos y saldo pendiente |
| PRD-0004     | Ana Torres       | Lote en control, lote aceptado con pago parcial               |
| PRD-0005     | Pedro Castillo   | Lote rechazado, lote aceptado                                 |
| PRD-0006     | Rosa Medina      | Sin lotes (para probar el alta)                               |

Hay 5 productos (Tomate, Plátano, Yuca, Mango y Calabaza), 3 puntos de venta y 12 lotes que cubren las seis etapas y las tres calidades. Los detalles están en `backend/README.md`.

---

## Decisiones de diseño

- **Patrón MVVM** en la app, con **Riverpod** para el estado y **Drift** para la sesión y la caché del último dato conocido. El SDK oficial `pocketbase` de Dart consulta el servidor, y los cambios de etapa llegan en vivo por tiempo real.
- **Las reglas viven en el servidor**, no en la app: transiciones de etapa, valores congelados, historial, códigos, existencias, FIFO, vencimientos y saldos. Así se cumplen aunque alguien llame a la API directamente.
- **Los valores calculados no se guardan**: el peso neto, el valor de un lote, las existencias, el vencimiento y el saldo se calculan siempre desde los datos base.
- **Pagos**: el saldo se controla por productor, como pide el enunciado. Además, un pago se asocia a un solo lote como máximo, y nunca supera lo pendiente de ese lote. Los pagos se crean solo por el endpoint, para que se apliquen las validaciones.
- **HTTP en la red local**: el servidor corre en la laptop y la app se conecta por la red del centro. Es una decisión consciente de la evaluación y se explica en la limitación de seguridad.
- **Modo oscuro**: sigue el tema del teléfono por defecto, y se puede fijar en Configuración.

---

## Limitación de seguridad

**No hay autenticación.** Como pide el enunciado, no existen usuarios, contraseñas ni roles en ninguna de las piezas. Quien abre el panel es personal del centro por definición, y el productor se identifica con su código.

Riesgos que esto implica:

- **Cualquiera que conozca la dirección del servidor y el código de un productor puede ver sus lotes, pagos y saldo.**
- **Una petición hecha a mano puede avanzar un lote como si fuera el personal**: pesarlo, aceptarlo, rechazarlo o registrar despachos y pagos. Las reglas de negocio se cumplen, pero no quién las ejecuta.
- **El código de productor es comodidad, no seguridad**: es corto y predecible (PRD-0000).
- **El tráfico es HTTP sin cifrar**: en una red compartida, alguien puede leer los datos que viajan.
- **El panel de administración de PocketBase** (con un superusuario) salta todas las reglas. No debe quedar accesible fuera de la laptop.

Para cerrarlo haría falta:

1. Autenticación real: cuentas del personal y de los productores, con contraseña o un código verificado.
2. Roles: el personal registra pesajes, decisiones y pagos; el productor solo anuncia, cancela sus anuncios y consulta sus datos.
3. Reglas de acceso por colección usando la identidad de quien hace la petición, en lugar de reglas públicas.
4. HTTPS, para que los datos no viajen sin cifrar.
5. Restringir el acceso al panel de administración y a la red del servidor.

---
