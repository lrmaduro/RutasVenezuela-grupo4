import { NextResponse } from "next/server";
import { query } from "@/lib/db";

export const dynamic = "force-dynamic";

export async function GET() {
  try {
    const [{ hora }] = await query<{ hora: string }>("select now() as hora");
    const [{ items }] = await query<{ items: number }>("select count(*)::int as items from items");
    return NextResponse.json({ ok: true, hora, items });
  } catch (err) {
    console.error("health:", err instanceof Error ? err.message : err);
    return NextResponse.json({ ok: false, error: "no se pudo conectar a la base" }, { status: 500 });
  }
}
