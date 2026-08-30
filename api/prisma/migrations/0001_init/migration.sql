CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE dispositivo (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  identificador TEXT UNIQUE NOT NULL, -- id anonimo del equipo
  modelo        TEXT,
  creado_en     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE evento_impacto (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  dispositivo_id UUID NOT NULL REFERENCES dispositivo(id),
  magnitud       NUMERIC(6,2) NOT NULL CHECK (magnitud >= 0),
  severidad      TEXT NOT NULL CHECK (severidad IN ('leve','moderado','fuerte')),
  latitud        DOUBLE PRECISION,
  longitud       DOUBLE PRECISION,
  precision_m    REAL,
  ocurrido_en    TIMESTAMPTZ NOT NULL, -- hora del evento en el equipo
  recibido_en    TIMESTAMPTZ NOT NULL DEFAULT now(),
  clave_cliente  TEXT NOT NULL, -- idempotencia: evita duplicados
  UNIQUE (dispositivo_id, clave_cliente)
);

CREATE INDEX idx_evento_fecha ON evento_impacto (ocurrido_en DESC);
