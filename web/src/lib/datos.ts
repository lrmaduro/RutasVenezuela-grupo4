import "server-only";
import { query } from "./db";
import type { Actor } from "./actor";

// Todas las lecturas de la aplicación. Cada pantalla del front usa estos
// conjuntos; lo que depende de quién inició sesión se filtra con el actor.

const cap = (s: string | null | undefined) => (s ? s.charAt(0).toUpperCase() + s.slice(1) : "");
const num = (v: unknown) => (v == null ? null : Number(v));
// Condición de unión con un hito por su clave completa (estado, municipio, parroquia, nombre).
const HK = (a: string, h = "h") =>
  `(${a}.hito_estado, ${a}.hito_municipio, ${a}.hito_parroquia, ${a}.hito_nombre) = (${h}.nombre_estado, ${h}.nombre_municipio, ${h}.nombre_parroquia, ${h}.nombre)`;
const RK = (a: string, r = "r") =>
  `(${a}.ruta_estado, ${a}.ruta_municipio, ${a}.ruta_nombre) = (${r}.nombre_estado, ${r}.nombre_municipio, ${r}.nombre)`;
const VK = (a: string, v = "v") =>
  `(${a}.via_estado, ${a}.via_municipio, ${a}.via_nombre) = (${v}.nombre_estado, ${v}.nombre_municipio, ${v}.nombre)`;
const DIAS = `array['lunes','martes','miércoles','jueves','viernes','sábado','domingo']`;

type Row = Record<string, unknown>;

async function hitos() {
  const rows = await query<Row>(`
    select h.nombre_estado e, h.nombre_municipio m, h.nombre_parroquia p, h.nombre n,
           h.latitud::float8 lat, h.longitud::float8 lon, h.elevacion::float8 elev, h.estado_operativo op, h.libre_acceso acc,
           array(select c.nombre_categoria from clasificado_en c where ${HK("c")} order by 1) cat,
           (select string_agg(hv.dia_semana || ' ' || to_char(hv.hora_apertura, 'HH24:MI') || '–' || to_char(hv.hora_cierre, 'HH24:MI'), ' · '
                   order by array_position(${DIAS}, hv.dia_semana::text), hv.hora_apertura)
              from horario_visita hv where ${HK("hv")}) visita,
           (select json_agg(json_build_object('d', hv.dia_semana, 'a', to_char(hv.hora_apertura, 'HH24:MI'), 'c', to_char(hv.hora_cierre, 'HH24:MI')))
              from horario_visita hv where ${HK("hv")}) horario,
           array(select ev.nombre || coalesce(' · ' || to_char(ev.fecha_inicio, 'DD/MM/YYYY') || ' al ' || to_char(ev.fecha_fin, 'DD/MM/YYYY'), '')
                   from programa pr join evento ev on ev.nombre = pr.nombre_evento where ${HK("pr")} order by ev.fecha_inicio) eventos,
           coalesce((select json_agg(json_build_array(case when f.ruta_nombre is null then 'Dinámica' else 'Fija' end,
                                                      i.ruta_nombre || ' (' || i.ruta_municipio || ', ' || i.ruta_estado || ')',
                                                      i.ruta_estado || '|' || i.ruta_municipio || '|' || i.ruta_nombre))
                       from incluye_hito i left join fija f using (ruta_estado, ruta_municipio, ruta_nombre) where ${HK("i")}), '[]') rutas,
           coalesce((select json_agg(json_build_array(pa.nombre, pa.nombre_modalidad,
                                                      round((fn_distancia_km(h.latitud, h.longitud, pa.latitud, pa.longitud) * 1000)::numeric))
                                     order by fn_distancia_km(h.latitud, h.longitud, pa.latitud, pa.longitud))
                       from cercana_a ca join parada pa using (codigo_terminal) where ${HK("ca")}), '[]') paradas
      from hito h order by h.nombre, h.nombre_estado`);
  return rows.map((r) => ({
    k: [r.e, r.m, r.p, r.n].join("|"),
    n: r.n,
    e: r.e,
    m: r.m,
    p: r.p,
    cat: r.cat,
    op: cap(r.op as string),
    elev: num(r.elev) ?? 0,
    ll: [r.lat, r.lon],
    acc: !!r.acc,
    visita: r.visita ?? (r.acc ? "Libre acceso" : "Sin horario registrado"),
    horario: r.horario ?? [],
    eventos: r.eventos,
    rutas: r.rutas,
    paradas: (r.paradas as unknown[][]).map(([n, m, d]) => [n, m, Number(d)]),
  }));
}

