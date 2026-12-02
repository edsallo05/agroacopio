/// Reglas de negocio de AgroAcopio. Se ejecutan en el servidor, así que valen
/// aunque alguien hable directamente con la API saltándose las dos interfaces.
/// Cada handler carga los helpers con require(): PocketBase no comparte variables
/// entre handlers.

// ---------------------------------------------------------------- Productores

onRecordCreateRequest((e) => {
  const u = require(`${__hooks}/lib/utils.js`);
  e.record.set("codigo", u.siguienteCodigo(e.app, "productores", "codigo", "PRD-", 4));
  e.next();
}, "productores");

onRecordUpdateRequest((e) => {
  const viejo = e.app.findRecordById("productores", e.record.id);
  if (viejo.getString("codigo") !== e.record.getString("codigo")) {
    throw new BadRequestError("El código del productor lo genera el servidor y no se puede cambiar.");
  }
  e.next();
}, "productores");

onRecordDeleteRequest((e) => {
  const lotes = e.app.findRecordsByFilter("lotes", "productor = {:id}", "", 1, 0, { id: e.record.id });
  const pagos = e.app.findRecordsByFilter("pagos", "productor = {:id}", "", 1, 0, { id: e.record.id });
  if (lotes.length || pagos.length) {
    throw new BadRequestError("El productor tiene lotes o pagos registrados y no se puede borrar.");
  }
  e.next();
}, "productores");

onRecordDeleteRequest((e) => {
  const lotes = e.app.findRecordsByFilter("lotes", "producto = {:id}", "", 1, 0, { id: e.record.id });
  if (lotes.length) throw new BadRequestError("El producto tiene lotes registrados y no se puede borrar.");
  e.next();
}, "productos");

onRecordDeleteRequest((e) => {
  const despachos = e.app.findRecordsByFilter("despachos", "punto_venta = {:id}", "", 1, 0, { id: e.record.id });
  if (despachos.length) throw new BadRequestError("El punto de venta tiene despachos y no se puede borrar.");
  e.next();
}, "puntos_venta");

// ---------------------------------------------------------------- Lotes

onRecordCreateRequest((e) => {
  const u = require(`${__hooks}/lib/utils.js`);
  const r = e.record;
  if (!(r.getFloat("cantidad_estimada_kg") > 0)) {
    throw new BadRequestError("La cantidad estimada debe ser mayor que cero.");
  }
  if (!(u.parseFecha(r.getString("fecha_prevista")) >= u.inicioDeHoy())) {
    throw new BadRequestError("La fecha prevista no puede ser anterior a hoy.");
  }
  // Un lote siempre nace en anunciado, con código del servidor y sin valores de pesaje.
  r.set("codigo", u.siguienteCodigo(e.app, "lotes", "codigo", "LOT-", 4));
  r.set("estado", "anunciado");
  r.set("fecha_recepcion", "");
  r.set("peso_bruto", 0);
  r.set("peso_recipiente", 0);
  r.set("calidad", "");
  r.set("precio_kg", 0);
  r.set("motivo_rechazo", "");
  e.next();
}, "lotes");

onRecordAfterCreateSuccess((e) => {
  const u = require(`${__hooks}/lib/utils.js`);
  u.crearEvento(e.app, e.record.id, "", "anunciado");
  e.next();
}, "lotes");

onRecordUpdateRequest((e) => {
  const u = require(`${__hooks}/lib/utils.js`);
  const nuevo = e.record;
  const viejo = e.app.findRecordById("lotes", nuevo.id);

  // 1. Campos que no cambian después de anunciar.
  for (const campo of u.INMUTABLES) {
    const a = viejo.get(campo);
    const b = nuevo.get(campo);
    const iguales = campo === "fecha_prevista"
      ? u.parseFecha(a).getTime() === u.parseFecha(b).getTime()
      : String(a) === String(b);
    if (!iguales) throw new BadRequestError(`El campo ${campo} no se puede cambiar.`);
  }

  // 2. Orden del proceso: solo las transiciones de la tabla.
  const ea = viejo.getString("estado");
  const en = nuevo.getString("estado");
  if (ea !== en && !(u.TRANSICIONES[ea] || []).includes(en)) {
    throw new BadRequestError(`Cambio de etapa no permitido: ${ea} → ${en}.`);
  }

  // 3. Valores congelados: una vez fijados, no se modifican.
  for (const campo of u.CONGELADOS) {
    const a = String(viejo.get(campo));
    if (a !== "" && a !== "0" && a !== String(nuevo.get(campo))) {
      throw new BadRequestError(`${campo} ya está fijado y no se puede cambiar.`);
    }
  }
  if (ea === "anunciado" && en === "anunciado" &&
      (nuevo.getFloat("peso_bruto") > 0 || nuevo.getString("calidad") !== "" ||
       nuevo.getFloat("precio_kg") > 0 || nuevo.getString("motivo_rechazo") !== "")) {
    throw new BadRequestError("El pesaje y la calidad se registran al recibir y clasificar el lote.");
  }

  // La fecha de recepción la fija el servidor, nunca el cliente.
  nuevo.set("fecha_recepcion", viejo.getString("fecha_recepcion"));

  if (ea !== en) {
    if (en === "recibido") {
      const bruto = nuevo.getFloat("peso_bruto");
      const recipiente = nuevo.getFloat("peso_recipiente");
      if (!(bruto > 0)) throw new BadRequestError("Registra el peso bruto.");
      if (recipiente < 0 || recipiente > bruto) {
        throw new BadRequestError("El peso del recipiente no puede ser mayor que el peso bruto.");
      }
      if (!(bruto - recipiente > 0)) throw new BadRequestError("El peso neto debe ser mayor que cero.");
      nuevo.set("fecha_recepcion", u.aISO(new Date()));
    }
    if (en === "aceptado") {
      if (!u.FACTOR[nuevo.getString("calidad")]) throw new BadRequestError("Asigna la calidad A, B o C.");
      if (!(nuevo.getFloat("precio_kg") > 0)) {
        // El precio se copia al lote al aceptar; cambios posteriores del producto no lo afectan.
        const producto = e.app.findRecordById("productos", nuevo.getString("producto"));
        nuevo.set("precio_kg", producto.getFloat("precio_kg"));
      }
    }
    if (en === "rechazado" && !nuevo.getString("motivo_rechazo").trim()) {
      throw new BadRequestError("Indica el motivo del rechazo.");
    }
  }
  e.next();
}, "lotes");

