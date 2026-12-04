import "server-only";
import { query, withTransaction, type Tx } from "./db";
import { cargarActor, hashContrasena, iniciarSesion, type Actor, type Rol } from "./actor";
import { credencialPorCodigo, perfil } from "./datos";

// Escrituras de la aplicación. El navegador solo elige el nombre de la acción y
// manda los valores; cada acción ejecuta SQL fijo y parametrizado o llama a los
// procedimientos del proyecto (sp_*). Las reglas de negocio las aplica la base
// (CHECK, FK, triggers diferidos); sus mensajes vuelven tal cual al usuario.

export class AccionError extends Error {}
const fallo = (msg: string): never => {
  throw new AccionError(msg);
};

type P = Record<string, unknown>;
const str = (p: P, k: string, opcional = false): string => {
  const v = p[k];
  if (typeof v === "string" && v.trim()) return v.trim();
  if (opcional) return "";
  return fallo(`Falta el dato «${k}».`);
};
const strs = (p: P, k: string): string[] =>
  Array.isArray(p[k])
    ? (p[k] as unknown[]).filter((x): x is string => typeof x === "string" && !!x.trim())
    : [];
const numero = (p: P, k: string, opcional = false): number | null => {
  const v = p[k];
  if ((v === "" || v == null) && opcional) return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : fallo(`El dato «${k}» debe ser un número.`);
};
const partes = (clave: string, n: number) => {
  const a = clave.split("|");
  return a.length === n && a.every(Boolean) ? a : fallo("Clave no válida.");
};
const low = (s: string) => s.toLowerCase();

function exigir(actor: Actor | null, ...roles: Rol[]): Actor {
  if (!actor) return fallo("Inicia sesión para hacer esto.");
  if (roles.length && !roles.includes(actor.rol))
    return fallo("Tu tipo de cuenta no puede hacer esta acción.");
  return actor;
}

async function siguienteCodigo(tx: Tx, tabla: "evaluacion" | "credencial", prefijo: string) {
  const col = tabla === "evaluacion" ? "codigo_resena" : "codigo_verificacion";
  const [r] = await tx.query<{ n: number }>(
    `select coalesce(max(nullif(regexp_replace(${col}, '\\D', '', 'g'), '')::bigint), 0)::bigint + 1 as n from ${tabla} where ${col} like $1`,
    [prefijo + "%"],
  );
  return prefijo + String(r.n).slice(-4).padStart(4, "0");
}

type Accion = (p: P, actor: Actor | null) => Promise<unknown>;