async function paradas() {
  const rows = await query<Row>(`
    select p.*, p.latitud::float8 lat, p.longitud::float8 lon, p.elevacion::float8 elev, p.tarifa_basica::float8 tarifa,
           to_char(p.hora_apertura, 'HH24:MI') ha, to_char(p.hora_cierre, 'HH24:MI') hc,
           (select string_agg(a.via_nombre, ', ' order by a.via_nombre) from adyacente_a a where a.codigo_terminal = p.codigo_terminal) vias
      from parada p order by p.nombre`);
  return rows.map((p) => ({
    c: p.codigo_terminal,
    n: p.nombre ?? p.codigo_terminal,
    mod: p.nombre_modalidad,
    acc: p.adecuacion_discapacidad ? "Total" : "Ninguna",
    st: cap(p.estado_operativo as string),
    tarifa:
      p.tarifa == null
        ? "—"
        : "Bs. " + Number(p.tarifa).toLocaleString("es-VE", { minimumFractionDigits: 2 }),
    freq: p.frecuencia_min ?? 0,
    aforo: p.aforo_maximo ?? 0,
    hor: p.ha && p.hc ? `${p.ha} – ${p.hc}` : "—",
    disc: p.adecuacion_discapacidad ? "Adecuada para personas con discapacidad" : "Sin adecuación",
    ll: [p.lat, p.lon],
    elev: num(p.elev) ?? 0,
    via: p.vias ?? "sin vía adyacente",
    eq: {
      Techo: +!!p.techo,
      Iluminación: +!!p.iluminacion,
      Taquilla: +!!p.taquilla,
      Vigilancia: +!!p.vigilancia,
      Estacionamiento: +!!p.estacionamiento,
      "Resguardo de bicicletas": +!!p.resguardo_bicicletas,
    },
  }));
}

async function anclajes() {
  const rows = await query<Row>(`
    select a.id_recurso_3d c, a.hito_nombre n, a.latitud::float8 lat, a.longitud::float8 lon, a.altitud_suelo::float8 alt,
           a.azimut::float8 az, a.inclinacion::float8 inc, a.rotacion::float8 rot, a.radio_activacion::float8 radio, a.escala::float8 esc,
           array(select hipervinculo from anclaje_hipervinculo x where x.id_recurso_3d = a.id_recurso_3d order by 1) links
      from anclaje a order by a.id_recurso_3d`);
  return rows.map((r) => ({
    c: r.c,
    n: r.n,
    ll: [r.lat, r.lon],
    alt: r.alt ?? 0,
    az: r.az ?? 0,
    inc: r.inc ?? 0,
    rot: r.rot ?? 0,
    radio: r.radio ?? 0,
    esc: r.esc ?? 1,
    links: r.links,
  }));
}

