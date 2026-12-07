import { obtenerEstado } from "@/lib/api";

/** Tarjeta con el estado de la conexión frontend → backend → base de datos. */
export async function EstadoSistema() {
  const resultado = await obtenerEstado();

  if (!resultado.conectado) {
    return (
      <div role="status" className="rounded-xl border border-red-200 bg-red-50 p-5">
        <p className="font-semibold text-red-800">● Sin conexión con el backend</p>
        <p className="mt-1 text-sm text-red-700">{resultado.error}</p>
      </div>
    );
  }

  const { estado } = resultado;
  const hora = new Date(estado.horaServidor).toLocaleString("es-CL", { timeZone: "America/Santiago" });

  return (
    <div role="status" className="rounded-xl border border-emerald-200 bg-emerald-50 p-5">
      <p className="font-semibold text-emerald-800">● Sistema conectado</p>
      <dl className="mt-3 grid gap-2 text-sm text-slate-700 sm:grid-cols-3">
        <div>
          <dt className="text-slate-500">API</dt>
          <dd className="font-medium">{estado.api === "ok" ? "Operativa" : estado.api}</dd>
        </div>
        <div>
          <dt className="text-slate-500">Base de datos</dt>
          <dd className="font-medium">{estado.baseDatos}</dd>
        </div>
        <div>
          <dt className="text-slate-500">Hora del servidor</dt>
          <dd className="font-medium">{hora}</dd>
        </div>
      </dl>
    </div>
  );
}

export function EstadoSistemaCargando() {
  return (
    <div className="animate-pulse rounded-xl border border-slate-200 bg-slate-50 p-5 text-slate-500">
      Verificando conexión…
    </div>
  );
}
