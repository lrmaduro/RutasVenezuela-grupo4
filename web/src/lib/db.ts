import "server-only";
import { Pool, type PoolClient, type QueryResultRow } from "pg";

const globalForDb = globalThis as unknown as { pgPool?: Pool };

function createPool(): Pool {
  const connectionString = process.env.DATABASE_URL;
  if (!connectionString) {
    throw new Error("Falta DATABASE_URL: defínela en .env.local (ver .env.example).");
  }
  return new Pool({ connectionString });
}

export const pool: Pool = globalForDb.pgPool ?? createPool();

if (process.env.NODE_ENV !== "production") {
  globalForDb.pgPool = pool;
}

export async function query<T extends QueryResultRow = QueryResultRow>(
  text: string,
  params?: unknown[],
): Promise<T[]> {
  const result = await pool.query<T>(text, params);
  return result.rows;
}

export type Tx = {
  query<T extends QueryResultRow = QueryResultRow>(text: string, params?: unknown[]): Promise<T[]>;
};

// Ejecuta fn dentro de una transacción. Los triggers diferidos del proyecto
// (cardinalidades mínimas) se comprueban en el COMMIT.
export async function withTransaction<R>(fn: (tx: Tx) => Promise<R>): Promise<R> {
  const client: PoolClient = await pool.connect();
  const tx: Tx = {
    async query<T extends QueryResultRow = QueryResultRow>(text: string, params?: unknown[]) {
      return (await client.query<T>(text, params)).rows;
    },
  };
  try {
    await client.query("begin");
    const out = await fn(tx);
    await client.query("commit");
    return out;
  } catch (err) {
    await client.query("rollback").catch(() => {});
    throw err;
  } finally {
    client.release();
  }
}