async function rutas() {
  const rows = await query<Row>(`
    select r.nombre_estado e, r.nombre_municipio m, r.nombre n,
           extract(epoch from r.duracion_estimada)::float8 / 3600 dur, to_char(r.mejor_horario_inicio, 'HH24:MI') ini, r.nivel_dificultad dif,
           (f.ruta_nombre is not null) fija, d.tipo_doc_autor, d.num_doc_autor,
           array(select c.nombre_categoria from categoriza c where ${RK("c")} order by 1) cats,
           (select count(*) from realiza_fecha_hora x where ${RK("x")})::int rec,
           array(select a.guia_registro || ' · ' || a.guia_licencia from adscrito_a a where ${RK("a")} order by 1) guias,
           array(select p.nombre_modalidad from prefiere p where ${RK("p")} order by 1) modos,
           array(select i.hito_estado || '|' || i.hito_municipio || '|' || i.hito_parroquia || '|' || i.hito_nombre from incluye_hito i where ${RK("i")} order by i.orden) hitos,
           array(select i.codigo_terminal from incluye_parada i where ${RK("i")} order by i.orden) paradas,
           array(select t.via_nombre from transcurrido t where ${RK("t")} order by 1) vias
      from ruta r
      left join fija f on ${RK("f")}
      left join dinamica d on ${RK("d")}
     order by r.nombre, r.nombre_estado`);
  return rows.map((r) => ({
    k: [r.e, r.m, r.n].join("|"),
    c: [r.e, r.m, r.n].join("|"),
    n: r.n,
    e: r.e,
    m: r.m,
    o: `${r.m}, ${r.e}`,
    tipo: r.fija ? "Fija" : "Dinámica",
    autor: r.fija ? null : [r.tipo_doc_autor, r.num_doc_autor],
    cat: (r.cats as string[]).map(cap).join(", ") || "Sin categoría",
    cats: r.cats,
    dur: Math.round((num(r.dur) ?? 0) * 10) / 10,
    ini: r.ini ?? "—",
    dif: cap(r.dif as string) || "—",
    rec: r.rec,
    guias: (r.guias as string[]).join(", ") || "—",
    modos: r.modos,
    hitos: r.hitos,
    paradas: r.paradas,
    vias: r.vias,
  }));
}

async function experiencias() {
  const rows = await query<Row>(`
    select e.titulo, to_char(e.fecha_activacion, 'YYYY-MM-DD') ini, to_char(e.fecha_vencimiento, 'YYYY-MM-DD') fin, e.descripcion,
           e.precio_total::float8 precio, e.cupo_maximo, e.porcentaje_descuento::float8 descu, e.codigo_promocional, c.razon_social, e.rif_comercio,
           e.guia_registro, e.guia_licencia, e.ruta_estado || '|' || e.ruta_municipio || '|' || e.ruta_nombre ruta,
           array(select i.hito_estado || '|' || i.hito_municipio || '|' || i.hito_parroquia || '|' || i.hito_nombre
                   from incluye i where (i.exp_titulo, i.exp_fecha_activacion) = (e.titulo, e.fecha_activacion)) hitos,
           array(select g.nombre_servicio from integra g where (g.exp_titulo, g.exp_fecha_activacion) = (e.titulo, e.fecha_activacion)) servs
      from experiencia e join comercio c on c.rif = e.rif_comercio
     order by e.fecha_activacion desc`);
  const hues = ["#c46a1f", "#1f6b50", "#2c74b3", "#7a4a2a", "#6a4fa0", "#a8452f"];
  return rows.map((x, i) => ({
    id: `${x.titulo}|${x.ini}`,
    t: x.titulo,
    d: x.descripcion ?? "",
    pub: x.razon_social,
    rif: x.rif_comercio,
    guia: `${x.guia_registro} · ${x.guia_licencia}`,
    cupo: x.cupo_maximo ?? 1,
    ini: x.ini,
    fin: x.fin ?? x.ini,
    precio: x.precio ?? 0,
    desc: x.descu ?? 0,
    code: x.codigo_promocional ?? "—",
    ruta: x.ruta,
    hitos: x.hitos,
    servs: x.servs,
    hue: hues[i % hues.length],
  }));
}

const CRED_SQL = `
  select c.codigo_verificacion c, coalesce(c.hito_nombre, c.nombre_servicio || ' · ' || cs.razon_social) h,
         to_char(c.fecha_hora_visita, 'YYYY-MM-DD') f, to_char(c.fecha_hora_visita, 'HH24:MI') hr,
         c.cantidad_beneficiarios ben, c.monto_abonado::float8 m, c.estado st,
         coalesce(cv.razon_social, g.num_registro_turistico || ' · ' || g.codigo_licencia) val,
         concat_ws(' ', v.primer_nombre, v.primer_apellido) titular
    from credencial c
    join visitante v on (v.tipo_documento, v.numero_documento) = (c.tipo_doc_visitante, c.num_doc_visitante)
    left join comercio cs on cs.rif = c.rif_comercio
    left join comercio cv on cv.id_validador = c.id_validador
    left join guia g on g.id_validador = c.id_validador`;

