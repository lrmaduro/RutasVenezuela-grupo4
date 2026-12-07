// RutasVenezuela · Servidor web: entrega public/app.html y comunica el navegador
// con PostgreSQL. No valida reglas de negocio: las aplica la base, y errores.js
// traduce los mensajes que PostgreSQL da en inglés.
// Autor: Mauricio
import http from "node:http";
import { createHash, createHmac, timingSafeEqual } from "node:crypto";
import { readFileSync } from "node:fs";
import pg from "pg";
import { CONSULTAS } from "./consultas.js";
import { traducir } from "./errores.js";
import { TABLAS, armarTabla } from "./tablas.js";

const { DATABASE_URL, SESSION_SECRET, PORT = 3000 } = process.env;
if (!DATABASE_URL || !SESSION_SECRET) {
  console.error("Faltan DATABASE_URL o SESSION_SECRET en web/.env (ver .env.example).");
  process.exit(1);
}
// Las fechas viajan como texto, tal como las escribe PostgreSQL.
for (const tipo of [pg.types.builtins.DATE, pg.types.builtins.TIMESTAMP]) pg.types.setTypeParser(tipo, (v) => v);
const pool = new pg.Pool({ connectionString: DATABASE_URL });
pool.on("error", (err) => console.error("base de datos:", err.message));

/* ---------- Vistas que se pueden consultar ---------- */
// Sin sesión: datos públicos. Las demás indican, por rol, qué filas ve cada cuenta:
// una lista de alternativas { columna: valor }; {} significa todas las filas.
const PUBLICAS = `va_territorio va_categoria va_modalidad va_idioma va_hito_evento va_hito_parada
  va_parada va_via va_via_modalidad va_via_tridimensionalidad va_ruta va_ruta_hito va_ruta_parada va_ruta_via
  va_ruta_modalidad va_ruta_guia va_guia va_guia_idioma va_guia_especialidad va_comercio va_servicio va_experiencia
  va_experiencia_hito va_experiencia_servicio va_incidencia va_evaluacion vc01_ficha_hito vc01_horario_hito
  vc02_rutas_categoria vc03_servicios_recorrido vc04_promedio_ruta vc04_valoraciones_ruta vc05_anclajes
  vc06_paradas_ruta vc07_experiencias_vigentes`.split(/\s+/);
const REPORTES = `vr01_afluencia vr02_conservacion_hitos vr03_demanda_servicios vr04_incidencias
  vr05_desempeno_rutas vr06_experiencias vr07_disponibilidad_paradas`.split(/\s+/);
const todas = () => [{}];
const propia = (s) => [{ rol: s.rol, clave1: s.clave1, ...(s.clave2 && { clave2: s.clave2 }) }];
const documento = (s) => [{ tipo_documento: s.clave1, numero_documento: s.clave2 }];
const VISTAS = {
  ...Object.fromEntries(PUBLICAS.map((v) => [v, null])),
  ...Object.fromEntries(REPORTES.map((v) => [v, { ente: todas }])),
  va_sesion: { visitante: propia, guia: propia, comercio: propia, ente: propia },
  va_perfil_visitante: { visitante: documento },
  va_perfil_accesibilidad: { visitante: documento },
  va_perfil_comercio: { comercio: (s) => [{ rif: s.clave1 }] },
  va_perfil_institucion: { ente: (s) => [{ rif_institucional: s.clave1 }] },
  va_mis_rutas: { visitante: (s) => [{ tipo_doc_autor: s.clave1, num_doc_autor: s.clave2 }] },
  va_historial: { visitante: (s) => [{ tipo_doc_visitante: s.clave1, num_doc_visitante: s.clave2 }] },
  va_credencial: {
    visitante: (s) => [{ tipo_doc_visitante: s.clave1, num_doc_visitante: s.clave2 }],
    comercio: (s) => [{ id_validador: s.id_validador }, { rif_comercio: s.clave1 }],
    guia: (s) => [{ id_validador: s.id_validador }],
    ente: todas,
  },
  vc07_credencial: { guia: todas, comercio: todas, ente: todas },
};

