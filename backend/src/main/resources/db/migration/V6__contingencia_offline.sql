-- =============================================================================
-- V6 · Módulo de contingencia offline: autorizaciones (cupos), asignaciones
--      por producto o unidad, y operaciones registradas sin conexión
-- =============================================================================

CREATE TABLE autorizacion_offline (
    autorizacion_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    dispositivo_id   BIGINT      NOT NULL REFERENCES dispositivo_pos (dispositivo_id),
    emitida_en       TIMESTAMPTZ NOT NULL DEFAULT now(),
    vence_en         TIMESTAMPTZ NOT NULL,
    estado           TEXT        NOT NULL DEFAULT 'EMITIDA'
        CHECK (estado IN ('EMITIDA', 'VIGENTE', 'VENCIDA', 'EN_CONCILIACION', 'CERRADA')),
    CONSTRAINT ck_autorizacion_vencimiento_posterior CHECK (vence_en > emitida_en)
);

-- Un dispositivo tiene como máximo un cupo abierto a la vez.
CREATE UNIQUE INDEX uq_autorizacion_abierta_por_dispositivo
    ON autorizacion_offline (dispositivo_id)
    WHERE estado IN ('EMITIDA', 'VIGENTE');

COMMENT ON TABLE autorizacion_offline IS 'Cupo temporal de contingencia (vigencia propuesta: 24 horas).';

CREATE TABLE asignacion_offline (
    asignacion_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    autorizacion_id      BIGINT  NOT NULL REFERENCES autorizacion_offline (autorizacion_id),
    producto_id          BIGINT  NOT NULL REFERENCES producto (producto_id),
    unidad_id            BIGINT  REFERENCES unidad_serializada (unidad_id),
    cantidad_autorizada  INTEGER NOT NULL CHECK (cantidad_autorizada > 0),
    cantidad_usada       INTEGER NOT NULL DEFAULT 0 CHECK (cantidad_usada >= 0),
    CONSTRAINT ck_asignacion_uso_no_supera_cupo CHECK (cantidad_usada <= cantidad_autorizada),
    CONSTRAINT ck_asignacion_unidad_cantidad_uno CHECK (unidad_id IS NULL OR cantidad_autorizada = 1)
);

CREATE INDEX ix_asignacion_autorizacion ON asignacion_offline (autorizacion_id);
CREATE INDEX ix_asignacion_producto ON asignacion_offline (producto_id);

COMMENT ON TABLE asignacion_offline IS 'Detalle del cupo por producto o unidad serializada.';

-- Operación creada en el POS sin conexión. El UUID lo genera el propio POS,
-- y la clave de idempotencia evita duplicar la venta si se reenvía.
CREATE TABLE operacion_offline (
    operacion_id              UUID        PRIMARY KEY,
    dispositivo_id            BIGINT      NOT NULL REFERENCES dispositivo_pos (dispositivo_id),
    venta_id                  BIGINT      UNIQUE REFERENCES venta (venta_id),
    idempotency_key           UUID        NOT NULL UNIQUE,
    numero_secuencia          BIGINT      NOT NULL CHECK (numero_secuencia > 0),
    fecha_hora_local_pos      TIMESTAMPTZ NOT NULL,
    fecha_hora_servidor_sync  TIMESTAMPTZ NOT NULL DEFAULT now(),
    estado_sync               TEXT        NOT NULL
        CHECK (estado_sync IN ('ACCEPTED', 'REJECTED', 'CONFLICT')),
    detalle_resultado         TEXT,
    CONSTRAINT uq_operacion_secuencia_por_dispositivo UNIQUE (dispositivo_id, numero_secuencia),
    CONSTRAINT ck_operacion_aceptada_tiene_venta CHECK ((estado_sync = 'ACCEPTED') = (venta_id IS NOT NULL))
);

CREATE INDEX ix_operacion_pendiente_revision ON operacion_offline (dispositivo_id) WHERE estado_sync = 'CONFLICT';

COMMENT ON TABLE operacion_offline IS 'Operaciones del POS offline recibidas por el servidor y su resultado de conciliación.';
COMMENT ON COLUMN operacion_offline.numero_secuencia IS 'Secuencia por dispositivo para detectar operaciones fuera de orden o manipulación del reloj (informe 9.5).';
COMMENT ON COLUMN operacion_offline.fecha_hora_local_pos IS 'Hora informada por el POS; solo auditoría. La autoridad es fecha_hora_servidor_sync.';
