import "server-only";
import { query } from "./db";

export type Rol = "visitante" | "guia" | "comercio" | "ente";

// Actor que usa la aplicación. id: visitante [tipo, número], guía [registro,
// licencia], comercio [rif], ente [rif institucional]. gen y val son sus claves
// en las categorías GENERADOR y VALIDADOR (si las tiene).
export type Actor = {
  rol: Rol;
  id: string[];
  label: string;
  gen: number | null;
  val: number | null;
};

const ROLES: Rol[] = ["visitante", "guia", "comercio", "ente"];

// Lee un actor de la base a partir de lo que manda el navegador. Si no existe,
// devuelve null: nunca se confía en etiquetas o claves enviadas por el cliente.
export async function cargarActor(raw: unknown): Promise<Actor | null> {
  if (!raw || typeof raw !== "object") return null;
  const r = raw as { rol?: unknown; id?: unknown };
  if (
    !ROLES.includes(r.rol as Rol) ||
    !Array.isArray(r.id) ||
    !r.id.every((x) => typeof x === "string")
  )
    return null;
  const rol = r.rol as Rol;
  const id = r.id as string[];
  const rows = await query<{ label: string; gen: number | null; val: number | null }>(
    SQL_ACTOR[rol],
    id.slice(0, rol === "visitante" || rol === "guia" ? 2 : 1),
  );
  if (!rows[0]) return null;
  return { rol, id, ...rows[0] };
}

const SQL_ACTOR: Record<Rol, string> = {
  visitante: `select concat_ws(' ', primer_nombre, primer_apellido) as label, id_generador as gen, null::int as val
              from visitante where tipo_documento = $1 and numero_documento = $2`,
  guia: `select num_registro_turistico || ' · ' || codigo_licencia as label, id_generador as gen, id_validador as val
         from guia where num_registro_turistico = $1 and codigo_licencia = $2`,
  comercio: `select razon_social as label, null::int as gen, id_validador as val from comercio where rif = $1`,
  ente: `select denominacion_oficial as label, id_generador as gen, null::int as val
         from institucion where rif_institucional = $1`,
};

// Contraseñas: se guardan como 'sha256$' + hash hexadecimal (formato de los datos de prueba).
export async function hashContrasena(pw: string): Promise<string> {
  const { createHash } = await import("node:crypto");
  return "sha256$" + createHash("sha256").update(pw, "utf8").digest("hex");
}

const SQL_LOGIN: Record<Rol, string> = {
  visitante:
    "select tipo_documento, numero_documento, contrasena from visitante where numero_documento = $1",
  guia: "select num_registro_turistico, codigo_licencia, contrasena from guia where num_registro_turistico = $1 or codigo_licencia = $1",
  comercio: "select rif, contrasena from comercio where rif = $1",
  ente: "select rif_institucional, contrasena from institucion where rif_institucional = $1",
};

// Verifica identificador y contraseña. Devuelve el actor o un mensaje de error.
export async function iniciarSesion(
  rol: Rol,
  identificador: string,
  pw: string,
): Promise<Actor | string> {
  if (!ROLES.includes(rol)) return "Rol no válido.";
  const ident = rol === "guia" ? identificador.split(/[·\s]+/)[0] : identificador;
  const rows = await query<Record<string, string>>(SQL_LOGIN[rol], [ident.trim()]);
  const fila = rows[0];
  if (!fila) return "No existe una cuenta con ese identificador.";
  if (fila.contrasena !== (await hashContrasena(pw))) return "La contraseña no coincide.";
  const { contrasena: _omit, ...claves } = fila;
  void _omit;
  const actor = await cargarActor({ rol, id: Object.values(claves) });
  return actor ?? "No se pudo cargar la cuenta.";
}