/* ---------- Procedimientos que se pueden ejecutar ---------- */
// Cada grupo dice qué roles lo usan y qué datos de la sesión van antes de los
// argumentos que manda el navegador.
const nada = () => [];
const clave = (s) => (s.clave2 ? [s.clave1, s.clave2] : [s.clave1]);
const rolYClave = (s) => [s.rol, s.clave1, s.clave2];
const validador = (s) => [s.id_validador];
const PROCS = {};
function permitir(roles, antes, nombres) {
  for (const n of nombres.split(/\s+/)) PROCS[n] = { roles: roles.split(" "), antes };
}
permitir("publico", nada, "sp_registrar_visitante");
permitir("ente", nada, `sp_registrar_estado sp_registrar_municipio sp_agregar_parroquia sp_renombrar_territorio
  sp_eliminar_territorio sp_registrar_via sp_modificar_via sp_eliminar_via sp_agregar_modalidad_via
  sp_quitar_modalidad_via sp_agregar_tridimensionalidad sp_quitar_tridimensionalidad sp_agregar_catalogo
  sp_renombrar_catalogo sp_eliminar_catalogo sp_descartar_incidencia sp_prorrogar_incidencia`);
permitir("ente", clave, "sp_verificar_incidencia sp_resolver_incidencia sp_guardar_perfil_institucion");
permitir("visitante", clave, `sp_crear_ruta_dinamica sp_agregar_hito_ruta sp_agregar_modalidad_ruta
  sp_registrar_paso sp_modificar_paso sp_eliminar_paso sp_registrar_recorrido sp_modificar_recorrido
  sp_eliminar_recorrido sp_emitir_credencial sp_emitir_credencial_experiencia sp_cancelar_credencial
  sp_registrar_evaluacion sp_guardar_perfil_visitante sp_quitar_accesibilidades sp_agregar_accesibilidad`);
permitir("guia", clave, `sp_guardar_perfil_guia sp_quitar_especialidades sp_agregar_especialidad
  sp_agregar_idioma_guia sp_quitar_idioma_guia`);
permitir("comercio", clave, "sp_guardar_perfil_comercio sp_registrar_servicio sp_modificar_servicio sp_eliminar_servicio");
permitir("comercio guia", rolYClave, "sp_crear_experiencia sp_agregar_hito_experiencia sp_agregar_servicio_experiencia");
permitir("comercio guia", validador, "sp_canjear_credencial");
permitir("visitante guia ente", rolYClave, "sp_reportar_incidencia");
// Posición de la contraseña en los procedimientos que la reciben: se guarda su hash.
const CONTRASENA = { sp_registrar_visitante: 9, sp_guardar_perfil_visitante: 10, sp_guardar_perfil_guia: 6,
  sp_guardar_perfil_comercio: 8, sp_guardar_perfil_institucion: 8 };

/* ---------- Sesión: cookie firmada con HMAC ---------- */
const DURACION = 8 * 3600; // segundos
const hash = (texto) => "sha256$" + createHash("sha256").update(String(texto), "utf8").digest("hex");
const firmar = (texto) => createHmac("sha256", SESSION_SECRET).update(texto).digest("base64url");
const cookie = (valor, segundos) => `sesion=${valor}; HttpOnly; SameSite=Lax; Path=/; Max-Age=${segundos}`;

function leerSesion(req) {
  const [datos, firma] = (/(?:^|; )sesion=([^;]+)/.exec(req.headers.cookie ?? "")?.[1] ?? "").split(".");
  if (!datos || !firma) return null;
  const a = Buffer.from(firma), b = Buffer.from(firmar(datos));
  if (a.length !== b.length || !timingSafeEqual(a, b)) return null;
  const sesion = JSON.parse(Buffer.from(datos, "base64url").toString("utf8"));
  return sesion.vence > Date.now() ? sesion : null;
}

class ErrorHttp extends Error {
  constructor(estado, mensaje) { super(mensaje); this.estado = estado; }
}
function exigirRol(sesion, roles) {
  if (!sesion) throw new ErrorHttp(401, "Inicia sesión para hacer esto.");
  if (!roles.includes(sesion.rol)) throw new ErrorHttp(403, "Tu tipo de cuenta no puede hacer esto.");
}

/* ---------- Rutas ---------- */
const COLUMNAS = {}; // columnas de cada vista, leídas de la base al arrancar

// Condición con las filas de la vista que puede ver la cuenta; vacía si es pública.
function condicionPermiso(vista, sesion, valores) {
  const permisos = VISTAS[vista];
  if (!permisos) return "";
  exigirRol(sesion, Object.keys(permisos));
  const filas = permisos[sesion.rol](sesion).map((alternativa) =>
    Object.entries(alternativa).map(([c, v]) => `${c} = $${valores.push(v)}`).join(" AND ") || "TRUE");
  return `(${filas.join(" OR ")})`;
}

