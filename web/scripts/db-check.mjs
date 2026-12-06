// Comprueba que la base responde con la cuenta de la aplicación.
// Uso: npm run db:check     Autor: Mauricio
import pg from "pg";

const cliente = new pg.Client({ connectionString: process.env.DATABASE_URL });
try {
  if (!process.env.DATABASE_URL) throw new Error("falta DATABASE_URL en web/.env (ver .env.example)");
  await cliente.connect();
  const { rows } = await cliente.query("SELECT current_user AS cuenta, COUNT(*) AS rutas FROM va_ruta");
  console.log(`La base responde: cuenta ${rows[0].cuenta}, ${rows[0].rutas} rutas.`);
} catch (err) {
  console.error(`La base no responde: ${err.message || err.code}`);
  process.exitCode = 1;
}
await cliente.end().catch(() => {});
