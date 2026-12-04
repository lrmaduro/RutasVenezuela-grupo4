import { NextResponse } from "next/server";
import { cargarActor } from "@/lib/actor";
import { cargarDatos } from "@/lib/datos";

export const dynamic = "force-dynamic";

// Devuelve todos los datos que muestra la aplicación para el actor de la sesión.
export async function POST(req: Request) {
  try {
    const body = (await req.json().catch(() => ({}))) as { actor?: unknown };
    const actor = await cargarActor(body.actor);
    return NextResponse.json({ ok: true, actor, datos: await cargarDatos(actor) });
  } catch (err) {
    console.error("datos:", err instanceof Error ? err.message : err);
    return NextResponse.json(
      { ok: false, error: "No se pudieron leer los datos de la base." },
      { status: 500 },
    );
  }
}