async function consultarVista(nombre, filtros, sesion) {
  if (!Object.hasOwn(VISTAS, nombre)) throw new ErrorHttp(404, "Vista desconocida.");
  const valores = [], condiciones = [condicionPermiso(nombre, sesion, valores)].filter(Boolean);
  const comparar = (columna, op, valor) => `${columna} ${op} $${valores.push(valor)}`;
  if (nombre === "vc07_credencial" && !filtros.get("codigo_verificacion"))
    throw new ErrorHttp(400, "Indica el código de la credencial.");
  for (const [clave, valor] of filtros) {
    const [, columna, rango] = /^(\w+?)(?:__(desde|hasta))?$/.exec(clave) ?? [];
    if (!COLUMNAS[nombre]?.has(columna)) throw new ErrorHttp(400, `Columna desconocida: ${clave}`);
    condiciones.push(comparar(columna, rango === "desde" ? ">=" : rango === "hasta" ? "<=" : "=", valor));
  }
  const donde = condiciones.length ? ` WHERE ${condiciones.join(" AND ")}` : "";
  return (await pool.query(`SELECT * FROM ${nombre}${donde}`, valores)).rows;
}

const leerParams = (params, datos) => params.map((p) => {
  const valor = datos.get(p.replace("*", "")) || null;
  if (p[0] === "*" && valor === null) throw new ErrorHttp(400, `Falta el dato: ${p.slice(1)}.`);
  return valor;
});

async function ejecutarConsulta(nombre, datos, sesion) {
  if (!Object.hasOwn(CONSULTAS, nombre)) throw new ErrorHttp(404, "Consulta desconocida.");
  const { roles, params, sql } = CONSULTAS[nombre];
  if (roles) exigirRol(sesion, roles);
  return (await pool.query(sql, leerParams(params, datos))).rows;
}

// Una página de una tabla: la base busca, filtra, ordena (ORDER BY) y corta (LIMIT y OFFSET).
async function consultarTabla(nombre, datos, sesion) {
  if (!Object.hasOwn(TABLAS, nombre)) throw new ErrorHttp(404, "Tabla desconocida.");
  const tabla = TABLAS[nombre];
  if (tabla.roles) exigirRol(sesion, tabla.roles);
  const valores = leerParams(tabla.params ?? [], datos);
  const permiso = tabla.vista ? condicionPermiso(tabla.vista, sesion, valores) : "";
  let sql;
  try {
    sql = armarTabla(tabla, datos, valores, permiso);
  } catch (err) {
    throw err instanceof RangeError ? new ErrorHttp(400, err.message) : err;
  }
  const entero = (v, porDefecto) => Math.max(1, Math.min(parseInt(v, 10) || porDefecto, 1e6));
  const tamano = Math.min(entero(datos.get("tamano"), 10), 100);
  const total = Number((await pool.query(sql.total, valores)).rows[0].total);
  const pagina = Math.min(entero(datos.get("pagina"), 1), Math.max(1, Math.ceil(total / tamano)));
  const { rows } = await pool.query(sql.pagina(tamano, (pagina - 1) * tamano), valores);
  return { total, pagina, claves: rows.map((r) => r.k) };
}

// Ejecuta todas las llamadas en una sola transacción: se guardan todas o ninguna.
async function ejecutarProcs(llamadas, sesion) {
  if (!Array.isArray(llamadas) || !llamadas.length) throw new ErrorHttp(400, "No hay procedimientos que ejecutar.");
  const listas = llamadas.map((llamada) => {
    const { nombre, args } = llamada ?? {};
    if (!Object.hasOwn(PROCS, nombre) || !Array.isArray(args)) throw new ErrorHttp(404, "Procedimiento desconocido.");
    const { roles, antes } = PROCS[nombre];
    if (!roles.includes("publico")) exigirRol(sesion, roles);
    const valores = [...antes(sesion), ...args].map((v) => (v === "" || v == null ? null : String(v)));
    const pos = CONTRASENA[nombre];
    if (pos !== undefined && valores[pos]) valores[pos] = hash(valores[pos]);
    return [`CALL ${nombre}(${valores.map((_, i) => `$${i + 1}`).join(", ")})`, valores, nombre];
  });
  const cliente = await pool.connect();
  let actual = "";
  try {
    await cliente.query("BEGIN");
    for (const [sql, valores, nombre] of listas) {
      actual = nombre;
      await cliente.query(sql, valores);
    }
    await cliente.query("COMMIT");
  } catch (err) {
    err.procedimiento = actual;
    await cliente.query("ROLLBACK").catch(() => {});
    throw err;
  } finally {
    cliente.release();
  }
}

