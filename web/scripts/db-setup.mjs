// Crea la base (si no existe) y carga el proyecto SQL de ../sql en el orden de
// 00_ejecutar_todo.sql: esquema, integridad, datos, consultas y reportes.
// Vuelve a crear las tablas: los datos se reinician en cada ejecución.
//
// Uso: npm run db:setup [-- --con-seguridad] [-- --con-pruebas]
//   --con-seguridad  ejecuta también 09_seguridad.sql (crea roles en el servidor)
//   --con-pruebas    ejecuta también 10_pruebas.sql
// Los archivos cuyo contenido está dentro de un bloque de comentario (partes
// "comentadas") se activan en memoria; los archivos no se modifican.
import { readFile } from "node:fs/promises";
import path from "node:path";
import pg from "pg";

const url = process.env.DATABASE_URL;
if (!url) {
  console.error("Falta DATABASE_URL en .env.local (ver .env.example).");
  process.exit(1);
}
const args = new Set(process.argv.slice(2));
const sqlDir = path.resolve(process.cwd(), "..", "sql");

const target = new URL(url);
const dbName = decodeURIComponent(target.pathname.slice(1));
if (!/^[a-z_][a-z0-9_]*$/.test(dbName)) {
  console.error(`Nombre de base no válido: "${dbName}" (usa snake_case).`);
  process.exit(1);
}
const admin = new URL(url);
admin.pathname = "/postgres";

async function filesInOrder() {
  const master = await readFile(path.join(sqlDir, "00_ejecutar_todo.sql"), "utf8");
  return [...master.matchAll(/^\\ir\s+(\S+)/gm)]
    .map((m) => m[1])
    .filter((f) => (args.has("--con-seguridad") || !f.includes("seguridad")))
    .filter((f) => (args.has("--con-pruebas") || !f.includes("pruebas")));
}

// Quita el bloque de comentario que envuelve las partes "comentadas".
function activate(sql) {
  const lines = sql.split(/\r?\n/);
  const open = lines.findIndex((l) => l.trim() === "/*");
  const close = lines.findLastIndex((l) => l.trim() === "*/");
  if (open === -1 || close <= open) return { sql, wrapped: false };
  lines.splice(close, 1);
  lines.splice(open, 1);
  return { sql: lines.join("\n"), wrapped: true };
}

async function run() {
  const adminClient = new pg.Client({ connectionString: admin.toString() });
  await adminClient.connect();
  const { rowCount } = await adminClient.query("select 1 from pg_database where datname = $1", [dbName]);
  if (rowCount === 0) {
    // CREATE DATABASE no admite parámetros; el nombre ya se validó arriba.
    await adminClient.query(`create database "${dbName}"`);
    console.log(`Base "${dbName}" creada.`);
  } else {
    console.log(`Base "${dbName}" ya existía: se recargan tablas y datos.`);
  }
  await adminClient.end();

  const client = new pg.Client({ connectionString: url });
  await client.connect();
  await client.query("set client_min_messages = warning");
  for (const file of await filesInOrder()) {
    const { sql, wrapped } = activate(await readFile(path.join(sqlDir, 'sql_archivos_completos', file), "utf8"));
    try {
      await client.query(sql);
    } catch (err) {
      await client.query("rollback").catch(() => { });
      throw new Error(`${file}: ${err.message}`);
    }
    console.log(`Cargado ${file}${wrapped ? " (parte comentada, activada)" : ""}.`);
  }
  const { rows } = await client.query(
    "select (select count(*) from hito)::int as hitos, (select count(*) from ruta)::int as rutas, (select count(*) from visitante)::int as visitantes",
  );
  console.log(`Listo: ${rows[0].hitos} hitos, ${rows[0].rutas} rutas, ${rows[0].visitantes} visitantes.`);
  await client.end();
}

run().catch((err) => {
  console.error(`Error: ${err.message}`);
  if (err.code === "28P01") console.error("Autenticación fallida: pon la contraseña de postgres en DATABASE_URL de .env.local.");
  if (err.code === "ECONNREFUSED") console.error("No hay servidor en ese puerto: revisa que el servicio de PostgreSQL esté encendido.");
  process.exit(1);
});
