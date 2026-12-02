// Sale con 0 si la base responde a "select 1"; 1 si no.
import pg from "pg";

const url = process.env.DATABASE_URL;
if (!url) {
  console.error("Falta DATABASE_URL en .env.local.");
  process.exit(1);
}
const client = new pg.Client({ connectionString: url });
try {
  await client.connect();
  await client.query("select 1");
  console.log("ok: la base responde.");
  await client.end();
  process.exit(0);
} catch (err) {
  console.error(`fallo: ${err.message}`);
  process.exit(1);
}
