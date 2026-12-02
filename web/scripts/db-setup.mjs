// Crea la base (si no existe) y aplica db/schema.sql y db/seed.sql.
// Uso: npm run db:setup  (lee DATABASE_URL de .env.local)
import { readFile } from "node:fs/promises";
import pg from "pg";

const url = process.env.DATABASE_URL;
if (!url) {
  console.error("Falta DATABASE_URL en .env.local (ver .env.example).");
  process.exit(1);
}

const target = new URL(url);
const dbName = decodeURIComponent(target.pathname.slice(1));
if (!/^[a-z_][a-z0-9_]*$/.test(dbName)) {
  console.error(`Nombre de base no válido: "${dbName}" (usa snake_case).`);
  process.exit(1);
}

const admin = new URL(url);
admin.pathname = "/postgres";

async function run() {
  const adminClient = new pg.Client({ connectionString: admin.toString() });
  await adminClient.connect();
  const { rowCount } = await adminClient.query("select 1 from pg_database where datname = $1", [dbName]);
  if (rowCount === 0) {
    // CREATE DATABASE no admite parámetros; el nombre ya se validó arriba.
    await adminClient.query(`create database "${dbName}"`);
    console.log(`Base "${dbName}" creada.`);
  } else {
    console.log(`Base "${dbName}" ya existía.`);
  }
  await adminClient.end();

  const client = new pg.Client({ connectionString: url });
  await client.connect();
  for (const file of ["db/schema.sql", "db/seed.sql"]) {
    await client.query(await readFile(file, "utf8"));
    console.log(`Aplicado ${file}.`);
  }
  const { rows } = await client.query("select count(*)::int as n from items");
  console.log(`items: ${rows[0].n} filas.`);
  await client.end();
}

run().catch((err) => {
  console.error(`Error: ${err.message}`);
  if (err.code === "28P01") console.error("Autenticación fallida: pon la contraseña de postgres en DATABASE_URL de .env.local.");
  if (err.code === "ECONNREFUSED") console.error("No hay servidor en ese puerto: revisa que el servicio de PostgreSQL esté encendido.");
  process.exit(1);
});