export async function credenciales(actor: Actor | null) {
  let where = "";
  let params: unknown[] = [];
  if (actor?.rol === "visitante") {
    where = "where (c.tipo_doc_visitante, c.num_doc_visitante) = ($1, $2)";
    params = actor.id.slice(0, 2);
  } else if (actor?.rol === "comercio") {
    where = "where c.id_validador = $1 or c.rif_comercio = $2";
    params = [actor.val, actor.id[0]];
  } else if (actor?.rol === "guia") {
    where = "where c.id_validador = $1";
    params = [actor.val];
  }
  const rows = await query<Row>(`${CRED_SQL} ${where} order by c.fecha_hora_visita desc`, params);
  return rows.map(credRow);
}
export const credRow = (r: Row) => ({
  c: r.c,
  h: r.h,
  f: r.f ?? "",
  hr: r.hr ?? "",
  ben: r.ben ?? 1,
  m: r.m ?? 0,
  st: cap(r.st as string),
  val: r.val ?? "—",
  titular: r.titular,
});
export async function credencialPorCodigo(codigo: string) {
  const rows = await query<Row>(`${CRED_SQL} where c.codigo_verificacion = $1`, [codigo]);
  return rows[0] ? credRow(rows[0]) : null;
}

async function incidencias() {
  const rows = await query<Row>(`
    select i.numero_reporte, coalesce(i.hito_nombre, i.via_nombre) a, (i.hito_nombre is not null) es_hito,
           to_char(i.fecha_hora_deteccion, 'YYYY-MM-DD HH24:MI') det,
           to_char(coalesce(i.fecha_prorroga, i.fecha_estimada_resolucion), 'YYYY-MM-DD') res, i.fecha_prorroga is not null prorroga,
           i.severidad, i.estado, i.narrativa,
           case when v.numero_documento is not null then 'Visitante · ' || v.numero_documento
                when g.num_registro_turistico is not null then 'Guía · ' || g.num_registro_turistico
                when ins.rif_institucional is not null then 'Ente público · ' || ins.denominacion_oficial end por,
           iv.denominacion_oficial verifica, ic.denominacion_oficial cierra, i.hito_estado, i.via_estado
      from incidencia i
      left join visitante v on v.id_generador = i.id_generador
      left join guia g on g.id_generador = i.id_generador
      left join institucion ins on ins.id_generador = i.id_generador
      left join institucion iv on iv.rif_institucional = i.rif_verifica
      left join institucion ic on ic.rif_institucional = i.rif_cierra
     order by i.numero_reporte desc`);
  return rows.map((r) => {
    const narr = (r.narrativa as string) ?? "";
    return {
      c: String(r.numero_reporte),
      a: r.a,
      tipo: r.es_hito ? "Hito" : "Tramo de vía",
      e: r.hito_estado ?? r.via_estado,
      inc: narr.length > 60 ? narr.slice(0, 57) + "…" : narr,
      det: r.det ?? "",
      res: r.res ?? "",
      prorroga: r.prorroga,
      sev: cap(r.severidad as string),
      st: cap(r.estado as string),
      por: r.por ?? "—",
      narr,
      verifica: r.verifica,
      cierra: r.cierra,
    };
  });
}

