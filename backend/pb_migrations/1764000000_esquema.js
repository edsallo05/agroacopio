/// Esquema de AgroAcopio. Se aplica automáticamente al arrancar PocketBase.
/// Reglas de acceso: null = nadie por la API (solo superusuario o el servidor).
/// La lógica de negocio está en pb_hooks/reglas.pb.js.
migrate((app) => {
  const productores = new Collection({
    type: "base",
    name: "productores",
    listRule: "",
    viewRule: "",
    createRule: "",
    updateRule: "",
    deleteRule: "",
    fields: [
      { name: "codigo", type: "text", required: true, max: 10 },
      { name: "nombre", type: "text", required: true, max: 120 },
      { name: "telefono", type: "text", required: true, pattern: "^[0-9]{8}$" },
      { name: "created", type: "autodate", onCreate: true, onUpdate: false },
      { name: "updated", type: "autodate", onCreate: true, onUpdate: true },
    ],
    indexes: [
      "CREATE UNIQUE INDEX idx_productores_codigo ON productores (codigo)",
      "CREATE UNIQUE INDEX idx_productores_telefono ON productores (telefono)",
    ],
  });
  app.save(productores);

  const productos = new Collection({
    type: "base",
    name: "productos",
    listRule: "",
    viewRule: "",
    createRule: "",
    updateRule: "",
    deleteRule: "",
    fields: [
      { name: "nombre", type: "text", required: true, max: 80 },
      { name: "precio_kg", type: "number", required: true, min: 0 },
      { name: "vida_util_dias", type: "number", required: true, min: 1, onlyInt: true },
      { name: "created", type: "autodate", onCreate: true, onUpdate: false },
      { name: "updated", type: "autodate", onCreate: true, onUpdate: true },
    ],
  });
  app.save(productos);

  const puntosVenta = new Collection({
    type: "base",
    name: "puntos_venta",
    listRule: "",
    viewRule: "",
    createRule: "",
    updateRule: "",
    deleteRule: "",
    fields: [
      { name: "nombre", type: "text", required: true, max: 120 },
      { name: "created", type: "autodate", onCreate: true, onUpdate: false },
    ],
  });
  app.save(puntosVenta);

  const idProd = app.findCollectionByNameOrId("productores").id;
  const idProducto = app.findCollectionByNameOrId("productos").id;

  const lotes = new Collection({
    type: "base",
    name: "lotes",
    listRule: "",
    viewRule: "",
    createRule: "",   // el hook fija estado, código y valida campos
    updateRule: "",   // el hook valida transiciones y valores congelados
    deleteRule: null, // los lotes no se borran
    fields: [
      { name: "codigo", type: "text", max: 12 },
      { name: "productor", type: "relation", required: true, collectionId: idProd, maxSelect: 1, cascadeDelete: false },
      { name: "producto", type: "relation", required: true, collectionId: idProducto, maxSelect: 1, cascadeDelete: false },
      { name: "estado", type: "select", required: true, maxSelect: 1,
        values: ["anunciado", "recibido", "en_control", "aceptado", "rechazado", "cancelado"] },
      { name: "cantidad_estimada_kg", type: "number", required: true, min: 0 },
      { name: "fecha_prevista", type: "date", required: true },
      { name: "fecha_recepcion", type: "date" },
      { name: "peso_bruto", type: "number", min: 0 },
      { name: "peso_recipiente", type: "number", min: 0 },
      { name: "calidad", type: "select", maxSelect: 1, values: ["A", "B", "C"] },
      { name: "precio_kg", type: "number", min: 0 },
      { name: "motivo_rechazo", type: "text", max: 300 },
      { name: "fotos", type: "file", maxSelect: 3, maxSize: 5242880,
        mimeTypes: ["image/jpeg", "image/png", "image/webp"] },
      { name: "created", type: "autodate", onCreate: true, onUpdate: false },
      { name: "updated", type: "autodate", onCreate: true, onUpdate: true },
    ],
    indexes: ["CREATE UNIQUE INDEX idx_lotes_codigo ON lotes (codigo)"],
  });
  app.save(lotes);

  const idLote = app.findCollectionByNameOrId("lotes").id;

  const eventos = new Collection({
    type: "base",
    name: "eventos",
    listRule: "",
    viewRule: "",
    createRule: null, // solo el servidor escribe el historial
    updateRule: null,
    deleteRule: null,
    fields: [
      { name: "lote", type: "relation", required: true, collectionId: idLote, maxSelect: 1, cascadeDelete: false },
      { name: "de_estado", type: "select", maxSelect: 1,
        values: ["anunciado", "recibido", "en_control", "aceptado", "rechazado", "cancelado"] },
      { name: "a_estado", type: "select", required: true, maxSelect: 1,
        values: ["anunciado", "recibido", "en_control", "aceptado", "rechazado", "cancelado"] },
      { name: "fecha", type: "date", required: true },
      { name: "created", type: "autodate", onCreate: true, onUpdate: false },
    ],
  });
  app.save(eventos);

  const pagos = new Collection({
    type: "base",
    name: "pagos",
    listRule: "",
    viewRule: "",
    createRule: null, // solo mediante POST /api/agroacopio/pagos (valida saldo)
    updateRule: null,
    deleteRule: null,
    fields: [
      { name: "productor", type: "relation", required: true, collectionId: idProd, maxSelect: 1, cascadeDelete: false },
      { name: "monto", type: "number", required: true, min: 0 },
      { name: "referencia", type: "text", required: true, max: 12 },
      { name: "concepto", type: "text", max: 200 },
      { name: "lotes", type: "relation", collectionId: idLote, maxSelect: 999, cascadeDelete: false },
      { name: "fecha", type: "date", required: true },
      { name: "created", type: "autodate", onCreate: true, onUpdate: false },
    ],
    indexes: ["CREATE UNIQUE INDEX idx_pagos_referencia ON pagos (referencia)"],
  });
  app.save(pagos);

  const despachos = new Collection({
    type: "base",
    name: "despachos",
    listRule: "",
    viewRule: "",
    createRule: null, // solo mediante POST /api/agroacopio/despachos (valida existencias y FIFO)
    updateRule: null,
    deleteRule: null,
    fields: [
      { name: "lote", type: "relation", required: true, collectionId: idLote, maxSelect: 1, cascadeDelete: false },
      { name: "punto_venta", type: "relation", required: true,
        collectionId: app.findCollectionByNameOrId("puntos_venta").id, maxSelect: 1, cascadeDelete: false },
      { name: "cantidad_kg", type: "number", required: true, min: 0 },
      { name: "fecha", type: "date", required: true },
      { name: "created", type: "autodate", onCreate: true, onUpdate: false },
    ],
  });
  app.save(despachos);
}, (app) => {
  for (const n of ["despachos", "pagos", "eventos", "lotes", "puntos_venta", "productos", "productores"]) {
    app.delete(app.findCollectionByNameOrId(n));
  }
});
