-- =============================================================================
-- V3 · Módulo de catálogo: categorías, marcas y productos
-- =============================================================================

CREATE TABLE categoria (
    categoria_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre        TEXT NOT NULL UNIQUE CHECK (btrim(nombre) <> '')
);

COMMENT ON TABLE categoria IS 'Clasificación de productos.';

CREATE TABLE marca (
    marca_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre    TEXT NOT NULL UNIQUE CHECK (btrim(nombre) <> '')
);

COMMENT ON TABLE marca IS 'Fabricantes de instrumentos y accesorios.';

CREATE TABLE producto (
    producto_id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sku           TEXT          NOT NULL UNIQUE CHECK (btrim(sku) <> ''),
    nombre        TEXT          NOT NULL CHECK (btrim(nombre) <> ''),
    categoria_id  BIGINT        NOT NULL REFERENCES categoria (categoria_id),
    marca_id      BIGINT        NOT NULL REFERENCES marca (marca_id),
    precio        NUMERIC(12,2) NOT NULL CHECK (precio >= 0),
    serializado   BOOLEAN       NOT NULL DEFAULT FALSE,
    activo        BOOLEAN       NOT NULL DEFAULT TRUE,
    creado_en     TIMESTAMPTZ   NOT NULL DEFAULT now()
);

CREATE INDEX ix_producto_categoria ON producto (categoria_id);
CREATE INDEX ix_producto_marca ON producto (marca_id);

COMMENT ON TABLE producto IS 'Catálogo de instrumentos y accesorios.';
COMMENT ON COLUMN producto.serializado IS 'TRUE si cada unidad se controla por número de serie (unidad_serializada).';