async function resenas() {
  const rows = await query<Row>(`
    select ev.codigo_resena, ev.calificacion, ev.indice_seguridad, to_char(ev.fecha_emision, 'YYYY-MM-DD') f, ev.opinion, ev.verificacion_recorrido,
           ev.ruta_estado || '|' || ev.ruta_municipio || '|' || ev.ruta_nombre ruta,
           ev.hito_estado || '|' || ev.hito_municipio || '|' || ev.hito_parroquia || '|' || ev.hito_nombre hito,
           concat_ws(' ', v.primer_nombre, left(v.primer_apellido, 1) || '.') vn, v.pais_origen
      from evaluacion ev join visitante v on (v.tipo_documento, v.numero_documento) = (ev.tipo_doc_visitante, ev.num_doc_visitante)
     order by ev.fecha_emision desc`);
  return rows.map((r) => ({
    id: r.codigo_resena,
    r: r.ruta ? "R:" + r.ruta : "H:" + r.hito,
    v: r.vn,
    pais: r.pais_origen ?? "",
    op: r.opinion ?? "",
    cal: r.calificacion ?? 0,
    seg: r.indice_seguridad ?? 0,
    f: r.f ?? "",
    ver: !!r.verificacion_recorrido,
  }));
}

async function verificados(actor: Actor | null) {
  if (actor?.rol !== "visitante") return {};
  const rows = await query<{ k: string; f: string }>(
    `
    select 'R:' || ruta_estado || '|' || ruta_municipio || '|' || ruta_nombre k, to_char(max(fecha_hora), 'YYYY-MM-DD') f
      from realiza_fecha_hora where (tipo_doc_visitante, num_doc_visitante) = ($1, $2) group by 1
    union all
    select 'H:' || hito_estado || '|' || hito_municipio || '|' || hito_parroquia || '|' || hito_nombre, to_char(max(fecha_hora), 'YYYY-MM-DD')
      from registra_fecha_hora where (tipo_doc_visitante, num_doc_visitante) = ($1, $2) group by 1`,
    actor.id.slice(0, 2),
  );
  return Object.fromEntries(rows.map((r) => [r.k, r.f]));
}

async function territorio() {
  const rows = await query<{ e: string; m: string | null; p: string | null }>(`
    select e.nombre e, m.nombre m, p.nombre p from estado e
      left join municipio m on m.nombre_estado = e.nombre
      left join parroquia p on (p.nombre_estado, p.nombre_municipio) = (m.nombre_estado, m.nombre)
     order by 1, 2, 3`);
  const t: Record<string, Record<string, string[]>> = {};
  for (const r of rows) {
    t[r.e] ??= {};
    if (r.m) {
      t[r.e][r.m] ??= [];
      if (r.p) t[r.e][r.m].push(r.p);
    }
  }
  return t;
}

async function catalogos() {
  const [mods, idiomas, cats] = await Promise.all([
    query<Row>(
      `select m.nombre n, (select count(*) from prefiere p where p.nombre_modalidad = m.nombre)::int rutas from modalidad m order by 1`,
    ),
    query<Row>(`select i.nombre n, (select count(*) from visitante v where v.idioma_nativo = i.nombre)::int vis,
                       (select count(*) from domina d where d.nombre_idioma = i.nombre)::int guias from idioma i order by 1`),
    query<{ nombre: string }>(`select nombre from categoria order by 1`),
  ]);
  return { MODS: mods, IDIOMAS: idiomas, CATEGORIAS: cats.map((c) => c.nombre) };
}

async function vias() {
  const rows = await query<Row>(`
    select v.nombre_estado e, v.nombre_municipio m, v.nombre n, v.tipo_via tipo, v.condicion_terreno terreno, v.estado_habilitacion st,
           array(select p.nombre_modalidad from permite p where ${VK("p")} order by 1) modos,
           array(select t.tridimensionalidad from via_tridimensionalidad t where ${VK("t")} order by 1) tri
      from via v order by v.nombre`);
  return rows.map((v) => ({
    ...v,
    tipo: v.tipo ?? "",
    terreno: v.terreno ?? "",
    st: cap(v.st as string),
  }));
}

