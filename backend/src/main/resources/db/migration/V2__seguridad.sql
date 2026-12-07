-- =============================================================================
-- V2 · Módulo de seguridad: roles y usuarios
-- =============================================================================

CREATE TABLE rol (
    rol_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre  TEXT NOT NULL UNIQUE
        CHECK (nombre IN ('ADMINISTRADOR', 'SUPERVISOR', 'VENDEDOR', 'BODEGUERO', 'CLIENTE', 'SISTEMA'))
);

COMMENT ON TABLE rol IS 'Perfiles de acceso del sistema.';

CREATE TABLE usuario (
    usuario_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre         TEXT        NOT NULL CHECK (btrim(nombre) <> ''),
    email          TEXT        NOT NULL CHECK (email LIKE '_%@_%'),
    password_hash  TEXT        NOT NULL,
    rol_id         BIGINT      NOT NULL REFERENCES rol (rol_id),
    activo         BOOLEAN     NOT NULL DEFAULT TRUE,
    creado_en      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- El email es único sin distinguir mayúsculas de minúsculas.
CREATE UNIQUE INDEX uq_usuario_email ON usuario (lower(email));
CREATE INDEX ix_usuario_rol ON usuario (rol_id);

COMMENT ON TABLE usuario IS 'Cuentas de administrador, supervisor, vendedor, bodeguero, cliente y servicio del sistema.';
COMMENT ON COLUMN usuario.password_hash IS 'Hash de la contraseña (nunca texto plano). El valor «!» indica una cuenta sin contraseña habilitada.';
