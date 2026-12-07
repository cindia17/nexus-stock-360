-- =============================================================================
-- V4 · Módulo de inventario: ubicaciones, saldos, unidades serializadas,
--      movimientos y transferencias
-- =============================================================================

CREATE TABLE ubicacion (
    ubicacion_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre        TEXT NOT NULL UNIQUE CHECK (btrim(nombre) <> ''),
    tipo          TEXT NOT NULL CHECK (tipo IN ('TIENDA', 'BODEGA'))
);

COMMENT ON TABLE ubicacion IS 'Tienda física y bodega.';

-- Saldo de un producto en una ubicación. La cantidad asignada a cupos offline
-- no se guarda aquí: se calcula desde asignacion_offline (una sola fuente de verdad).
CREATE TABLE inventario (
    inventario_id       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    producto_id         BIGINT      NOT NULL REFERENCES producto (producto_id),
    ubicacion_id        BIGINT      NOT NULL REFERENCES ubicacion (ubicacion_id),
    cantidad_fisica     INTEGER     NOT NULL DEFAULT 0 CHECK (cantidad_fisica >= 0),
    cantidad_reservada  INTEGER     NOT NULL DEFAULT 0 CHECK (cantidad_reservada >= 0),
    actualizado_en      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT uq_inventario_producto_ubicacion UNIQUE (producto_id, ubicacion_id),
    CONSTRAINT ck_inventario_reserva_no_supera_fisico CHECK (cantidad_reservada <= cantidad_fisica)
);

CREATE INDEX ix_inventario_ubicacion ON inventario (ubicacion_id);

COMMENT ON TABLE inventario IS 'Saldo por producto y ubicación.';

CREATE TABLE unidad_serializada (
    unidad_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    producto_id   BIGINT      NOT NULL REFERENCES producto (producto_id),
    ubicacion_id  BIGINT      NOT NULL REFERENCES ubicacion (ubicacion_id),
    numero_serie  TEXT        NOT NULL UNIQUE CHECK (btrim(numero_serie) <> ''),
    estado        TEXT        NOT NULL DEFAULT 'DISPONIBLE'
        CHECK (estado IN ('DISPONIBLE', 'RESERVADA', 'EN_TRANSITO', 'ASIGNADA_OFFLINE', 'VENDIDA', 'BAJA')),
    creado_en     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX ix_unidad_producto_ubicacion ON unidad_serializada (producto_id, ubicacion_id);

COMMENT ON TABLE unidad_serializada IS 'Control individual de instrumentos por número de serie.';

-- Historial inmutable: cada cambio de stock deja un registro que no se edita ni se borra.
CREATE TABLE movimiento_inventario (
    movimiento_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    producto_id    BIGINT      NOT NULL REFERENCES producto (producto_id),
    ubicacion_id   BIGINT      NOT NULL REFERENCES ubicacion (ubicacion_id),
    unidad_id      BIGINT      REFERENCES unidad_serializada (unidad_id),
    tipo           TEXT        NOT NULL CHECK (tipo IN (
                       'ENTRADA', 'SALIDA', 'AJUSTE_POSITIVO', 'AJUSTE_NEGATIVO',
                       'TRANSFERENCIA_SALIDA', 'TRANSFERENCIA_ENTRADA', 'VENTA', 'DEVOLUCION')),
    cantidad       INTEGER     NOT NULL CHECK (cantidad > 0),
    motivo         TEXT,
    referencia     TEXT,
    usuario_id     BIGINT      NOT NULL REFERENCES usuario (usuario_id),
    creado_en      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ck_movimiento_unidad_cantidad_uno CHECK (unidad_id IS NULL OR cantidad = 1),
    CONSTRAINT ck_movimiento_ajuste_con_motivo
        CHECK (tipo NOT IN ('AJUSTE_POSITIVO', 'AJUSTE_NEGATIVO') OR btrim(coalesce(motivo, '')) <> '')
);

CREATE INDEX ix_movimiento_producto_fecha ON movimiento_inventario (producto_id, creado_en DESC);
CREATE INDEX ix_movimiento_ubicacion_fecha ON movimiento_inventario (ubicacion_id, creado_en DESC);

CREATE TRIGGER tg_movimiento_inventario_inmutable
    BEFORE UPDATE OR DELETE ON movimiento_inventario
    FOR EACH ROW EXECUTE FUNCTION impedir_modificacion_historial();

COMMENT ON TABLE movimiento_inventario IS 'Historial inmutable de entradas, salidas, transferencias, ventas, devoluciones y ajustes.';
COMMENT ON COLUMN movimiento_inventario.cantidad IS 'Siempre positiva; el tipo indica si suma o resta.';

CREATE TABLE transferencia (
    transferencia_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    origen_id         BIGINT      NOT NULL REFERENCES ubicacion (ubicacion_id),
    destino_id        BIGINT      NOT NULL REFERENCES ubicacion (ubicacion_id),
    estado            TEXT        NOT NULL DEFAULT 'PREPARADA'
        CHECK (estado IN ('PREPARADA', 'ENVIADA', 'RECIBIDA', 'ANULADA')),
    usuario_id        BIGINT      NOT NULL REFERENCES usuario (usuario_id),
    creado_en         TIMESTAMPTZ NOT NULL DEFAULT now(),
    recibido_en       TIMESTAMPTZ,
    CONSTRAINT ck_transferencia_origen_distinto_destino CHECK (origen_id <> destino_id),
    CONSTRAINT ck_transferencia_recepcion_coherente CHECK ((estado = 'RECIBIDA') = (recibido_en IS NOT NULL))
);

COMMENT ON TABLE transferencia IS 'Traslado entre bodega y tienda.';

CREATE TABLE detalle_transferencia (
    detalle_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    transferencia_id  BIGINT  NOT NULL REFERENCES transferencia (transferencia_id) ON DELETE CASCADE,
    producto_id       BIGINT  NOT NULL REFERENCES producto (producto_id),
    unidad_id         BIGINT  REFERENCES unidad_serializada (unidad_id),
    cantidad          INTEGER NOT NULL CHECK (cantidad > 0),
    CONSTRAINT ck_detalle_transferencia_unidad_cantidad_uno CHECK (unidad_id IS NULL OR cantidad = 1)
);

CREATE INDEX ix_detalle_transferencia ON detalle_transferencia (transferencia_id);

COMMENT ON TABLE detalle_transferencia IS 'Productos o unidades incluidos en cada traslado.';