onRecordAfterUpdateSuccess((e) => {
  const u = require(`${__hooks}/lib/utils.js`);
  const en = e.record.getString("estado");
  const anterior = u.ultimoEstado(e.app, e.record.id);
  if (anterior !== en) u.crearEvento(e.app, e.record.id, anterior, en);
  e.next();
}, "lotes");

// ---------------------------------------------------------------- Pagos (POST /api/agroacopio/pagos)

routerAdd("POST", "/api/agroacopio/pagos", (e) => {
  const u = require(`${__hooks}/lib/utils.js`);
  const b = e.requestInfo().body || {};
  // Todo en una transacción: el saldo se lee y el pago se guarda sin que otro pago entre en medio.
  const resultado = $app.runInTransaction((tx) => {
    const productor = tx.findRecordById("productores", String(b.productor || ""));
    const monto = u.redondear(Number(b.monto));
    if (!(monto > 0)) throw new BadRequestError("El monto debe ser mayor que cero.");
    const saldo = u.redondear(u.saldoProductor(tx, productor.id));
    if (monto > saldo) {
      throw new BadRequestError(`El pago supera el saldo pendiente de ${saldo.toFixed(2)}.`);
    }
    // Los lotes pagados deben ser de este productor y estar aceptados.
    const lotesIds = Array.isArray(b.lotes) ? b.lotes.map(String) : [];
    for (const id of lotesIds) {
      const l = tx.findRecordById("lotes", id);
      if (l.getString("productor") !== productor.id) {
        throw new BadRequestError("Un lote no pertenece a este productor.");
      }
      if (l.getString("estado") !== "aceptado") {
        throw new BadRequestError("Solo se pagan lotes aceptados.");
      }
    }
    const pago = new Record(tx.findCollectionByNameOrId("pagos"));
    pago.set("productor", productor.id);
    pago.set("monto", monto);
    pago.set("concepto", String(b.concepto || "").slice(0, 200));
    pago.set("lotes", lotesIds);
    pago.set("referencia", u.siguienteCodigo(tx, "pagos", "referencia", "PAG-", 4));
    pago.set("fecha", u.aISO(new Date()));
    tx.save(pago);
    return { id: pago.id, referencia: pago.getString("referencia"), monto, saldo_restante: u.redondear(saldo - monto) };
  });
  return e.json(200, resultado);
});

// ---------------------------------------------------------------- Despachos (POST /api/agroacopio/despachos)

routerAdd("POST", "/api/agroacopio/despachos", (e) => {
  const u = require(`${__hooks}/lib/utils.js`);
  const b = e.requestInfo().body || {};
  const resultado = $app.runInTransaction((tx) => {
    const lote = tx.findRecordById("lotes", String(b.lote || ""));
    tx.findRecordById("puntos_venta", String(b.punto_venta || ""));
    const cantidad = u.redondear(Number(b.cantidad_kg));
    if (!(cantidad > 0)) throw new BadRequestError("La cantidad debe ser mayor que cero.");
    if (lote.getString("estado") !== "aceptado") {
      throw new BadRequestError("Solo se despacha un lote aceptado.");
    }
    const producto = tx.findRecordById("productos", lote.getString("producto"));

    // 4a. No se despacha un lote vencido.
    const vence = u.vencimiento(lote, producto);
    if (new Date() > vence) throw new BadRequestError("El lote está vencido y no se puede despachar.");

    // 3. No se despacha más de lo que queda.
    const disponible = u.existencias(tx, lote);
    if (cantidad > disponible + 0.001) {
      throw new BadRequestError(`Solo quedan ${disponible.toFixed(2)} kg en el lote ${lote.getString("codigo")}.`);
    }

    // 4b. Primero vence, primero sale.
    const otros = tx.findRecordsByFilter(
      "lotes",
      "producto = {:p} && estado = 'aceptado' && id != {:id}",
      "", 5000, 0,
      { p: producto.id, id: lote.id },
    );
    for (const o of otros) {
      if (u.existencias(tx, o) <= 0) continue;
      if (u.vencimiento(o, producto) < vence) {
        throw new BadRequestError(`Primero debe salir el lote ${o.getString("codigo")}, que vence antes.`);
      }
    }

    const despacho = new Record(tx.findCollectionByNameOrId("despachos"));
    despacho.set("lote", lote.id);
    despacho.set("punto_venta", String(b.punto_venta));
    despacho.set("cantidad_kg", cantidad);
    despacho.set("fecha", u.aISO(new Date()));
    tx.save(despacho);
    return {
      id: despacho.id,
      lote: lote.getString("codigo"),
      cantidad_kg: cantidad,
      existencias_restantes: u.redondear(disponible - cantidad),
    };
  });
  return e.json(200, resultado);
});
