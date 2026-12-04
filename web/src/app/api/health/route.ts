import { NextResponse } from "next/server";
import { query } from "@/lib/db";

export const dynamic = "force-dynamic";

export async function GET() {
  try {
    const [r] = await query<{ hora: string; hitos: number; rutas: number }>(
      "select now() as hora, (select count(*) from hito)::int as hitos, (select count(*) from ruta)::int as rutas",
    );
    return NextResponse.json({ ok: true, ...r });
  } catch (err) {
    console.error("health:", err instanceof Error ? err.message : err);
    return NextResponse.json(
      { ok: false, error: "no se pudo conectar a la base" },
      { status: 500 },
    );
  }
}