async function servicios(actor: Actor | null) {
  const rif = actor?.rol === "comercio" ? actor.id[0] : null;
  const rows = await query<Row>(
    `
    select s.nombre n, s.tipologia tip, s.rif_comercio rif,
           array(select g.exp_titulo from integra g where (g.rif_comercio, g.nombre_servicio) = (s.rif_comercio, s.nombre) order by 1) exps,
           (select count(*) from credencial c where (c.rif_comercio, c.nombre_servicio) = (s.rif_comercio, s.nombre))::int em,
           (select count(*) from credencial c where (c.rif_comercio, c.nombre_servicio) = (s.rif_comercio, s.nombre) and c.estado = 'canjeado')::int can,
           (select count(*) from credencial c where (c.rif_comercio, c.nombre_servicio) = (s.rif_comercio, s.nombre) and c.estado = 'emitido')::int vig,
           co.razon_social com
      from servicio s join comercio co on co.rif = s.rif_comercio
     where $1::varchar is null or s.rif_comercio = $1
     order by co.razon_social, s.nombre`,
    [rif],
  );
  return rows.map((s) => ({ ...s, tip: s.tip ?? "" }));
}

async function historial(actor: Actor | null) {
  if (actor?.rol !== "visitante") return [];
  const rows = await query<Row>(
    `
    select 'R' tipo, ruta_estado e, ruta_municipio m, null p, ruta_nombre n, to_char(fecha_hora, 'YYYY-MM-DD HH24:MI') fh, fecha_hora::text raw
      from realiza_fecha_hora where (tipo_doc_visitante, num_doc_visitante) = ($1, $2)
    union all
    select 'H', hito_estado, hito_municipio, hito_parroquia, hito_nombre, to_char(fecha_hora, 'YYYY-MM-DD HH24:MI'), fecha_hora::text
      from registra_fecha_hora where (tipo_doc_visitante, num_doc_visitante) = ($1, $2)
     order by fh desc`,
    actor.id.slice(0, 2),
  );
  return rows.map((r) => {
    const ruta = r.tipo === "R";
    const key = ruta ? [r.e, r.m, r.n].join("|") : [r.e, r.m, r.p, r.n].join("|");
    return {
      id: JSON.stringify([r.tipo, key, r.raw]),
      fh: r.fh,
      tipo: ruta ? "Ruta completada" : "Paso por hito",
      ref: r.n,
      sub: ruta ? `${r.m}, ${r.e}` : `${r.p} · ${r.m}, ${r.e}`,
      code: ruta ? "R:" + key : "H:" + key,
    };
  });
}

async function guias() {
  const rows = await query<Row>(`
    select g.num_registro_turistico rtn, g.codigo_licencia lic, g.acreditacion, g.anios_trayectoria anos, g.tarifa_horaria::float8 tarifa, g.zona_asignada zona,
           array(select d.nombre_idioma from domina d where (d.guia_registro, d.guia_licencia) = (g.num_registro_turistico, g.codigo_licencia) order by 1) idi,
           array(select e.especialidad from guia_especialidad e where (e.guia_registro, e.guia_licencia) = (g.num_registro_turistico, g.codigo_licencia) order by 1) esp,
           array(select a.ruta_nombre || ' (' || a.ruta_municipio || ')' from adscrito_a a where (a.guia_registro, a.guia_licencia) = (g.num_registro_turistico, g.codigo_licencia) order by 1) rutas
      from guia g order by 1`);
  return rows.map((g) => ({
    n: `${g.rtn} · ${g.lic}`,
    rtn: g.rtn,
    lic: g.lic,
    cert: !!g.acreditacion,
    acred: g.acreditacion ?? "",
    idi: g.idi,
    esp: g.esp,
    anos: g.anos ?? 0,
    rutas: (g.rutas as string[]).length ? g.rutas : ["Sin rutas adscritas"],
    tarifa: g.tarifa ?? 0,
    zona: g.zona ?? "Sin zona",
    mun: "",
  }));
}

async function actores() {
  const [v, g, c, e] = await Promise.all([
    query<Row>(
      `select tipo_documento, numero_documento, concat_ws(' ', primer_nombre, primer_apellido) label from visitante order by numero_documento`,
    ),
    query<Row>(
      `select num_registro_turistico, codigo_licencia, num_registro_turistico || ' · ' || codigo_licencia label from guia order by 1`,
    ),
    query<Row>(`select rif, razon_social label from comercio order by 2`),
    query<Row>(`select rif_institucional, denominacion_oficial label from institucion order by 2`),
  ]);
  return {
    visitante: v.map((r) => ({ id: [r.tipo_documento, r.numero_documento], label: r.label })),
    guia: g.map((r) => ({ id: [r.num_registro_turistico, r.codigo_licencia], label: r.label })),
    comercio: c.map((r) => ({ id: [r.rif], label: r.label })),
    ente: e.map((r) => ({ id: [r.rif_institucional], label: r.label })),
  };
}

