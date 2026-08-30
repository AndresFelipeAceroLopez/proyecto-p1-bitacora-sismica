# Contrato de la API — P1 Bitácora sísmica CEET

Base URL de desarrollo: `http://localhost:3000` (emulador Android: `http://10.0.2.2:3000`).

## POST /api/dispositivos

Registra el equipo (idempotente por `identificador`) y devuelve su UUID interno.

**Body**
```json
{ "identificador": "android-1735599999", "modelo": "Pixel 6a" }
```

**201**
```json
{ "id": "3c2b1a4e-...-uuid" }
```

## POST /api/eventos

Crea un evento. Idempotente por `(dispositivoId, claveCliente)`.

**Body**
```json
{
  "dispositivoId": "3c2b1a4e-...",
  "claveCliente": "9f0a...-uuid-generado-en-el-cliente",
  "magnitud": 22.7,
  "severidad": "moderado",
  "latitud": 4.65,
  "longitud": -74.1,
  "precisionM": 8.5,
  "ocurridoEn": "2026-08-30T15:00:00Z"
}
```

- `severidad` ∈ `leve | moderado | fuerte`.
- `201` si el evento se crea por primera vez.
- `200` si `claveCliente` ya existía para ese dispositivo (reintento seguro).
- `400` si faltan campos obligatorios o `severidad` no es válida.
- `422` si `ocurridoEn` está en el futuro (margen de 60 s por desfase de reloj).

## POST /api/eventos/lote

Sube la cola pendiente en un solo envío.

**Body**
```json
{ "eventos": [ { "...": "mismo formato que POST /api/eventos" } ] }
```

**207** — resultado por ítem:
```json
{
  "resultado": [
    { "claveCliente": "abc", "estado": "creado", "id": "..." },
    { "claveCliente": "def", "estado": "ya_existia", "id": "..." },
    { "claveCliente": "ghi", "estado": "rechazado", "error": "..." }
  ]
}
```

## GET /api/eventos?desde=&hasta=&severidad=&pagina=&tamano=

Consulta paginada del histórico, ordenada por `ocurridoEn` descendente.

**200**
```json
{ "datos": [ /* eventos */ ], "total": 42, "pagina": 1, "tamano": 20 }
```

## GET /api/eventos/resumen

Conteo agregado por severidad y por día, calculado en el servidor con `GROUP BY`.

**200**
```json
[
  { "dia": "2026-08-30T00:00:00.000Z", "severidad": "leve", "total": 12 },
  { "dia": "2026-08-30T00:00:00.000Z", "severidad": "fuerte", "total": 1 }
]
```

## Códigos de error comunes

| Código | Motivo |
|---|---|
| 400 | Campo obligatorio ausente o con formato inválido |
| 404 | Ruta no encontrada |
| 409 | Conflicto de unicidad no cubierto por el upsert (P2002 de Prisma) |
| 422 | Regla de negocio violada (p. ej. marca de tiempo futura) |
| 500 | Error no controlado del servidor |
