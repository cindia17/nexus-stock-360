/**
 * Cliente de la API del backend (Spring Boot).
 * Se usa desde Server Components: la URL no se expone al navegador.
 */

const API_URL = process.env.API_URL ?? "http://localhost:8090";

/** Respuesta de GET /api/estado (ver EstadoResponse.java). */
export type EstadoApi = {
  sistema: string;
  api: string;
  baseDatos: string;
  horaServidor: string;
};

export type ResultadoEstado =
  | { conectado: true; estado: EstadoApi }
  | { conectado: false; error: string };

export async function obtenerEstado(): Promise<ResultadoEstado> {
  try {
    const respuesta = await fetch(`${API_URL}/api/estado`, {
      signal: AbortSignal.timeout(3000),
    });
    if (!respuesta.ok) {
      return { conectado: false, error: `La API respondió con el código ${respuesta.status}.` };
    }
    return { conectado: true, estado: (await respuesta.json()) as EstadoApi };
  } catch {
    return { conectado: false, error: "No se pudo conectar con la API. Revisa que el backend esté encendido." };
  }
}
