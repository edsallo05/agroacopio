// Pruebas de las garantías del servidor. Requiere PocketBase corriendo con datos de prueba.
//   PB_URL=http://127.0.0.1:8090 node --test tests/
// Crea lotes, pagos y despachos de prueba: para repetir la prueba, detén el servidor,
// borra pb_data/ y vuelve a arrancarlo (las migraciones recargan los datos).
import { test } from "node:test";
import assert from "node:assert/strict";

const BASE = process.env.PB_URL ?? "http://127.0.0.1:8090";

async function api(method, path, body) {
  const r = await fetch(BASE + path, {
    method,
    headers: { "Content-Type": "application/json" },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  let data = null;
  try { data = await r.json(); } catch { /* sin cuerpo */ }
  return { status: r.status, data };
}

const listar = async (coleccion, filtro) =>
  (await api("GET", `/api/collections/${coleccion}/records?perPage=500&filter=${encodeURIComponent(filtro)}`)).data.items;
const unico = async (coleccion, filtro) => (await listar(coleccion, filtro))[0];
const hoy = () => new Date(Date.now() + 86400000).toISOString(); // mañana
const ayer = () => new Date(Date.now() - 2 * 86400000).toISOString();
const avanzar = (loteId, body) => api("PATCH", `/api/collections/lotes/records/${loteId}`, body);
const crearLote = (productorId, productoId, cantidad, fecha = hoy()) =>
  api("POST", "/api/collections/lotes/records", {
    productor: productorId, producto: productoId, cantidad_estimada_kg: cantidad, fecha_prevista: fecha,
  });
const eventosDe = async (loteId) =>
  (await listar("eventos", `lote="${loteId}"`)).sort((a, b) => a.created.localeCompare(b.created)).map((e) => e.a_estado);

// Productor sin lotes en los datos de prueba, usado para crear lotes nuevos.
const PRODUCTOR_LIBRE = "PRD-0006";
const tomate = () => unico("productos", 'nombre="Tomate"');

test("un lote nuevo nace en anunciado con código del servidor e ignora el estado enviado", async () => {
  const p = await unico("productores", `codigo="${PRODUCTOR_LIBRE}"`);
  const t = await tomate();
  const r = await api("POST", "/api/collections/lotes/records", {
    productor: p.id, producto: t.id, cantidad_estimada_kg: 100, fecha_prevista: hoy(),
    estado: "aceptado", codigo: "LOT-9999", calidad: "A", precio_kg: 99,
  });
  assert.equal(r.status, 200, JSON.stringify(r.data));
  assert.equal(r.data.estado, "anunciado");
  assert.match(r.data.codigo, /^LOT-\d{4}$/);
  assert.notEqual(r.data.codigo, "LOT-9999");
  assert.equal(r.data.calidad, "");
  assert.equal(r.data.precio_kg, 0);
  assert.deepEqual(await eventosDe(r.data.id), ["anunciado"]);
});

test("rechaza cantidad cero y fecha prevista anterior a hoy", async () => {
  const p = await unico("productores", `codigo="${PRODUCTOR_LIBRE}"`);
  const t = await tomate();
  assert.equal((await crearLote(p.id, t.id, 0)).status, 400);
  assert.equal((await crearLote(p.id, t.id, 10, ayer())).status, 400);
});

test("no permite saltarse etapas y el flujo completo fija la calidad y el precio", async () => {
  const p = await unico("productores", `codigo="${PRODUCTOR_LIBRE}"`);
  const t = await tomate();
  const lote = (await crearLote(p.id, t.id, 500)).data;

  assert.equal((await avanzar(lote.id, { estado: "aceptado" })).status, 400, "anunciado -> aceptado");
  assert.equal((await avanzar(lote.id, { estado: "en_control" })).status, 400, "anunciado -> en_control");

  const recibido = await avanzar(lote.id, { estado: "recibido", peso_bruto: 520, peso_recipiente: 20 });
  assert.equal(recibido.status, 200, JSON.stringify(recibido.data));
  assert.ok(recibido.data.fecha_recepcion, "la fecha de recepción la fija el servidor");

  assert.equal((await avanzar(lote.id, { estado: "en_control" })).status, 200);
  const aceptado = await avanzar(lote.id, { estado: "aceptado", calidad: "B" });
  assert.equal(aceptado.status, 200, JSON.stringify(aceptado.data));
  assert.equal(aceptado.data.precio_kg, 0.85, "precio copiado del producto");

  assert.equal((await avanzar(lote.id, { calidad: "A" })).status, 400, "calidad congelada");
  assert.equal((await avanzar(lote.id, { precio_kg: 9 })).status, 400, "precio congelado");
  assert.equal((await avanzar(lote.id, { estado: "cancelado" })).status, 400, "aceptado es final");
  assert.deepEqual(await eventosDe(lote.id), ["anunciado", "recibido", "en_control", "aceptado"]);
});

test("pesos: el recipiente no puede superar al bruto y el neto debe ser positivo", async () => {
  const p = await unico("productores", `codigo="${PRODUCTOR_LIBRE}"`);
  const t = await tomate();
  const lote = (await crearLote(p.id, t.id, 50)).data;
  assert.equal((await avanzar(lote.id, { estado: "recibido", peso_bruto: 10, peso_recipiente: 20 })).status, 400);
  assert.equal((await avanzar(lote.id, { estado: "recibido", peso_bruto: 10, peso_recipiente: 10 })).status, 400);
  assert.equal((await avanzar(lote.id, { estado: "recibido", peso_bruto: 0 })).status, 400);
});

test("rechazar exige motivo; cancelar solo se permite en anunciado", async () => {
  const p = await unico("productores", `codigo="${PRODUCTOR_LIBRE}"`);
  const t = await tomate();
  const aRechazar = (await crearLote(p.id, t.id, 80)).data;
  await avanzar(aRechazar.id, { estado: "recibido", peso_bruto: 90, peso_recipiente: 10 });
  await avanzar(aRechazar.id, { estado: "en_control" });
  assert.equal((await avanzar(aRechazar.id, { estado: "rechazado" })).status, 400, "sin motivo");
  const ok = await avanzar(aRechazar.id, { estado: "rechazado", motivo_rechazo: "producto con daño por humedad" });
  assert.equal(ok.status, 200, JSON.stringify(ok.data));

  const aCancelar = (await crearLote(p.id, t.id, 60)).data;
  assert.equal((await avanzar(aCancelar.id, { estado: "cancelado" })).status, 200);
  assert.equal((await avanzar(aRechazar.id, { estado: "cancelado" })).status, 400, "rechazado no se cancela");
});

test("el historial solo lo escribe el servidor: la API no crea ni edita eventos", async () => {
  const lote = await unico("lotes", 'codigo="LOT-0001"');
  const r = await api("POST", "/api/collections/eventos/records", { lote: lote.id, a_estado: "aceptado", fecha: hoy() });
  assert.ok(r.status >= 400, `crear evento debe fallar, dio ${r.status}`);
  const ev = (await listar("eventos", `lote="${lote.id}"`))[0];
  const u = await api("PATCH", `/api/collections/eventos/records/${ev.id}`, { a_estado: "aceptado" });
  assert.ok(u.status >= 400, "editar evento debe fallar");
  const d = await api("DELETE", `/api/collections/eventos/records/${ev.id}`);
  assert.ok(d.status >= 400, "borrar evento debe fallar");
});

test("los códigos de productor los genera el servidor y no se pueden cambiar", async () => {
  const p = await unico("productores", `codigo="${PRODUCTOR_LIBRE}"`);
  const r = await api("PATCH", `/api/collections/productores/records/${p.id}`, { codigo: "PRD-7777" });
  assert.equal(r.status, 400);
  const nuevo = await api("POST", "/api/collections/productores/records", {
    codigo: "PRD-0000", nombre: "Prueba", telefono: "89990001",
  });
  assert.equal(nuevo.status, 200, JSON.stringify(nuevo.data));
  assert.match(nuevo.data.codigo, /^PRD-\d{4}$/);
  assert.notEqual(nuevo.data.codigo, "PRD-0000");
  // Teléfono de 8 dígitos y único.
  assert.ok((await api("POST", "/api/collections/productores/records", { nombre: "X", telefono: "123" })).status >= 400);
  assert.ok((await api("POST", "/api/collections/productores/records", { nombre: "X", telefono: "89990001" })).status >= 400);
  // Un productor sin lotes ni pagos sí se puede borrar.
  assert.equal((await api("DELETE", `/api/collections/productores/records/${nuevo.data.id}`)).status, 204);
});

test("no se borra un productor con lotes ni pagos", async () => {
  const p = await unico("productores", 'codigo="PRD-0001"');
  assert.ok((await api("DELETE", `/api/collections/productores/records/${p.id}`)).status >= 400);
});

test("pagos: no superan el saldo y dos pagos simultáneos no lo superan juntos", async () => {
  // PRD-0004: lote aceptado de 300 kg de mango A a 0,92 = 276,00, con 100,00 pagados => saldo 176,00.
  const p = await unico("productores", 'codigo="PRD-0004"');
  const sobre = await api("POST", "/api/agroacopio/pagos", { productor: p.id, monto: 500 });
  assert.equal(sobre.status, 400, "un pago mayor al saldo debe fallar");

  const [a, b] = await Promise.all([
    api("POST", "/api/agroacopio/pagos", { productor: p.id, monto: 120 }),
    api("POST", "/api/agroacopio/pagos", { productor: p.id, monto: 120 }),
  ]);
  const exitos = [a, b].filter((r) => r.status === 200).length;
  assert.equal(exitos, 1, `solo uno debe aceptarse: ${a.status} y ${b.status}`);
  const fallido = [a, b].find((r) => r.status !== 200);
  assert.equal(fallido.status, 400);
});

test("pagos: no se editan ni se borran por la API", async () => {
  const pago = (await listar("pagos", 'referencia="PAG-0001"'))[0];
  assert.ok((await api("PATCH", `/api/collections/pagos/records/${pago.id}`, { monto: 1 })).status >= 400);
  assert.ok((await api("DELETE", `/api/collections/pagos/records/${pago.id}`)).status >= 400);
});

test("despachos: no se supera la existencia y el lote vencido no sale", async () => {
  const lote = await unico("lotes", 'codigo="LOT-0010"'); // mango A, 300 kg netos, sin despachos
  const grande = await api("POST", "/api/agroacopio/despachos", {
    lote: lote.id, punto_venta: (await unico("puntos_venta", 'nombre="Mercado Central"')).id, cantidad_kg: 999,
  });
  assert.equal(grande.status, 400);

  const vencido = await unico("lotes", 'codigo="LOT-0008"'); // yuca, recibida hace 12 días con vida de 10
  const v = await api("POST", "/api/agroacopio/despachos", {
    lote: vencido.id, punto_venta: (await unico("puntos_venta", 'nombre="Mercado Central"')).id, cantidad_kg: 1,
  });
  assert.equal(v.status, 400, "lote vencido");
});

test("despachos: primero vence, primero sale", async () => {
  // LOT-0007 (tomate B) vence después que LOT-0006 (tomate A), que aún tiene existencias.
  const tarde = await unico("lotes", 'codigo="LOT-0007"');
  const pv = await unico("puntos_venta", 'nombre="Mercado Central"');
  const r = await api("POST", "/api/agroacopio/despachos", { lote: tarde.id, punto_venta: pv.id, cantidad_kg: 10 });
  assert.equal(r.status, 400, JSON.stringify(r.data));
  assert.match(r.data.message, /LOT-0006/);
});

test("despachos simultáneos: solo el que cabe se acepta", async () => {
  const lote = await unico("lotes", 'codigo="LOT-0010"');
  const pv = await unico("puntos_venta", 'nombre="Restaurante La Huerta"');
  const [a, b] = await Promise.all([
    api("POST", "/api/agroacopio/despachos", { lote: lote.id, punto_venta: pv.id, cantidad_kg: 200 }),
    api("POST", "/api/agroacopio/despachos", { lote: lote.id, punto_venta: pv.id, cantidad_kg: 200 }),
  ]);
  const exitos = [a, b].filter((r) => r.status === 200).length;
  assert.equal(exitos, 1, `solo uno debe aceptarse: ${a.status} y ${b.status}`);
});

test("los datos de prueba cumplen el enunciado", async () => {
  assert.equal((await listar("productos", "id != ''")).length, 5);
  assert.equal((await listar("productores", "id != ''")).length >= 6, true);
  assert.equal((await listar("puntos_venta", "id != ''")).length, 3);
  const etapas = new Set((await listar("lotes", "id != ''")).map((l) => l.estado));
  for (const e of ["anunciado", "recibido", "en_control", "aceptado", "rechazado", "cancelado"]) {
    assert.ok(etapas.has(e), `falta una etapa de prueba: ${e}`);
  }
});