async function iniciarSesion({ rol, identificador, contrasena }) {
  const { rows } = await pool.query("SELECT fn_login($1, $2, $3) AS valido", [rol, identificador, hash(contrasena)]);
  const cuentas = !rows[0].valido ? [] : (await pool.query(
    "SELECT rol, clave1, clave2, id_validador FROM va_sesion WHERE rol = $1 AND identificador = $2", [rol, identificador])).rows;
  if (cuentas.length !== 1) throw new ErrorHttp(401, "El identificador o la contraseña no coinciden.");
  const datos = Buffer.from(JSON.stringify({ ...cuentas[0], vence: Date.now() + DURACION * 1000 })).toString("base64url");
  return cookie(`${datos}.${firmar(datos)}`, DURACION);
}

async function leerCuerpo(req) {
  const partes = [];
  let largo = 0;
  for await (const parte of req) {
    if ((largo += parte.length) > 1e6) throw new ErrorHttp(413, "La petición es demasiado grande.");
    partes.push(parte);
  }
  try {
    return JSON.parse(Buffer.concat(partes).toString("utf8") || "{}") ?? {};
  } catch {
    throw new ErrorHttp(400, "La petición no es JSON válido.");
  }
}

const servidor = http.createServer(async (req, res) => {
  const responder = (estado, cuerpo, cabeceras = {}) =>
    res.writeHead(estado, { "Content-Type": "application/json; charset=utf-8", "Cache-Control": "no-store", ...cabeceras })
      .end(JSON.stringify(cuerpo));
  try {
    const url = new URL(req.url, "http://localhost");
    const ruta = `${req.method} ${url.pathname}`;
    if (ruta === "GET /") {
      res.writeHead(200, { "Content-Type": "text/html; charset=utf-8", "X-Frame-Options": "DENY" });
      res.end(readFileSync(new URL("public/app.html", import.meta.url)));
    } else if (ruta.startsWith("GET /api/vista/")) {
      responder(200, { ok: true, filas: await consultarVista(url.pathname.slice(11), url.searchParams, leerSesion(req)) });
    } else if (ruta.startsWith("GET /api/consulta/")) {
      responder(200, { ok: true, filas: await ejecutarConsulta(url.pathname.slice(14), url.searchParams, leerSesion(req)) });
    } else if (ruta.startsWith("GET /api/tabla/")) {
      responder(200, { ok: true, ...(await consultarTabla(url.pathname.slice(11), url.searchParams, leerSesion(req))) });
    } else if (ruta === "POST /api/proc") {
      await ejecutarProcs((await leerCuerpo(req)).llamadas, leerSesion(req));
      responder(200, { ok: true });
    } else if (ruta === "POST /api/login") {
      responder(200, { ok: true }, { "Set-Cookie": await iniciarSesion(await leerCuerpo(req)) });
    } else if (ruta === "POST /api/logout") {
      responder(200, { ok: true }, { "Set-Cookie": cookie("", 0) });
    } else throw new ErrorHttp(404, "No existe.");
  } catch (err) {
    // Los errores con código de PostgreSQL de cinco caracteres se traducen; el original queda en la consola.
    const deLaBase = /^[0-9A-Z]{5}$/.test(err.code ?? "") && "routine" in err;
    if (deLaBase && err.code !== "P0001") console.error(`base de datos: ${err.code} ${err.message}`);
    else if (!err.estado && !deLaBase) console.error(err);
    const mensaje = err.estado ? err.message
      : deLaBase ? traducir(err, err.procedimiento) : "No hay conexión con la base de datos.";
    responder(err.estado ?? (deLaBase ? 400 : 500), { ok: false, error: mensaje });
  }
});

try {
  const { rows } = await pool.query(
    "SELECT table_name, column_name FROM information_schema.columns WHERE table_schema = 'public'");
  for (const f of rows) (COLUMNAS[f.table_name] ??= new Set()).add(f.column_name);
  servidor.listen(PORT, () => console.log(`RutasVenezuela en http://localhost:${PORT}`));
} catch (err) {
  console.error(`No se pudo leer la base: ${err.message || err.code}. Revisa DATABASE_URL y ejecuta npm run db:setup.`);
  process.exit(1);
}
