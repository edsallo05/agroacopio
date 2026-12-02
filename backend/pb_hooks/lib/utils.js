/// Helpers compartidos de los hooks. PocketBase ejecuta cada handler en su propio
/// contexto, así que los helpers se cargan dentro de cada handler con require().
/// (No termina en .pb.js para que PocketBase no lo trate como un archivo de hooks.)

const TRANSICIONES = {
  anunciado: ["recibido", "cancelado"],
  recibido: ["en_control"],
  en_control: ["aceptado", "rechazado"],
  aceptado: [],
  rechazado: [],
  cancelado: [],
};
const FACTOR = { A: 1, B: 0.7, C: 0.4 };
const DIA_MS = 86400000;
const INMUTABLES = ["codigo", "productor", "producto", "cantidad_estimada_kg", "fecha_prevista"];
const CONGELADOS = ["peso_bruto", "peso_recipiente", "calidad", "precio_kg", "motivo_rechazo"];

const aISO = (d) => d.toISOString();
const parseFecha = (s) => new Date(String(s).replace(" ", "T"));
const redondear = (n) => Math.round(n * 100) / 100;
const inicioDeHoy = () => { const d = new Date(); d.setHours(0, 0, 0, 0); return d; };
const pesoNeto = (r) => r.getFloat("peso_bruto") - r.getFloat("peso_recipiente");
const valorLote = (r) => pesoNeto(r) * r.getFloat("precio_kg") * (FACTOR[r.getString("calidad")] || 0);
const vencimiento = (lote, producto) =>
  new Date(parseFecha(lote.getString("fecha_recepcion")).getTime() + producto.getFloat("vida_util_dias") * DIA_MS);

/// Siguiente código con prefijo (PRD-0007, LOT-0013...). Ancho fijo: el orden de texto es el numérico.
function siguienteCodigo(app, coleccion, campo, prefijo, largo) {
  const ultimo = app.findRecordsByFilter(coleccion, `${campo} != ""`, `-${campo}`, 1, 0);
  const n = ultimo.length ? parseInt(ultimo[0].getString(campo).slice(prefijo.length), 10) + 1 : 1;
  return prefijo + String(n).padStart(largo, "0");
}

/// Historial: solo el servidor escribe eventos.
function crearEvento(app, loteId, de, a) {
  const ev = new Record(app.findCollectionByNameOrId("eventos"));
  ev.set("lote", loteId);
  ev.set("de_estado", de || "");
  ev.set("a_estado", a);
  ev.set("fecha", aISO(new Date()));
  app.save(ev);
}

function ultimoEstado(app, loteId) {
  const ev = app.findRecordsByFilter("eventos", "lote = {:id}", "-fecha,-created", 1, 0, { id: loteId });
  return ev.length ? ev[0].getString("a_estado") : "";
}

/// Existencias = peso neto menos todos sus despachos.
function existencias(app, lote) {
  const despachos = app.findRecordsByFilter("despachos", "lote = {:id}", "", 5000, 0, { id: lote.id });
  return redondear(pesoNeto(lote) - despachos.reduce((s, d) => s + d.getFloat("cantidad_kg"), 0));
}

/// Saldo = valor de lotes aceptados menos pagos. No se guarda, se calcula.
function saldoProductor(app, productorId) {
  const lotes = app.findRecordsByFilter("lotes", "productor = {:id} && estado = 'aceptado'", "", 5000, 0, { id: productorId });
  const pagos = app.findRecordsByFilter("pagos", "productor = {:id}", "", 5000, 0, { id: productorId });
  const acreditado = lotes.reduce((s, l) => s + valorLote(l), 0);
  const pagado = pagos.reduce((s, p) => s + p.getFloat("monto"), 0);
  return acreditado - pagado;
}

module.exports = {
  TRANSICIONES, FACTOR, INMUTABLES, CONGELADOS,
  aISO, parseFecha, redondear, inicioDeHoy, pesoNeto, valorLote, vencimiento,
  siguienteCodigo, crearEvento, ultimoEstado, existencias, saldoProductor,
};
