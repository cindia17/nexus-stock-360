package cl.nexusstock.backend.estado;

import java.time.OffsetDateTime;

/**
 * Respuesta de {@code GET /api/estado}.
 *
 * @param sistema      nombre del sistema
 * @param api          estado de la API
 * @param baseDatos    motor y versión de la base de datos conectada
 * @param horaServidor hora del servidor, autoridad para ordenar operaciones
 */
public record EstadoResponse(String sistema, String api, String baseDatos, OffsetDateTime horaServidor) {
}