const ACCIONES: Record<string, Accion> = {
  /* ---------- Sesión ---------- */
  async login(p) {
    const r = await iniciarSesion(str(p, "rol") as Rol, str(p, "id"), str(p, "pw"));
    return typeof r === "string" ? fallo(r) : { actor: r };
  },
  // Entrada sin contraseña con la primera cuenta del rol (solo para desarrollo local).
  async demo(p) {
    const rol = str(p, "rol") as Rol;
    const sql: Record<Rol, string> = {
      visitante:
        "select tipo_documento a, numero_documento b from visitante order by numero_documento limit 1",
      guia: "select num_registro_turistico a, codigo_licencia b from guia order by 1 limit 1",
      comercio: "select rif a, null b from comercio order by razon_social limit 1",
      ente: "select rif_institucional a, null b from institucion order by denominacion_oficial limit 1",
    };
    if (!sql[rol]) fallo("Rol no válido.");
    const [r] = await query<{ a: string; b: string | null }>(sql[rol]);
    if (!r) fallo("No hay cuentas de ese tipo en la base.");
    return { actor: await cargarActor({ rol, id: [r.a, r.b].filter((x): x is string => !!x) }) };
  },
  async registrarVisitante(p) {
    const tipo = str(p, "tipo"),
      numDoc = str(p, "num"),
      pw = str(p, "pw");
    if (pw.length < 6) fallo("La contraseña debe tener al menos 6 caracteres.");
    await withTransaction(async (tx) => {
      const [g] = await tx.query<{ id: number }>(
        "insert into generador default values returning id_generador as id",
      );
      await tx.query(
        `insert into visitante (tipo_documento, numero_documento, primer_nombre, primer_apellido, contrasena, idioma_nativo, id_generador)
         values ($1, $2, $3, $4, $5, $6, $7)`,
        [
          tipo,
          numDoc,
          str(p, "nombre", true) || null,
          str(p, "apellido", true) || null,
          await hashContrasena(pw),
          str(p, "idioma"),
          g.id,
        ],
      );
    });
    return { actor: await cargarActor({ rol: "visitante", id: [tipo, numDoc] }) };
  },

  /* ---------- Territorio ---------- */
  async terrAdd(p, a) {
    exigir(a, "ente");
    const k = str(p, "k"),
      e = str(p, "e"),
      m = str(p, "m", true),
      par = str(p, "p", true);
    await withTransaction(async (tx) => {
      if (k === "e") await tx.query("insert into estado (nombre) values ($1)", [e]);
      if (k === "e" || k === "m") {
        if (!m) fallo("Indica el primer municipio: todo estado tiene al menos uno.");
        await tx.query("insert into municipio (nombre_estado, nombre) values ($1, $2)", [e, m]);
        if (!par) fallo("Indica la primera parroquia: todo municipio tiene al menos una.");
      }
      if (par)
        await tx.query(
          "insert into parroquia (nombre_estado, nombre_municipio, nombre) values ($1, $2, $3)",
          [e, m, par],
        );
    });
    return { ok: true };
  },
  async terrRename(p, a) {
    exigir(a, "ente");
    const k = str(p, "k"),
      e = str(p, "e"),
      m = str(p, "m", true),
      viejo = str(p, "viejo"),
      nuevo = str(p, "nuevo");
    const sql = {
      e: ["update estado set nombre = $1 where nombre = $2", [nuevo, viejo]],
      m: [
        "update municipio set nombre = $1 where nombre_estado = $2 and nombre = $3",
        [nuevo, e, viejo],
      ],
      p: [
        "update parroquia set nombre = $1 where nombre_estado = $2 and nombre_municipio = $3 and nombre = $4",
        [nuevo, e, m, viejo],
      ],
    }[k] as [string, unknown[]] | undefined;
    if (!sql) fallo("Nivel no válido.");
    await withTransaction((tx) => tx.query(sql![0], sql![1]));
    return { ok: true };
  },
  async terrDel(p, a) {
    exigir(a, "ente");
    const k = str(p, "k"),
      e = str(p, "e", k === "e"),
      m = str(p, "m", true),
      n = str(p, "n");
    if (!["e", "m", "p"].includes(k)) fallo("Nivel no válido.");
    // Un estado o municipio sin hitos ni vías se borra junto con sus niveles inferiores
    // (las FK no tienen cascada y los triggers diferidos exigen al menos un hijo).
    await withTransaction(async (tx) => {
      if (k === "e") {
        await tx.query("delete from parroquia where nombre_estado = $1", [n]);
        await tx.query("delete from municipio where nombre_estado = $1", [n]);
        await tx.query("delete from estado where nombre = $1", [n]);
      } else if (k === "m") {
        await tx.query("delete from parroquia where nombre_estado = $1 and nombre_municipio = $2", [
          e,
          n,
        ]);
        await tx.query("delete from municipio where nombre_estado = $1 and nombre = $2", [e, n]);
      } else {
        await tx.query(
          "delete from parroquia where nombre_estado = $1 and nombre_municipio = $2 and nombre = $3",
          [e, m, n],
        );
      }
    });
    return { ok: true };
  },

  /* ---------- Red de vías ---------- */
  async viaSave(p, a) {
    exigir(a, "ente");
    const e = str(p, "e"),
      m = str(p, "m"),
      n = str(p, "n"),
      modos = strs(p, "modos"),
      tri = strs(p, "tri");
    const orig = strs(p, "orig");
    await withTransaction(async (tx) => {
      const vals = [
        e,
        m,
        n,
        str(p, "tipo", true) || null,
        str(p, "terreno", true) || null,
        low(str(p, "st")),
      ];
      if (orig.length === 3) {
        const r = await tx.query(
          `update via set nombre_estado = $1, nombre_municipio = $2, nombre = $3, tipo_via = $4, condicion_terreno = $5, estado_habilitacion = $6
            where (nombre_estado, nombre_municipio, nombre) = ($7, $8, $9) returning 1`,
          [...vals, ...orig],
        );
        if (!r.length) fallo("La vía ya no existe.");
        await tx.query(
          "delete from permite where (via_estado, via_municipio, via_nombre) = ($1, $2, $3)",
          [e, m, n],
        );
        await tx.query(
          "delete from via_tridimensionalidad where (via_estado, via_municipio, via_nombre) = ($1, $2, $3)",
          [e, m, n],
        );
      } else {
        await tx.query(
          `insert into via (nombre_estado, nombre_municipio, nombre, tipo_via, condicion_terreno, estado_habilitacion) values ($1, $2, $3, $4, $5, $6)`,
          vals,
        );
      }
      for (const mo of modos)
        await tx.query("insert into permite values ($1, $2, $3, $4)", [e, m, n, mo]);
      for (const t of tri)
        await tx.query("insert into via_tridimensionalidad values ($1, $2, $3, $4)", [e, m, n, t]);
    });
    return { ok: true };
  },
  async viaDel(p, a) {
    exigir(a, "ente");
    await withTransaction((tx) =>
      tx.query("delete from via where (nombre_estado, nombre_municipio, nombre) = ($1, $2, $3)", [
        str(p, "e"),
        str(p, "m"),
        str(p, "n"),
      ]),
    );
    return { ok: true };
  },

  /* ---------- Catálogos (modalidad e idioma) ---------- */
  async catAdd(p, a) {
    exigir(a, "ente");
    const t = str(p, "k") === "m" ? "modalidad" : "idioma";
    await query(`insert into ${t} (nombre) values ($1)`, [low(str(p, "n"))]);
    return { ok: true };
  },
  async catRename(p, a) {
    exigir(a, "ente");
    const t = str(p, "k") === "m" ? "modalidad" : "idioma";
    await query(`update ${t} set nombre = $1 where nombre = $2`, [
      low(str(p, "nuevo")),
      str(p, "viejo"),
    ]);
    return { ok: true };
  },
  async catDel(p, a) {
    exigir(a, "ente");
    const t = str(p, "k") === "m" ? "modalidad" : "idioma";
    await query(`delete from ${t} where nombre = $1`, [str(p, "n")]);
    return { ok: true };
  },

  /* ---------- Servicios del comercio ---------- */
  async srvSave(p, a) {
    const act = exigir(a, "comercio");
    const n = str(p, "n"),
      tip = str(p, "tip"),
      orig = str(p, "orig", true);
    if (orig)
      await query(
        "update servicio set nombre = $1, tipologia = $2 where rif_comercio = $3 and nombre = $4",
        [n, tip, act.id[0], orig],
      );
    else
      await query("insert into servicio (rif_comercio, nombre, tipologia) values ($1, $2, $3)", [
        act.id[0],
        n,
        tip,
      ]);
    return { ok: true };
  },
  async srvDel(p, a) {
    const act = exigir(a, "comercio");
    await query("delete from servicio where rif_comercio = $1 and nombre = $2", [
      act.id[0],
      str(p, "n"),
    ]);
    return { ok: true };
  },

  /* ---------- Historial de recorridos ---------- */
  async histAdd(p, a) {
    const act = exigir(a, "visitante");
    const [tipo, clave] = [str(p, "tipo"), str(p, "clave")],
      fh = str(p, "fh");
    await withTransaction(async (tx) => {
      if (tipo === "R")
        await tx.query("call sp_registrar_recorrido($1, $2, $3, $4, $5, $6::timestamp)", [
          ...act.id.slice(0, 2),
          ...partes(clave, 3),
          fh,
        ]);
      else
        await tx.query("call sp_registrar_paso($1, $2, $3, $4, $5, $6, $7::timestamp)", [
          ...act.id.slice(0, 2),
          ...partes(clave, 4),
          fh,
        ]);
    });
    return { ok: true };
  },
  async histEdit(p, a) {
    const act = exigir(a, "visitante");
    const [tipo, clave, raw] = JSON.parse(str(p, "id")) as [string, string, string];
    const fh = str(p, "fh");
    await withTransaction(async (tx) => {
      if (tipo === "R")
        await tx.query(
          `update realiza_fecha_hora set fecha_hora = $7::timestamp
          where (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre, fecha_hora) = ($1, $2, $3, $4, $5, $6::timestamp)`,
          [...act.id.slice(0, 2), ...partes(clave, 3), raw, fh],
        );
      else
        await tx.query(
          `update registra_fecha_hora set fecha_hora = $8::timestamp
          where (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre, fecha_hora) = ($1, $2, $3, $4, $5, $6, $7::timestamp)`,
          [...act.id.slice(0, 2), ...partes(clave, 4), raw, fh],
        );
    });
    return { ok: true };
  },
  async histDel(p, a) {
    const act = exigir(a, "visitante");
    const [tipo, clave, raw] = JSON.parse(str(p, "id")) as [string, string, string];
    const quien = act.id.slice(0, 2);
    await withTransaction(async (tx) => {
      if (tipo === "R") {
        const k = [...quien, ...partes(clave, 3)];
        await tx.query(
          `delete from realiza_fecha_hora where (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre, fecha_hora) = ($1, $2, $3, $4, $5, $6::timestamp)`,
          [...k, raw],
        );
        // Sin fechas, el recorrido deja de existir (RR-24: realiza tiene al menos una fecha).
        await tx.query(
          `delete from realiza r where (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre) = ($1, $2, $3, $4, $5)
            and not exists (select 1 from realiza_fecha_hora x where (x.tipo_doc_visitante, x.num_doc_visitante, x.ruta_estado, x.ruta_municipio, x.ruta_nombre) = ($1, $2, $3, $4, $5))`,
          k,
        );
      } else {
        const k = [...quien, ...partes(clave, 4)];
        await tx.query(
          `delete from registra_fecha_hora where (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre, fecha_hora) = ($1, $2, $3, $4, $5, $6, $7::timestamp)`,
          [...k, raw],
        );
        await tx.query(
          `delete from registra r where (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre) = ($1, $2, $3, $4, $5, $6)
            and not exists (select 1 from registra_fecha_hora x where (x.tipo_doc_visitante, x.num_doc_visitante, x.hito_estado, x.hito_municipio, x.hito_parroquia, x.hito_nombre) = ($1, $2, $3, $4, $5, $6))`,
          k,
        );
      }
    });
    return { ok: true };
  },

  /* ---------- Reseñas (evaluaciones) ---------- */
  async resena(p, a) {
    const act = exigir(a, "visitante");
    const destino = str(p, "destino"),
      cal = numero(p, "cal"),
      seg = numero(p, "seg"),
      op = str(p, "op");
    await withTransaction(async (tx) => {
      const codigo = await siguienteCodigo(tx, "evaluacion", "RES-");
      const ruta = destino.startsWith("R:") ? partes(destino.slice(2), 3) : [null, null, null];
      const hito = destino.startsWith("H:")
        ? partes(destino.slice(2), 4)
        : [null, null, null, null];
      await tx.query(
        "call sp_registrar_evaluacion($1, $2, $3, $4::smallint, $5::smallint, $6, $7, $8, $9, $10, $11, $12, $13)",
        [codigo, ...act.id.slice(0, 2), cal, seg, op, ...ruta, ...hito],
      );
    });
    return { ok: true };
  },

  /* ---------- Incidencias ---------- */
  async incAdd(p, a) {
    const act = exigir(a, "visitante", "guia", "ente");
    if (act.gen == null) fallo("Tu cuenta no está registrada como generadora de alertas.");
    const esHito = str(p, "tipo") === "Hito",
      clave = str(p, "clave");
    const narr = [str(p, "tipoInc", true), str(p, "narr")].filter(Boolean).join(": ");
    const ente = act.rol === "ente";
    const hito = esHito ? partes(clave, 4) : [null, null, null, null];
    const via = esHito ? [null, null, null] : partes(clave, 3);
    const tramo = esHito
      ? [null, null, null, null]
      : ["ti_lat", "ti_lon", "tf_lat", "tf_lon"].map((k) => numero(p, k));
    const [r] = await withTransaction((tx) =>
      tx.query<{ n: number }>(
        `insert into incidencia (fecha_hora_deteccion, fecha_estimada_resolucion, narrativa, estado, severidad, id_generador,
                               hito_estado, hito_municipio, hito_parroquia, hito_nombre, via_estado, via_municipio, via_nombre,
                               tramo_inicio_latitud, tramo_inicio_longitud, tramo_fin_latitud, tramo_fin_longitud, rif_verifica)
       values ($1::timestamp, $2::date, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, $18) returning numero_reporte n`,
        [
          str(p, "det"),
          str(p, "res"),
          narr,
          ente ? "activo" : "preliminar",
          low(str(p, "sev")),
          act.gen,
          ...hito,
          ...via,
          ...tramo,
          ente ? act.id[0] : null,
        ],
      ),
    );
    return { numero: r.n };
  },
  async incVerify(p, a) {
    const act = exigir(a, "ente");
    await withTransaction((tx) =>
      tx.query("call sp_verificar_incidencia($1, $2, $3)", [
        numero(p, "num"),
        act.id[0],
        low(str(p, "sev")),
      ]),
    );
    return { ok: true };
  },
  async incReject(p, a) {
    exigir(a, "ente");
    const r = await query(
      "delete from incidencia where numero_reporte = $1 and estado = 'preliminar' returning 1",
      [numero(p, "num")],
    );
    if (!r.length) fallo("Solo se pueden descartar reportes preliminares.");
    return { ok: true };
  },
  async incExtend(p, a) {
    const act = exigir(a, "ente");
    await withTransaction((tx) =>
      tx.query(
        `update incidencia set fecha_prorroga = coalesce(fecha_prorroga, fecha_estimada_resolucion) + 7, severidad = $3,
              justificacion = coalesce(justificacion, '') || case when justificacion is null then '' else ' · ' end || 'Prórroga de 7 días otorgada por ' || $2
        where numero_reporte = $1 and estado = 'activo'`,
        [numero(p, "num"), act.label, low(str(p, "sev"))],
      ),
    );
    return { ok: true };
  },
  async incClose(p, a) {
    const act = exigir(a, "ente");
    await withTransaction((tx) =>
      tx.query("call sp_resolver_incidencia($1, $2)", [numero(p, "num"), act.id[0]]),
    );
    return { ok: true };
  },

  /* ---------- Credenciales ---------- */
  async credEmit(p, a) {
    const act = exigir(a, "visitante");
    const destino = str(p, "destino"),
      fh = `${str(p, "fecha")} ${str(p, "hora")}`;
    const hito = destino.startsWith("H:") ? partes(destino.slice(2), 4) : [null, null, null, null];
    const serv = destino.startsWith("S:") ? partes(destino.slice(2), 2) : [null, null];
    const codigo = await withTransaction(async (tx) => {
      const c = await siguienteCodigo(tx, "credencial", `CRD-${fh.slice(0, 4)}-`);
      await tx.query(
        `insert into credencial (codigo_verificacion, fecha_hora_visita, monto_abonado, cantidad_beneficiarios, estado, tipo_doc_visitante, num_doc_visitante,
                                 hito_estado, hito_municipio, hito_parroquia, hito_nombre, rif_comercio, nombre_servicio, id_validador)
         values ($1, $2::timestamp, $3, $4, 'emitido', $5, $6, $7, $8, $9, $10, $11, $12, $13)`,
        [
          c,
          fh,
          numero(p, "monto", true) ?? 0,
          numero(p, "ben"),
          ...act.id.slice(0, 2),
          ...hito,
          ...serv,
          numero(p, "validador"),
        ],
      );
      return c;
    });
    return { codigo };
  },
  async credCancel(p, a) {
    const act = exigir(a, "visitante");
    const r = await query(
      `update credencial set estado = 'cancelado' where codigo_verificacion = $1 and estado = 'emitido'
                            and (tipo_doc_visitante, num_doc_visitante) = ($2, $3) returning 1`,
      [str(p, "c"), ...act.id.slice(0, 2)],
    );
    if (!r.length) fallo("Solo puedes cancelar tus credenciales en estado emitido.");
    return { ok: true };
  },
  async credValidate(p) {
    const codigo = str(p, "c").toUpperCase();
    // La base solo admite el canje el mismo día de la visita (ck_credencial_fecha_canje).
    const [v] = await query<{ canjeable: boolean }>(
      "select canjeable and fecha_hora_visita::date = current_date as canjeable from fn_c07_validar_credencial($1)",
      [codigo],
    );
    return { cred: await credencialPorCodigo(codigo), canjeable: !!v?.canjeable };
  },
  async credRedeem(p, a) {
    exigir(a);
    const codigo = str(p, "c");
    await withTransaction((tx) => tx.query("call sp_canjear_credencial($1)", [codigo]));
    return { cred: await credencialPorCodigo(codigo) };
  },

  /* ---------- Experiencias ---------- */
  async expPub(p, a) {
    const act = exigir(a, "comercio", "guia");
    const ruta = partes(str(p, "ruta"), 3);
    const rif = act.rol === "comercio" ? act.id[0] : str(p, "comercio");
    const guia = act.rol === "guia" ? act.id.slice(0, 2) : partes(str(p, "guia"), 2);
    const t = str(p, "t"),
      ini = str(p, "ini");
    await withTransaction(async (tx) => {
      await tx.query(
        `insert into experiencia (titulo, fecha_activacion, descripcion, precio_total, cupo_maximo, porcentaje_descuento, fecha_vencimiento, codigo_promocional,
                                  rif_comercio, guia_registro, guia_licencia, ruta_estado, ruta_municipio, ruta_nombre)
         values ($1, $2::date, $3, $4, $5, $6, $7::date, $8, $9, $10, $11, $12, $13, $14)`,
        [
          t,
          ini,
          str(p, "d", true) || null,
          numero(p, "precio"),
          numero(p, "cupo"),
          numero(p, "desc"),
          str(p, "fin"),
          str(p, "code", true) || null,
          rif,
          ...guia,
          ...ruta,
        ],
      );
      // RR-32 y RR-33: la experiencia incluye los hitos de su ruta.
      await tx.query(
        `insert into incluye select $1, $2::date, hito_estado, hito_municipio, hito_parroquia, hito_nombre
           from incluye_hito where (ruta_estado, ruta_municipio, ruta_nombre) = ($3, $4, $5)`,
        [t, ini, ...ruta],
      );
    });
    return { ok: true };
  },
  async expReserve(p, a) {
    const act = exigir(a, "visitante");
    const [t, ini] = str(p, "id").split("|");
    const ben = numero(p, "ben")!,
      fecha = str(p, "fecha");
    const codigo = await withTransaction(async (tx) => {
      const [x] = await tx.query<Record<string, unknown>>(
        `select e.precio_total::float8 precio, coalesce(e.porcentaje_descuento, 0)::float8 descu, coalesce(c.id_validador, g.id_validador) val,
                (select array[hito_estado, hito_municipio, hito_parroquia, hito_nombre] from incluye i
                  where (i.exp_titulo, i.exp_fecha_activacion) = (e.titulo, e.fecha_activacion) limit 1) hito,
                (select array[rif_comercio, nombre_servicio] from integra s
                  where (s.exp_titulo, s.exp_fecha_activacion) = (e.titulo, e.fecha_activacion) limit 1) serv
           from experiencia e join comercio c on c.rif = e.rif_comercio
           join guia g on (g.num_registro_turistico, g.codigo_licencia) = (e.guia_registro, e.guia_licencia)
          where e.titulo = $1 and e.fecha_activacion = $2::date`,
        [t, ini],
      );
      if (!x) fallo("La experiencia ya no existe.");
      if (x.val == null)
        fallo("El comercio y el guía de esta experiencia no validan credenciales.");
      const hito = (x.hito as string[] | null) ?? [null, null, null, null];
      const serv = x.hito
        ? [null, null]
        : ((x.serv as string[] | null) ?? fallo("La experiencia no incluye hitos ni servicios."));
      const c = await siguienteCodigo(tx, "credencial", `CRD-${fecha.slice(0, 4)}-`);
      const monto =
        Math.round(Number(x.precio ?? 0) * (1 - Number(x.descu) / 100) * ben * 100) / 100;
      await tx.query(
        `insert into credencial (codigo_verificacion, fecha_hora_visita, monto_abonado, cantidad_beneficiarios, estado, tipo_doc_visitante, num_doc_visitante,
                                 hito_estado, hito_municipio, hito_parroquia, hito_nombre, rif_comercio, nombre_servicio, id_validador)
         values ($1, $2::timestamp, $3, $4, 'emitido', $5, $6, $7, $8, $9, $10, $11, $12, $13)`,
        [c, `${fecha} 10:00`, monto, ben, ...act.id.slice(0, 2), ...hito, ...serv, x.val],
      );
      return c;
    });
    return { codigo };
  },

  /* ---------- Rutas dinámicas ---------- */
  async rutaSave(p, a) {
    const act = exigir(a, "visitante");
    const nombre = str(p, "nombre"),
      hitos = strs(p, "hitos"),
      modos = strs(p, "modos");
    if (hitos.length < 2) fallo("Una ruta necesita al menos dos hitos.");
    // El origen de la ruta es el municipio de su primer hito (CHECK de incluye_hito).
    const [e, m] = partes(hitos[0], 4);
    if (!modos.length) fallo("Elige al menos un medio de transporte.");
    const min = numero(p, "min", true);
    await withTransaction(async (tx) => {
      await tx.query(
        `insert into ruta (nombre_estado, nombre_municipio, nombre, duracion_estimada, mejor_horario_inicio) values ($1, $2, $3, $4 * interval '1 minute', $5::time)`,
        [e, m, nombre, min && min > 0 ? Math.round(min) : null, str(p, "hora", true) || null],
      );
      await tx.query("insert into dinamica values ($1, $2, $3, $4, $5)", [
        e,
        m,
        nombre,
        ...act.id.slice(0, 2),
      ]);
      for (const mo of modos)
        await tx.query("insert into prefiere values ($1, $2, $3, $4)", [e, m, nombre, mo]);
      for (const [i, k] of hitos.entries())
        await tx.query("insert into incluye_hito values ($1, $2, $3, $4, $5, $6, $7, $8)", [
          e,
          m,
          nombre,
          ...partes(k, 4),
          i + 1,
        ]);
      // RR-19: transcurre por las vías de los municipios de sus hitos. RR-50: toma las categorías de sus hitos.
      const v = await tx.query(
        `insert into transcurrido select distinct $1, $2, $3, v.nombre_estado, v.nombre_municipio, v.nombre
           from via v join incluye_hito i on (i.hito_estado, i.hito_municipio) = (v.nombre_estado, v.nombre_municipio)
          where (i.ruta_estado, i.ruta_municipio, i.ruta_nombre) = ($1, $2, $3) returning 1`,
        [e, m, nombre],
      );
      if (!v.length)
        fallo(
          "No hay vías registradas en los municipios de esos hitos: la ruta debe transcurrir por al menos una.",
        );
      const c = await tx.query(
        `insert into categoriza select distinct $1, $2, $3, c.nombre_categoria
           from clasificado_en c join incluye_hito i on (i.hito_estado, i.hito_municipio, i.hito_parroquia, i.hito_nombre) = (c.hito_estado, c.hito_municipio, c.hito_parroquia, c.hito_nombre)
          where (i.ruta_estado, i.ruta_municipio, i.ruta_nombre) = ($1, $2, $3) returning 1`,
        [e, m, nombre],
      );
      if (!c.length) fallo("Los hitos elegidos no tienen categoría.");
    });
    return { ok: true };
  },

  /* ---------- Perfil ---------- */
  async perfilSave(p, a) {
    const act = exigir(a);
    const pw = str(p, "pw", true);
    const v = (k: string) => str(p, k, true) || null;
    await withTransaction(async (tx) => {
      const hash = pw ? await hashContrasena(pw) : null;
      if (act.rol === "visitante") {
        await tx.query(
          `update visitante set primer_nombre = $3, segundo_nombre = $4, primer_apellido = $5, segundo_apellido = $6, pais_origen = $7,
                          telefono_emergencia = $8, grupo_sanguineo = $9, idioma_nativo = $10, contrasena = coalesce($11, contrasena)
                        where tipo_documento = $1 and numero_documento = $2`,
          [
            ...act.id.slice(0, 2),
            v("pn"),
            v("sn"),
            v("pa"),
            v("sa"),
            v("pais"),
            v("tel"),
            v("gs"),
            str(p, "idioma"),
            hash,
          ],
        );
        await tx.query(
          "delete from visitante_accesibilidad where tipo_documento = $1 and numero_documento = $2",
          act.id.slice(0, 2),
        );
        for (const x of strs(p, "acc"))
          await tx.query("insert into visitante_accesibilidad values ($1, $2, $3)", [
            ...act.id.slice(0, 2),
            x,
          ]);
      } else if (act.rol === "guia") {
        await tx.query(
          `update guia set acreditacion = $3, anios_trayectoria = $4, tarifa_horaria = $5, zona_asignada = $6, contrasena = coalesce($7, contrasena)
                        where num_registro_turistico = $1 and codigo_licencia = $2`,
          [
            ...act.id.slice(0, 2),
            v("acred"),
            numero(p, "anos", true),
            numero(p, "tarifa", true),
            v("zona"),
            hash,
          ],
        );
        await tx.query(
          "delete from guia_especialidad where guia_registro = $1 and guia_licencia = $2",
          act.id.slice(0, 2),
        );
        for (const x of strs(p, "esp"))
          await tx.query("insert into guia_especialidad values ($1, $2, $3)", [
            ...act.id.slice(0, 2),
            x,
          ]);
        await tx.query(
          "delete from domina where guia_registro = $1 and guia_licencia = $2",
          act.id.slice(0, 2),
        );
        for (const x of strs(p, "idi"))
          await tx.query("insert into domina values ($1, $2, $3)", [...act.id.slice(0, 2), x]);
      } else if (act.rol === "comercio") {
        await tx.query(
          `update comercio set razon_social = $2, categoria_comercial = $3, aforo = $4, permiso_sanitario = $5, hora_apertura = $6::time,
                          hora_cierre = $7::time, cuenta_bancaria = $8, contrasena = coalesce($9, contrasena) where rif = $1`,
          [
            act.id[0],
            str(p, "razon"),
            v("cat"),
            numero(p, "aforo", true),
            v("permiso"),
            v("ha"),
            v("hc"),
            v("cuenta"),
            hash,
          ],
        );
      } else {
        await tx.query(
          `update institucion set denominacion_oficial = $2, nivel_territorial = $3, decreto_adscripcion = $4, enlace_primer_nombre = $5,
                          enlace_segundo_nombre = $6, enlace_primer_apellido = $7, enlace_segundo_apellido = $8, contrasena = coalesce($9, contrasena)
                        where rif_institucional = $1`,
          [
            act.id[0],
            str(p, "denom"),
            v("nivel"),
            v("decreto"),
            v("f1"),
            v("f2"),
            v("f3"),
            v("f4"),
            hash,
          ],
        );
      }
    });
    return { perfil: await perfil(act), actor: await cargarActor({ rol: act.rol, id: act.id }) };
  },
};

