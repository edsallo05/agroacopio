/// Datos de prueba: 5 productos, 6 productores (PRD-0006 sin lotes), 3 puntos de venta,
/// 12 lotes en las 6 etapas con las 3 calidades, despachos parciales y pagos.
/// Las fechas se calculan desde el momento en que se aplica la migración.
migrate((app) => {
  const C = (n) => app.findCollectionByNameOrId(n);
  const crear = (coleccion, datos) => {
    const r = new Record(C(coleccion));
    for (const k of Object.keys(datos)) r.set(k, datos[k]);
    app.save(r);
    return r.id;
  };
  // Fecha relativa en días (admite decimales).
  const en = (dias) => new Date(Date.now() + dias * 86400000).toISOString();

  // Productos: vidas útiles 3, 5, 10, 15 y 30 días.
  const precios = { "Tomate": 0.85, "Plátano": 0.55, "Yuca": 0.48, "Mango": 0.92, "Calabaza": 0.40 };
  const vidas = { "Tomate": 3, "Plátano": 5, "Yuca": 10, "Mango": 30, "Calabaza": 15 };
  const producto = {};
  for (const nombre of Object.keys(precios)) {
    producto[nombre] = crear("productos", { nombre, precio_kg: precios[nombre], vida_util_dias: vidas[nombre] });
  }

  // Productores. PRD-0006 queda sin lotes.
  const productor = {};
  const datosProductores = [
    ["PRD-0001", "Juan Pérez", "83100001"],
    ["PRD-0002", "María Gómez", "83100002"],
    ["PRD-0003", "Luis Herrera", "83100003"],
    ["PRD-0004", "Ana Torres", "83100004"],
    ["PRD-0005", "Pedro Castillo", "83100005"],
    ["PRD-0006", "Rosa Medina", "83100006"],
  ];
  for (const [codigo, nombre, telefono] of datosProductores) {
    productor[codigo] = crear("productores", { codigo, nombre, telefono });
  }

  // Puntos de venta.
  const pv = {};
  for (const nombre of ["Mercado Central", "Supermercado Norte", "Restaurante La Huerta"]) {
    pv[nombre] = crear("puntos_venta", { nombre });
  }

  // Lotes. "eventos" = [etapa, días desde hoy] en orden cronológico.
  const lotes = [
    { codigo: "LOT-0001", prod: "PRD-0003", producto: "Plátano", cantidad: 350, prevista: 2,
      estado: "anunciado", eventos: [["anunciado", -1]] },
    { codigo: "LOT-0002", prod: "PRD-0002", producto: "Yuca", cantidad: 200, prevista: 3,
      estado: "cancelado", eventos: [["anunciado", -4], ["cancelado", -3]] },
    { codigo: "LOT-0003", prod: "PRD-0001", producto: "Tomate", cantidad: 500, prevista: 0,
      estado: "recibido", bruto: 500, recipiente: 80, recepcion: -0.5,
      eventos: [["anunciado", -1], ["recibido", -0.5]] },
    { codigo: "LOT-0004", prod: "PRD-0004", producto: "Mango", cantidad: 300, prevista: -1,
      estado: "en_control", bruto: 310, recipiente: 10, recepcion: -1,
      eventos: [["anunciado", -2], ["recibido", -1], ["en_control", -0.9]] },
    { codigo: "LOT-0005", prod: "PRD-0005", producto: "Calabaza", cantidad: 180, prevista: -2,
      estado: "rechazado", bruto: 190, recipiente: 10, recepcion: -2, motivo: "producto con daño por humedad",
      eventos: [["anunciado", -3], ["recibido", -2], ["en_control", -1.9], ["rechazado", -1.8]] },
    // Aceptados. Calidad y precio copiados del producto al aceptar.
    { codigo: "LOT-0006", prod: "PRD-0001", producto: "Tomate", cantidad: 450, prevista: -3,
      estado: "aceptado", bruto: 450, recipiente: 30, recepcion: -2, calidad: "A",
      eventos: [["anunciado", -3], ["recibido", -2], ["en_control", -1.9], ["aceptado", -1.8]] },
    { codigo: "LOT-0007", prod: "PRD-0001", producto: "Tomate", cantidad: 300, prevista: -2,
      estado: "aceptado", bruto: 300, recipiente: 20, recepcion: -1, calidad: "B",
      eventos: [["anunciado", -2], ["recibido", -1], ["en_control", -0.9], ["aceptado", -0.8]] },
    { codigo: "LOT-0008", prod: "PRD-0002", producto: "Yuca", cantidad: 600, prevista: -14,
      estado: "aceptado", bruto: 600, recipiente: 40, recepcion: -12, calidad: "A",
      eventos: [["anunciado", -14], ["recibido", -12], ["en_control", -11.9], ["aceptado", -11.8]] },
    { codigo: "LOT-0009", prod: "PRD-0003", producto: "Plátano", cantidad: 300, prevista: -2,
      estado: "aceptado", bruto: 300, recipiente: 20, recepcion: -1, calidad: "C",
      eventos: [["anunciado", -2], ["recibido", -1], ["en_control", -0.9], ["aceptado", -0.8]] },
    { codigo: "LOT-0010", prod: "PRD-0004", producto: "Mango", cantidad: 320, prevista: -4,
      estado: "aceptado", bruto: 320, recipiente: 20, recepcion: -3, calidad: "A",
      eventos: [["anunciado", -4], ["recibido", -3], ["en_control", -2.9], ["aceptado", -2.8]] },
    { codigo: "LOT-0011", prod: "PRD-0005", producto: "Calabaza", cantidad: 250, prevista: -6,
      estado: "aceptado", bruto: 250, recipiente: 10, recepcion: -5, calidad: "A",
      eventos: [["anunciado", -6], ["recibido", -5], ["en_control", -4.9], ["aceptado", -4.8]] },
    { codigo: "LOT-0012", prod: "PRD-0002", producto: "Tomate", cantidad: 120, prevista: 1,
      estado: "anunciado", eventos: [["anunciado", -0.5]] },
  ];

  const idLote = {};
  for (const l of lotes) {
    const datos = {
      codigo: l.codigo,
      productor: productor[l.prod],
      producto: producto[l.producto],
      estado: l.estado,
      cantidad_estimada_kg: l.cantidad,
      fecha_prevista: en(l.prevista),
    };
    if (l.recepcion !== undefined) datos.fecha_recepcion = en(l.recepcion);
    if (l.bruto !== undefined) { datos.peso_bruto = l.bruto; datos.peso_recipiente = l.recipiente; }
    if (l.calidad) { datos.calidad = l.calidad; datos.precio_kg = precios[l.producto]; }
    if (l.motivo) datos.motivo_rechazo = l.motivo;
    idLote[l.codigo] = crear("lotes", datos);
    let anterior = "";
    for (const [estado, dias] of l.eventos) {
      crear("eventos", { lote: idLote[l.codigo], de_estado: anterior, a_estado: estado, fecha: en(dias) });
      anterior = estado;
    }
  }

  // Despachos parciales: LOT-0006 a dos puntos de venta, LOT-0009 a uno.
  crear("despachos", { lote: idLote["LOT-0006"], punto_venta: pv["Supermercado Norte"], cantidad_kg: 80, fecha: en(-1) });
  crear("despachos", { lote: idLote["LOT-0006"], punto_venta: pv["Restaurante La Huerta"], cantidad_kg: 60, fecha: en(-0.5) });
  crear("despachos", { lote: idLote["LOT-0009"], punto_venta: pv["Mercado Central"], cantidad_kg: 100, fecha: en(-0.5) });

  // Pagos. PRD-0001 queda con saldo cero; PRD-0002 sin pagos; PRD-0003, PRD-0004 y PRD-0005 con saldo pendiente.
  crear("pagos", { productor: productor["PRD-0001"], monto: 300, referencia: "PAG-0001", fecha: en(-1), concepto: "Pago parcial de tomate calidad A y B", lotes: [idLote["LOT-0006"], idLote["LOT-0007"]] });
  crear("pagos", { productor: productor["PRD-0001"], monto: 223.6, referencia: "PAG-0002", fecha: en(-0.2), concepto: "Saldo final de tomate calidad A y B", lotes: [idLote["LOT-0006"], idLote["LOT-0007"]] });
  crear("pagos", { productor: productor["PRD-0003"], monto: 20, referencia: "PAG-0003", fecha: en(-0.5), concepto: "Pago de plátano calidad C", lotes: [idLote["LOT-0009"]] });
  crear("pagos", { productor: productor["PRD-0004"], monto: 100, referencia: "PAG-0004", fecha: en(-1.5), concepto: "Pago parcial de mango calidad A", lotes: [idLote["LOT-0010"]] });
}, (app) => {
  for (const n of ["pagos", "despachos", "eventos", "lotes"]) {
    const r = app.findRecordsByFilter(n, "id != ''", "", 10000, 0);
    for (const x of r) app.delete(x);
  }
});
