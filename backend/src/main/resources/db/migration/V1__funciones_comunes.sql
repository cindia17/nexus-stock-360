-- =============================================================================
-- V1 · Funciones comunes
-- Utilidades reutilizadas por las migraciones de los módulos.
-- =============================================================================

-- Impide modificar o borrar filas de tablas de historial (movimientos, auditoría).
-- Las correcciones se registran como movimientos compensatorios (informe 13.4).
CREATE FUNCTION impedir_modificacion_historial()
    RETURNS trigger
    LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'La tabla % es un historial inmutable: no se permite %.', TG_TABLE_NAME, TG_OP
        USING ERRCODE = 'restrict_violation';
END;
$$;

COMMENT ON FUNCTION impedir_modificacion_historial() IS
    'Trigger que rechaza UPDATE y DELETE en tablas de historial inmutable.';