// Errores de la base que se pueden mostrar al usuario: reglas de negocio (RAISE
// EXCEPTION de los triggers y procedimientos) y violaciones de restricciones.
function mensajeDeBase(err: {
  code?: string;
  message?: string;
  constraint?: string;
}): string | null {
  const c = err.code ?? "";
  if (c === "P0001") return err.message ?? "Regla de negocio no cumplida.";
  if (c === "23505") return "Ya existe un registro con esos datos (clave repetida).";
  if (c === "23503")
    return "No se puede: otros registros dependen de este o hace referencia a uno que no existe.";
  if (c === "23514")
    return `Un valor no cumple una restricción de la base (${err.constraint ?? "CHECK"}).`;
  if (c === "23502") return "Falta un dato obligatorio.";
  if (c.startsWith("22")) return "Algún valor tiene un formato no válido (fecha, número u hora).";
  return null;
}

export async function ejecutarAccion(op: string, payload: P, actorRaw: unknown) {
  const fn = Object.prototype.hasOwnProperty.call(ACCIONES, op) ? ACCIONES[op] : undefined;
  if (!fn) throw new AccionError("Acción desconocida.");
  const actor = await cargarActor(actorRaw);
  try {
    return await fn(payload, actor);
  } catch (err) {
    if (err instanceof AccionError) throw err;
    const msg = mensajeDeBase(err as { code?: string });
    if (msg) throw new AccionError(msg);
    throw err;
  }
}