async function validadores() {
  return query<Row>(`
    select id_validador id, razon_social || ' (comercio)' label from comercio where id_validador is not null
    union all
    select id_validador, num_registro_turistico || ' · ' || codigo_licencia || ' (guía)' from guia where id_validador is not null
    order by 2`);
}

export async function perfil(actor: Actor | null) {
  if (!actor) return null;
  const [a, b] = actor.id;
  if (actor.rol === "visitante") {
    const [row] = await query<Row>(
      `select v.*, array(select x.accesibilidad from visitante_accesibilidad x
        where (x.tipo_documento, x.numero_documento) = (v.tipo_documento, v.numero_documento) order by 1) acc
      from visitante v where tipo_documento = $1 and numero_documento = $2`,
      [a, b],
    );
    return row ? { ...row, contrasena: undefined } : null;
  }
  if (actor.rol === "guia") {
    const [row] = await query<Row>(
      `select g.*, g.tarifa_horaria::float8 tarifa,
        array(select especialidad from guia_especialidad e where (e.guia_registro, e.guia_licencia) = (g.num_registro_turistico, g.codigo_licencia) order by 1) esp,
        array(select nombre_idioma from domina d where (d.guia_registro, d.guia_licencia) = (g.num_registro_turistico, g.codigo_licencia) order by 1) idi
      from guia g where num_registro_turistico = $1 and codigo_licencia = $2`,
      [a, b],
    );
    return row ? { ...row, contrasena: undefined } : null;
  }
  if (actor.rol === "comercio") {
    const [row] = await query<Row>(
      `select c.*, to_char(hora_apertura, 'HH24:MI') ha, to_char(hora_cierre, 'HH24:MI') hc,
        latitud::float8 lat, longitud::float8 lon from comercio c where rif = $1`,
      [a],
    );
    return row ? { ...row, contrasena: undefined } : null;
  }
  const [row] = await query<Row>(`select * from institucion where rif_institucional = $1`, [a]);
  return row ? { ...row, contrasena: undefined } : null;
}

async function visitasPorMes() {
  return query<Row>(`
    select to_char(fecha_hora, 'YYYY-MM') mes, estado e, count(*)::int n from (
      select fecha_hora, ruta_estado estado from realiza_fecha_hora
      union all select fecha_hora, hito_estado from registra_fecha_hora) x
     group by 1, 2 order by 1`);
}

