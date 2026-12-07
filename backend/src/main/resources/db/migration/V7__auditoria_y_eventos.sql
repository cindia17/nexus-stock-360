-- =============================================================================
-- V7 · Auditoría y eventos (patrón Outbox)
-- =============================================================================

-- Trazabilidad de acciones relevantes; historial inmutable.
CREATE TABLE auditoria (
    auditoria_id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id           BIGINT      REFERENCES usuario (usuario_id),
    accion               TEXT        NOT NULL CHECK (btrim(accion) <> ''),
    entidad              TEXT        NOT NULL CHECK (btrim(entidad) <> ''),
    entidad_id           TEXT        NOT NULL,
    fecha_hora_servidor  TIMESTAMPTZ NOT NULL DEFAULT now(),
    detalle              JSONB
);

CREATE INDEX ix_auditoria_entidad ON auditoria (entidad, entidad_id);
CREATE INDEX ix_auditoria_fecha ON auditoria (fecha_hora_servidor DESC);

CREATE TRIGGER tg_auditoria_inmutable
    BEFORE UPDATE OR DELETE ON auditoria
    FOR EACH ROW EXECUTE FUNCTION impedir_modificacion_historial();

COMMENT ON TABLE auditoria IS 'Trazabilidad de acciones relevantes (historial inmutable).';
COMMENT ON COLUMN auditoria.usuario_id IS 'Nulo cuando la acción la ejecuta un proceso automático del sistema.';

-- Eventos registrados en la misma transacción de negocio y publicados después
-- (por ejemplo, cambios de stock enviados por SSE). Evita perder eventos.
CREATE TABLE evento_outbox (
    evento_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tipo          TEXT        NOT NULL CHECK (btrim(tipo) <> ''),
    entidad       TEXT        NOT NULL,
    entidad_id    TEXT        NOT NULL,
    payload       JSONB       NOT NULL,
    creado_en     TIMESTAMPTZ NOT NULL DEFAULT now(),
    publicado_en  TIMESTAMPTZ,
    CONSTRAINT ck_evento_publicacion_posterior CHECK (publicado_en IS NULL OR publicado_en >= creado_en)
);

-- El publicador solo recorre los eventos pendientes.
CREATE INDEX ix_evento_pendiente ON evento_outbox (creado_en) WHERE publicado_en IS NULL;

COMMENT ON TABLE evento_outbox IS 'Eventos pendientes de publicar (patrón Outbox).';
