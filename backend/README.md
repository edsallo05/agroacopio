# AgroAcopio: backend (PocketBase)

Servidor central. Guarda los datos y hace cumplir las reglas del centro. No tiene autenticación (ver la limitación al final).

## Versión

- PocketBase: anotar la versión exacta con `./pocketbase --version` (versión usada en desarrollo: **pendiente de confirmar**).

## Cómo levantarlo desde cero

1. Descargar el binario de PocketBase para Windows o Linux desde https://pocketbase.io/docs/ y colocarlo en `backend/` (en Windows, `pocketbase.exe`).
2. Desde la carpeta `backend/`, arrancar escuchando en la red local:
   ```bash
   ./pocketbase serve --http=0.0.0.0:8090
   ```
   En Windows: `pocketbase.exe serve --http=0.0.0.0:8090`.
3. Al arrancar por primera vez, PocketBase crea `pb_data/`, aplica las migraciones de `pb_migrations/` (esquema y datos de prueba) y carga los hooks de `pb_hooks/`. El log debe mostrar las migraciones aplicadas sin errores.
4. Comprobar que responde desde la laptop: `http://127.0.0.1:8090/api/health`. Desde el teléfono (misma Wi-Fi): `http://IP_DE_LA_LAPTOP:8090/api/health`.

El panel de administración de PocketBase está en `http://127.0.0.1:8090/_/`. Pide crear un superusuario la primera vez. No se usa en el flujo del centro, pero sirve para revisar los datos.

## Estructura

```
backend/
  pb_migrations/   esquema de colecciones y datos de prueba (se aplican solos)
  pb_hooks/        reglas de negocio en JavaScript (se ejecutan en el servidor)
  tests/           pruebas automáticas de las garantías
  pb_data/         base de datos y archivos (se versiona con datos de prueba cargados)
```

## Colecciones

| Colección | Qué guarda | Quién escribe |
|---|---|---|
| `productores` | código (PRD-0001...), nombre, teléfono (8 dígitos, único) | API (código lo genera el servidor) |
| `productos` | nombre, precio por kilo vigente, vida útil en días | API |
| `puntos_venta` | nombre | API |
| `lotes` | código (LOT-0001...), productor, producto, etapa, pesaje, calidad, precio copiado, motivo, fotos | API con validación en hooks |
| `eventos` | historial de cambios de etapa con fecha | **Solo el servidor** |
| `pagos` | productor, monto, referencia (PAG-0001...), fecha | **Solo** `POST /api/agroacopio/pagos` |
| `despachos` | lote de origen, punto de venta, kilos, fecha | **Solo** `POST /api/agroacopio/despachos` |

Peso neto, valor de un lote, existencias, vencimiento y saldo **no se guardan**: se calculan en los hooks al validar.

## Cómo se cumple cada garantía del enunciado

1. **Orden del proceso.** `pb_hooks/reglas.pb.js`, función de actualización de `lotes`: solo se aceptan las transiciones de la tabla (anunciado→recibido/cancelado, recibido→en_control, en_control→aceptado/rechazado). Aceptado, rechazado y cancelado no cambian más.
2. **Historial.** La colección `eventos` tiene reglas de crear, editar y borrar en `null`. El servidor escribe el evento después de cada cambio de etapa, con la fecha del servidor.
3. **Existencias.** `POST /api/agroacopio/despachos` valida dentro de una transacción que la cantidad no supere el neto menos los despachos previos.
4. **Primero vence, primero sale.** Mismo endpoint: rechaza un lote vencido y rechaza si otro lote del mismo producto con existencias vence antes.
5. **Pagos.** `POST /api/agroacopio/pagos` valida el monto contra el saldo en una transacción. Los pagos no se editan ni se borran.
6. **Valores congelados.** Peso bruto y recipiente se fijan al pasar a recibido; calidad y precio al pasar a aceptado. Cualquier cambio posterior se rechaza.
7. **Códigos.** `codigo` de productor y de lote los genera el servidor. El cliente no puede fijarlos ni cambiarlos.
8. **Coherencia.** Todas las apps leen de la misma base de datos del servidor.

Las reglas del centro también están aplicadas: un lote nace en anunciado, la cantidad es mayor que cero, la fecha prevista no es anterior a hoy, el teléfono tiene 8 dígitos y es único, y no se borra un productor, producto o punto de venta con registros asociados.

## Endpoints propios

- `POST /api/agroacopio/pagos` con `{"productor": "<id>", "monto": 120.5}`. Devuelve la referencia del pago y el saldo restante.
- `POST /api/agroacopio/despachos` con `{"lote": "<id>", "punto_venta": "<id>", "cantidad_kg": 80}`. Devuelve las existencias restantes.

Ambos responden 400 con un mensaje claro cuando la regla no se cumple.

## Probar las reglas

Con el servidor corriendo, desde `backend/`:

```bash
node --test tests/
```

Requiere Node 18 o superior. Las pruebas crean lotes, pagos y despachos de prueba. Para repetirlas desde cero: detener el servidor, borrar `pb_data/`, arrancarlo otra vez y volver a correr las pruebas.

## Datos de prueba

- 5 productos con vidas útiles de 3, 5, 10, 15 y 30 días.
- 6 productores (PRD-0001 a PRD-0006). PRD-0006 no tiene lotes.
- 3 puntos de venta.
- 12 lotes: uno por cada etapa, los tres tipos de calidad, un aceptado vencido (LOT-0008), dos tomates aceptados con vencimientos distintos (LOT-0006 y LOT-0007), un lote con despachos parciales (LOT-0006 a dos puntos de venta, LOT-0009 a uno).
- Pagos: PRD-0001 con saldo cero, PRD-0003, PRD-0004 y PRD-0005 con saldo pendiente.

Las fechas se calculan desde el momento en que se aplica la migración, así que los datos no se vencen con el tiempo mientras no se borre `pb_data/`.

## Subir `pb_data/` al repositorio

Después de arrancar el servidor, correr las pruebas y dejar los datos de prueba limpios (borrar `pb_data/` y arrancar de nuevo), ya puedes versionar `pb_data/`. Así la máquina de la defensa arranca con los datos cargados sin depender de las migraciones.

## Limitación de seguridad

No hay autenticación. El servidor no puede distinguir si una petición viene del panel o de la app. Quien conozca la dirección del servidor y el código de otro productor puede ver sus datos, y una petición hecha a mano puede avanzar un lote como si fuera el personal. El código de productor es solo una barrera mínima de comodidad.

Para cerrarlo harían falta:
- Autenticación real: colección de usuarios del personal y del productor, con contraseña o código de acceso.
- Roles: el personal puede cambiar etapas, registrar pagos y despachos; el productor solo puede anunciar, cancelar sus anuncios y leer sus datos.
- Reglas de acceso por colección usando `@request.auth`, en lugar de reglas públicas.

## Estado de verificación

Este código se escribió sin poder ejecutar PocketBase en el entorno de desarrollo. La sintaxis de los archivos JavaScript fue revisada, pero el comportamiento real (nombres de métodos del API de hooks, transacciones y respuestas) debe confirmarse la primera vez que se arranque el servidor y se corran las pruebas. Si alguna prueba falla, el mensaje indica qué regla no se cumplió.