async function reportes() {
  const [r1, r2, r3, r4, r5, r6, r7] = await Promise.all([
    query<Row>(`select * from fn_rep01_afluencia()`),
    query<Row>(`select * from v_rep02_conservacion_hitos`),
    query<Row>(`select * from fn_rep03_demanda_servicios()`),
    query<Row>(`select * from fn_rep04_incidencias()`),
    query<Row>(`select v.*, case when exists (select 1 from fija f where (f.ruta_estado, f.ruta_municipio, f.ruta_nombre) = (v.estado, v.municipio, v.ruta))
                                 then 'Fija' else 'Dinámica' end tipo from v_rep05_desempeno_rutas v`),
    query<Row>(
      `select *, to_char(fecha_activacion, 'YYYY-MM-DD') ini, to_char(fecha_vencimiento, 'YYYY-MM-DD') fin from v_rep06_experiencias`,
    ),
    query<Row>(
      `select *, to_char(hora_apertura, 'HH24:MI') ha, to_char(hora_cierre, 'HH24:MI') hc from v_rep07_disponibilidad_paradas`,
    ),
  ]);
  const n = (v: unknown) => Number(v ?? 0);
  return {
    afluencia: r1.map((r) => ({
      tipo: cap(r.tipo as string),
      h: r.nombre,
      m: r.municipio,
      e: r.estado,
      v: n(r.visitas),
      vd: n(r.visitantes_distintos),
    })),
    conservacion: r2.map((r) => ({
      e: r.estado,
      m: r.municipio,
      total: n(r.total_hitos),
      disp: n(r.disponibles),
      rest: n(r.en_restauracion),
      claus: n(r.clausurados),
      inc: n(r.con_incidencia_activa),
      pct: n(r.pct_disponible),
    })),
    demanda: r3.map((r) => ({
      com: r.comercio,
      s: r.servicio,
      tip: r.tipologia ?? "",
      res: n(r.credenciales),
      can: n(r.canjeadas),
      ben: n(r.beneficiarios),
      monto: n(r.monto_abonado),
    })),
    severidad: r4.map((r) => ({
      sev: cap(r.severidad as string),
      st: cap(r.estado as string),
      n: n(r.incidencias),
      hit: n(r.en_hitos),
      via: n(r.en_vias),
      dias: r.dias_promedio_resolucion == null ? null : n(r.dias_promedio_resolucion),
    })),
    desempeno: r5.map((r) => ({
      r: r.ruta,
      o: `${r.municipio}, ${r.estado}`,
      e: r.estado,
      tipo: r.tipo,
      dif: cap(r.nivel_dificultad as string),
      rec: n(r.recorridos),
      ev: n(r.evaluaciones),
      cal: n(r.calificacion_promedio),
      seg: n(r.seguridad_promedio),
      inc: n(r.incidencias_activas_en_vias),
    })),
    promos: r6.map((r) => ({
      t: r.titulo,
      ini: r.ini,
      fin: r.fin ?? r.ini,
      com: r.comercio,
      guia: r.guia,
      ruta: r.ruta,
      hitos: r.hitos ?? "—",
      serv: r.servicios_integrados ?? "—",
      precio: n(r.precio_total),
      desc: n(r.porcentaje_descuento),
      cupo: n(r.cupo_maximo),
    })),
    paradas: r7.map((r) => ({
      c: r.codigo_terminal,
      n: r.parada,
      mod: r.modalidad,
      st: cap(r.estado_operativo as string),
      hor: r.ha && r.hc ? `${r.ha}–${r.hc}` : "—",
      vh: n(r.vias_habilitadas),
      vc: n(r.vias_cerradas),
      inc: n(r.incidencias_activas),
      hab: r.operativa ? "Sí" : "No",
    })),
  };
}

// Conjunto completo que necesita el front para pintar todas las pantallas.
export async function cargarDatos(actor: Actor | null) {
  const [hoy] = await query<{ hoy: string }>(`select to_char(current_date, 'YYYY-MM-DD') hoy`);
  const [
    HITOS,
    PARADAS,
    AR_RES,
    RUTAS,
    EXPS,
    CREDS,
    INCS,
    RESENAS,
    VERIFIED,
    TERR,
    cat,
    VIAS,
    SERVS,
    HIST,
    GUIAS,
    ACTORES,
    VALIDADORES,
    PERFIL,
    VISITAS,
    REPORTS,
  ] = await Promise.all([
    hitos(),
    paradas(),
    anclajes(),
    rutas(),
    experiencias(),
    credenciales(actor),
    incidencias(),
    resenas(),
    verificados(actor),
    territorio(),
    catalogos(),
    vias(),
    servicios(actor),
    historial(actor),
    guias(),
    actores(),
    validadores(),
    perfil(actor),
    visitasPorMes(),
    reportes(),
  ]);
  return {
    HOY: hoy.hoy,
    HITOS,
    PARADAS,
    AR_RES,
    RUTAS,
    EXPS,
    CREDS,
    INCS,
    RESENAS,
    VERIFIED,
    TERR,
    ...cat,
    VIAS,
    SERVS,
    HIST,
    GUIAS,
    ACTORES,
    VALIDADORES,
    PERFIL,
    VISITAS,
    REPORTS,
  };
}
