# Modelo de datos — P1 Bitácora sísmica CEET

La estructura del repositorio pide `docs/modelo-datos.png`. Este archivo es
el diagrama fuente en Mermaid; expórtenlo a PNG (por ejemplo desde
[mermaid.live](https://mermaid.live) o el plugin de Mermaid de VS Code) y
guarden el resultado como `docs/modelo-datos.png` antes de la entrega.

```mermaid
erDiagram
    DISPOSITIVO ||--o{ EVENTO_IMPACTO : registra
    DISPOSITIVO {
        uuid id PK
        text identificador UK
        text modelo
        timestamptz creado_en
    }
    EVENTO_IMPACTO {
        uuid id PK
        uuid dispositivo_id FK
        numeric magnitud
        text severidad
        double latitud
        double longitud
        real precision_m
        timestamptz ocurrido_en
        timestamptz recibido_en
        text clave_cliente
    }
```

Restricción clave: `UNIQUE (dispositivo_id, clave_cliente)` sobre
`evento_impacto` — es la que garantiza la idempotencia descrita en
[decisiones.md](./decisiones.md).
