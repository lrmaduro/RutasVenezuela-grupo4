import { query } from "@/lib/db";

export const dynamic = "force-dynamic";

type Item = { id: string; nombre: string; creado_en: Date };

export default async function Home() {
  const items = await query<Item>("select id, nombre, creado_en from items order by nombre");
  return (
    <main style={{ padding: 24, fontFamily: "system-ui, sans-serif" }}>
      <h1>RutasVenezuela</h1>
      <p>{items.length} items en la base:</p>
      <ul>
        {items.map((item) => (
          <li key={item.id}>{item.nombre}</li>
        ))}
      </ul>
    </main>
  );
}
