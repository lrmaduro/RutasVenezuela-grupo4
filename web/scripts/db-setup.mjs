// Crea la base si no existe y carga los scripts 01 a 09 de ../sql, en orden.
// Vuelve a crear las tablas: los datos se reinician en cada ejecución.
// Uso: npm run db:setup [-- --con-pruebas]     Autor: Mauricio
import { readFileSync } from "node:fs";
import pg from "pg";

const { DATABASE_ADMIN_URL, DATABASE_URL } = process.env;
if (!DATABASE_ADMIN_URL || !DATABASE_URL) {
  console.error("Faltan DATABASE_ADMIN_URL o DATABASE_URL en web/.env (ver .env.example).");
  process.exit(1);
}
const SCRIPTS = ["01_drop.sql", "02_create.sql", "03_alter.sql", "04_indices.sql", "05_integridad.sql",
  "06_insert.sql", "07_consultas.sql", "08_reportes.sql", "09_seguridad.sql"];
const leer = (f) => readFileSync(new URL(`../../sql/${f}`, import.meta.url), "utf8").replace(/\r\n/g, "\n");
const destino = new URL(DATABASE_ADMIN_URL);
const base = decodeURIComponent(destino.pathname.slice(1));
const app = new URL(DATABASE_URL);

async function conectar(url) {
  const cliente = new pg.Client({ connectionString: String(url) });
  await cliente.connect();
  return cliente;
}

async function crearBase() {
  const url = new URL(destino);
  url.pathname = "/postgres";
  const c = await conectar(url);
  const { rowCount } = await c.query("SELECT 1 FROM pg_database WHERE datname = $1", [base]);
  if (rowCount === 0) await c.query(`CREATE DATABASE ${c.escapeIdentifier(base)}`);
  console.log(`Base ${base}: ${rowCount === 0 ? "creada" : "ya existía, se recarga"}.`);
  await c.end();
}

// Si un script falla, la carga se detiene y el error dice cuál fue.
async function cargar(c) {
  for (const [i, archivo] of SCRIPTS.entries()) {
    try {
      await c.query(leer(archivo));
    } catch (err) {
      err.message = `${archivo}: ${err.message}`;
      throw err;
    }
    console.log(`  ${archivo} cargado (${i + 1} de ${SCRIPTS.length})`);
  }
}

// Cada prueba es un bloque BEGIN … ROLLBACK precedido por «debe fallar» o «debe funcionar».
async function probar(c) {
  let mal = 0;
  const bloques = leer("10_pruebas.sql").split(/^ROLLBACK;$/m).slice(0, -1);
  for (const bloque of bloques) {
    const [, titulo] = bloque.match(/^-- (debe .*)$/m);
    const esperado = titulo.match(/^debe fallar: \S+ \((.*)\)$/)?.[1];
    const error = await c.query(bloque).then(() => null, (err) => err.message);
    await c.query("ROLLBACK");
    const bien = esperado ? error?.includes(esperado) : error === null;
    if (!bien) mal++;
    if (!bien) console.error(`  MAL  ${titulo}\n       resultado: ${error ?? "no falló"}`);
  }
  console.log(`Pruebas: ${bloques.length - mal} de ${bloques.length} correctas.`);
  if (mal) process.exitCode = 1;
}

try {
  await crearBase();
  const c = await conectar(destino);
  await c.query("SET client_min_messages = warning");
  await cargar(c);
  // La cuenta de la aplicación toma la contraseña de DATABASE_URL.
  if (decodeURIComponent(app.username) === "u_app") {
    await c.query(`ALTER USER u_app WITH PASSWORD ${c.escapeLiteral(decodeURIComponent(app.password))}`);
  }
  if (process.argv.includes("--con-pruebas")) await probar(c);
  await c.end();
} catch (err) {
  console.error(`Error: ${err.message || err.code}`);
  if (err.code === "28P01") console.error("Contraseña rechazada: revisa DATABASE_ADMIN_URL en web/.env.");
  if (err.code === "ECONNREFUSED") console.error("No hay servidor en ese puerto: revisa que PostgreSQL esté encendido.");
  process.exit(1);
}
