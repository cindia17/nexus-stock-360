-- =============================================================================
-- V5 · Módulo de ventas y pagos: pedidos web, reservas, dispositivos POS,
--      ventas, devoluciones e intentos de pago simulados
-- =============================================================================

CREATE TABLE pedido (
    pedido_id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id  BIGINT        NOT NULL REFERENCES usuario (usuario_id),
    estado      TEXT          NOT NULL DEFAULT 'PENDIENTE_PAGO'
        CHECK (estado IN ('PENDIENTE_PAGO', 'PAGADO', 'CANCELADO', 'EXPIRADO')),
    total       NUMERIC(12,2) NOT NULL CHECK (total >= 0),
    creado_en   TIMESTAMPTZ   NOT NULL DEFAULT now()
);

CREATE INDEX ix_pedido_usuario ON pedido (usuario_id, creado_en DESC);

COMMENT ON TABLE pedido IS 'Pedido generado por la tienda web.';

-- Reserva temporal: impide que otro canal venda la misma unidad mientras se paga.
CREATE TABLE reserva_stock (
    reserva_id    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pedido_id     BIGINT      NOT NULL REFERENCES pedido (pedido_id),
    producto_id   BIGINT      NOT NULL REFERENCES producto (producto_id),
    ubicacion_id  BIGINT      NOT NULL REFERENCES ubicacion (ubicacion_id),
    unidad_id     BIGINT      REFERENCES unidad_serializada (unidad_id),
    cantidad      INTEGER     NOT NULL CHECK (cantidad > 0),
    estado        TEXT        NOT NULL DEFAULT 'ACTIVA'
        CHECK (estado IN ('ACTIVA', 'CONFIRMADA', 'LIBERADA', 'VENCIDA')),
    creado_en     TIMESTAMPTZ NOT NULL DEFAULT now(),
    vence_en      TIMESTAMPTZ NOT NULL,
    CONSTRAINT ck_reserva_unidad_cantidad_uno CHECK (unidad_id IS NULL OR cantidad = 1),
    CONSTRAINT ck_reserva_vencimiento_posterior CHECK (vence_en > creado_en)
);

-- Búsqueda rápida de reservas activas por vencer (liberación automática).
CREATE INDEX ix_reserva_activa_vencimiento ON reserva_stock (vence_en) WHERE estado = 'ACTIVA';
CREATE INDEX ix_reserva_pedido ON reserva_stock (pedido_id);

COMMENT ON TABLE reserva_stock IS 'Reserva temporal de stock para una compra online.';

CREATE TABLE dispositivo_pos (
    dispositivo_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre          TEXT        NOT NULL UNIQUE CHECK (btrim(nombre) <> ''),
    ubicacion_id    BIGINT      NOT NULL REFERENCES ubicacion (ubicacion_id),
    activo          BOOLEAN     NOT NULL DEFAULT TRUE,
    creado_en       TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE dispositivo_pos IS 'Cada punto de venta autorizado.';

CREATE TABLE venta (
    venta_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pedido_id       BIGINT        UNIQUE REFERENCES pedido (pedido_id),
    usuario_id      BIGINT        NOT NULL REFERENCES usuario (usuario_id),
    dispositivo_id  BIGINT        REFERENCES dispositivo_pos (dispositivo_id),
    canal           TEXT          NOT NULL CHECK (canal IN ('WEB', 'POS', 'POS_OFFLINE')),
    estado          TEXT          NOT NULL DEFAULT 'CONFIRMADA'
        CHECK (estado IN ('PENDIENTE_PAGO', 'CONFIRMADA', 'ANULADA')),
    total           NUMERIC(12,2) NOT NULL CHECK (total >= 0),
    creado_en       TIMESTAMPTZ   NOT NULL DEFAULT now(),
    -- Una venta web nace de un pedido; una venta presencial, de un dispositivo POS.
    CONSTRAINT ck_venta_origen_segun_canal CHECK (
        (canal = 'WEB' AND pedido_id IS NOT NULL)
        OR (canal IN ('POS', 'POS_OFFLINE') AND dispositivo_id IS NOT NULL))
);

CREATE INDEX ix_venta_fecha ON venta (creado_en DESC);
CREATE INDEX ix_venta_dispositivo ON venta (dispositivo_id);

COMMENT ON TABLE venta IS 'Venta web o presencial.';

CREATE TABLE detalle_venta (
    detalle_id       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    venta_id         BIGINT        NOT NULL REFERENCES venta (venta_id) ON DELETE CASCADE,
    producto_id      BIGINT        NOT NULL REFERENCES producto (producto_id),
    unidad_id        BIGINT        UNIQUE REFERENCES unidad_serializada (unidad_id),
    cantidad         INTEGER       NOT NULL CHECK (cantidad > 0),
    precio_unitario  NUMERIC(12,2) NOT NULL CHECK (precio_unitario >= 0),
    CONSTRAINT ck_detalle_venta_unidad_cantidad_uno CHECK (unidad_id IS NULL OR cantidad = 1)
);

CREATE INDEX ix_detalle_venta ON detalle_venta (venta_id);

COMMENT ON TABLE detalle_venta IS 'Productos incluidos en cada venta.';
COMMENT ON COLUMN detalle_venta.unidad_id IS 'Número de serie vendido; único porque una unidad solo puede venderse una vez.';

CREATE TABLE devolucion (
    devolucion_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    venta_id       BIGINT      NOT NULL REFERENCES venta (venta_id),
    producto_id    BIGINT      NOT NULL REFERENCES producto (producto_id),
    unidad_id      BIGINT      REFERENCES unidad_serializada (unidad_id),
    cantidad       INTEGER     NOT NULL CHECK (cantidad > 0),
    motivo         TEXT        NOT NULL CHECK (btrim(motivo) <> ''),
    usuario_id     BIGINT      NOT NULL REFERENCES usuario (usuario_id),
    creado_en      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ck_devolucion_unidad_cantidad_uno CHECK (unidad_id IS NULL OR cantidad = 1)
);

CREATE INDEX ix_devolucion_venta ON devolucion (venta_id);

COMMENT ON TABLE devolucion IS 'Devoluciones; generan un movimiento compensatorio de inventario.';

-- El estado del pago se guarda aparte del estado de la venta (informe 13.1).
CREATE TABLE intento_pago (
    pago_id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pedido_id        BIGINT        REFERENCES pedido (pedido_id),
    venta_id         BIGINT        REFERENCES venta (venta_id),
    idempotency_key  UUID          NOT NULL UNIQUE,
    estado           TEXT          NOT NULL DEFAULT 'PENDIENTE'
        CHECK (estado IN ('PENDIENTE', 'APROBADO', 'RECHAZADO', 'POR_VERIFICAR', 'CANCELADO')),
    monto            NUMERIC(12,2) NOT NULL CHECK (monto >= 0),
    creado_en        TIMESTAMPTZ   NOT NULL DEFAULT now(),
    CONSTRAINT ck_pago_pertenece_a_pedido_o_venta CHECK (pedido_id IS NOT NULL OR venta_id IS NOT NULL)
);

CREATE INDEX ix_pago_pedido ON intento_pago (pedido_id);
CREATE INDEX ix_pago_venta ON intento_pago (venta_id);

COMMENT ON TABLE intento_pago IS 'Resultado del simulador de pagos (uso académico; no procesa dinero real).';
