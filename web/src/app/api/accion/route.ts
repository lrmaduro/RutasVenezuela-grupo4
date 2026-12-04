import { NextResponse } from "next/server";
import { AccionError, ejecutarAccion } from "@/lib/acciones";

export const dynamic = "force-dynamic";

// Ejecuta una acción de escritura por nombre (lista cerrada en lib/acciones.ts).
export async function POST(req: Request) {
  const body = (await req.json().catch(() => null)) as {
    op?: unknown;
    actor?: unknown;
    datos?: unknown;
  } | null;
  if (!body || typeof body.op !== "string")
    return NextResponse.json({ ok: false, error: "Petición no válida." }, { status: 400 });
  const datos =
    body.datos && typeof body.datos === "object" ? (body.datos as Record<string, unknown>) : {};
  try {
    return NextResponse.json({
      ok: true,
      ...((await ejecutarAccion(body.op, datos, body.actor)) as object),
    });
  } catch (err) {
    if (err instanceof AccionError)
      return NextResponse.json({ ok: false, error: err.message }, { status: 422 });
    console.error(`accion ${body.op}:`, err instanceof Error ? err.message : err);
    return NextResponse.json(
      { ok: false, error: "Error inesperado al guardar en la base." },
      { status: 500 },
    );
  }
}
