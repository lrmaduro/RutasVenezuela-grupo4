// RutasVenezuela · Tablas de la interfaz: de dónde sale cada una y qué expresión hay
// detrás de cada columna. Con esto la base busca, filtra, ordena y pagina.
//   vista     vista con permisos por rol (ver VISTAS en server.js), o
//   de        vistas públicas, o una consulta de CONSULTAS
//   k         clave de la fila; el navegador arma la misma con los datos que ya tiene
//   textos    columnas de texto: se ordenan sin distinguir tildes ni mayúsculas
//   numeros   columnas numéricas; «o_x» es el valor con que se ordena la columna x
//   orden     orden inicial, mientras no se elija una columna
// Autor: Mauricio
import { CONSULTAS } from "./consultas.js";

const clave = (...columnas) => `CONCAT(${columnas.join(", '|', ")})`;
const lista = (columna, vista, donde, sep = ", ") =>
  `(SELECT STRING_AGG(${columna}, '${sep}' ORDER BY ${columna}) FROM ${vista} WHERE ${donde})`;
const hora = (columna) => `SUBSTR(CAST(${columna} AS TEXT), 1, 5)`;
const minutos = (columna) => `SUBSTR(CAST(${columna} AS TEXT), 1, 16)`;
const cuenta = (n, uno, varios) => `CASE WHEN ${n} = 0 THEN '' WHEN ${n} = 1 THEN '1 ${uno} ' ELSE CONCAT(${n}, ' ${varios} ') END`;
const deConsulta = (nombre) => ({ ...CONSULTAS[nombre], de: `(${CONSULTAS[nombre].sql}) c` });

const deRuta = "x.ruta_estado = r.estado AND x.ruta_municipio = r.municipio AND x.ruta_nombre = r.nombre";
const PARADA = {
  textos: {
    c: "p.codigo_terminal", n: "p.nombre", mod: "p.nombre_modalidad",
    acc: "CASE WHEN p.adecuacion_discapacidad THEN 'Total' ELSE 'Ninguna' END", st: "p.estado_operativo",
  },
  numeros: { freq: "p.frecuencia_min" },
};
const usoParadas = "(SELECT COUNT(DISTINCT p.codigo_terminal) FROM va_parada p WHERE p.nombre_modalidad = m.nombre)";
const usoVias = "(SELECT COUNT(*) FROM va_via_modalidad v WHERE v.nombre_modalidad = m.nombre)";

export const TABLAS = {
  hitos: {
    de: "vc01_ficha_hito",
    grupo: "estado, municipio, parroquia, hito, estado_operativo, elevacion",
    k: clave("estado", "municipio", "parroquia", "hito"),
    textos: {
      n: "hito", p: "parroquia", cat: "STRING_AGG(DISTINCT categoria, ', ')", op: "estado_operativo",
      e: "estado", m: "municipio", cats: "STRING_AGG(DISTINCT categoria, '; ')",
    },
    numeros: { elev: "elevacion" },
  },
  paradas: { de: "va_parada p", k: "p.codigo_terminal", ...PARADA },
  // Paradas de una ruta, con su verificación para transbordo
  paradas_ruta: {
    de: "va_parada p JOIN vc06_paradas_ruta r ON r.codigo_terminal = p.codigo_terminal",
    grupo: `p.codigo_terminal, p.nombre, p.nombre_modalidad, p.adecuacion_discapacidad, p.estado_operativo,
            p.frecuencia_min, r.ruta_estado, r.ruta_municipio, r.ruta_nombre`,
    k: "p.codigo_terminal",
    textos: {
      ...PARADA.textos, ruta: clave("r.ruta_estado", "r.ruta_municipio", "r.ruta_nombre"),
      tr: "CASE WHEN SUM(CASE WHEN r.habilitada_transbordo THEN 1 ELSE 0 END) > 0 THEN 'Sí' ELSE 'No' END",
    },
    numeros: PARADA.numeros,
  },
  ar: {
    ...deConsulta("anclajes_cercanos"),
    k: "id_recurso_3d",
    textos: { c: "id_recurso_3d", n: "hito", act: "CASE WHEN dentro_radio THEN 'Activa' ELSE 'Fuera de radio' END" },
    numeros: { dist: "distancia_m", dif: "diferencia_elevacion_m" },
  },
  curadas: {
    de: "va_ruta r",
    donde: "r.tipo = 'Fija'",
    k: clave("r.estado", "r.municipio", "r.nombre"),
    textos: {
      n: "r.nombre", o: "CONCAT(r.municipio, ', ', r.estado)", ini: hora("r.mejor_horario_inicio"), dif: "r.nivel_dificultad",
      cat: lista("x.categoria", "vc02_rutas_categoria x", "x.estado = r.estado AND x.municipio = r.municipio AND x.ruta = r.nombre"),
      guias: lista("CONCAT(x.guia_registro, ' · ', x.guia_licencia)", "va_ruta_guia x", deRuta),
    },
    numeros: {
      dur: "ROUND(r.duracion_estimada / 60.0, 1)", rec: "r.recorridos",
      o_dif: "CASE r.nivel_dificultad WHEN 'baja' THEN 1 WHEN 'media' THEN 2 ELSE 3 END",
    },
  },
  // Rutas dinámicas del visitante en sesión
  misrutas: {
    vista: "va_mis_rutas",
    grupo: "estado, municipio, nombre, nivel_dificultad, duracion_estimada",
    k: clave("estado", "municipio", "nombre"),
    textos: { n: "nombre", e: "estado", m: "municipio", dif: "nivel_dificultad" },
    numeros: {
      dur: "ROUND(duracion_estimada / 60.0, 1)", el: "COUNT(*)",
      o_dif: "CASE nivel_dificultad WHEN 'baja' THEN 1 WHEN 'media' THEN 2 WHEN 'alta' THEN 3 END",
    },
  },
  // RF-VA-03: desde el inicio de la ruta o, si llega una posición, desde ella
  calc: {
    params: ["*estado", "*municipio", "*ruta", "tipologia", "latitud", "longitud", "distancia_maxima"],
    de: `(SELECT v.*, CASE WHEN CAST($5 AS NUMERIC) IS NULL OR CAST($6 AS NUMERIC) IS NULL THEN v.distancia_km_desde_inicio
                           ELSE fn_distancia_km($5, $6, v.latitud, v.longitud) END AS km
            FROM vc03_servicios_recorrido v
           WHERE v.ruta_estado = $1 AND v.ruta_municipio = $2 AND v.ruta_nombre = $3
             AND (v.tipologia = $4 OR $4 IS NULL) AND (v.distancia_km <= $7 OR $7 IS NULL)) c`,
    k: "CONCAT(rif_comercio, servicio, hito_mas_cercano)",
    textos: {
      s: "servicio", com: "comercio", tip: "tipologia", h: "hito_mas_cercano",
      hor: `CONCAT(${hora("hora_apertura")}, '–', ${hora("hora_cierre")})`,
    },
    numeros: { des: "ROUND(distancia_km * 1000)", d: "ROUND(km * 1000)", min: "fn_minutos_traslado(km)" },
  },
  creds: {
    vista: "va_credencial",
    k: "codigo_verificacion",
    textos: {
      c: "codigo_verificacion", titular: "CONCAT(primer_nombre, ' ', primer_apellido)", st: "estado",
      h: "CASE WHEN hito_nombre IS NOT NULL THEN hito_nombre ELSE CONCAT(nombre_servicio, ' · ', comercio) END",
      f: "CAST(CAST(fecha_hora_visita AS DATE) AS TEXT)", hr: "SUBSTR(CAST(fecha_hora_visita AS TEXT), 12, 5)",
    },
    numeros: { ben: "cantidad_beneficiarios", m: "monto_abonado" },
  },
  resenas: {
    de: "va_evaluacion",
    k: "codigo_resena",
    textos: {
      v: "primer_nombre", op: "opinion", f: "CAST(fecha_emision AS TEXT)",
      r: `CASE WHEN ruta_nombre IS NOT NULL THEN CONCAT('R:', ${clave("ruta_estado", "ruta_municipio", "ruta_nombre")})
               ELSE CONCAT('H:', ${clave("hito_estado", "hito_municipio", "hito_parroquia", "hito_nombre")}) END`,
    },
    numeros: { cal: "calificacion", seg: "indice_seguridad" },
  },
  ver: {
    de: "va_incidencia",
    k: "CAST(numero_reporte AS TEXT)",
    textos: {
      a: "CASE WHEN hito_nombre IS NOT NULL THEN hito_nombre ELSE via_nombre END",
      tipo: "CASE WHEN hito_nombre IS NOT NULL THEN 'Hito' ELSE 'Tramo de vía' END",
      inc: "narrativa", det: minutos("fecha_hora_deteccion"), sev: "severidad", st: "estado_mostrado",
    },
    numeros: { c: "numero_reporte", o_sev: "CASE severidad WHEN 'bajo' THEN 1 WHEN 'medio' THEN 2 ELSE 3 END" },
  },
  vias: {
    de: "va_via r",
    k: clave("r.estado", "r.municipio", "r.nombre"),
    textos: {
      n: "r.nombre", m: "CONCAT(r.municipio, ', ', r.estado)", tipo: "r.tipo_via", st: "r.estado_habilitacion",
      modos: lista("x.nombre_modalidad", "va_via_modalidad x",
        "x.via_estado = r.estado AND x.via_municipio = r.municipio AND x.via_nombre = r.nombre", " · "),
    },
  },
  catmod: {
    de: "va_modalidad m",
    k: "m.nombre",
    textos: {
      n: "m.nombre",
      u: `CASE WHEN ${usoParadas} + ${usoVias} + m.rutas = 0 THEN 'Sin uso' ELSE CONCAT(${cuenta(usoParadas, "parada", "paradas")},
          ${cuenta(usoVias, "vía", "vías")}, ${cuenta("m.rutas", "ruta", "rutas")}) END`,
    },
    numeros: { o_u: `${usoParadas} + ${usoVias} + m.rutas` },
  },
  catidi: {
    de: "va_idioma",
    k: "nombre",
    textos: {
      n: "nombre",
      u: "CASE WHEN visitantes + guias = 0 THEN 'Sin uso' ELSE CONCAT(visitantes, ' visitantes · ', guias, ' guías') END",
    },
    numeros: { o_u: "visitantes + guias" },
  },
  srv: {
    de: "va_servicio s",
    k: "s.nombre",
    textos: { n: "s.nombre", tip: "s.tipologia", rif: "s.rif_comercio" },
    numeros: {
      em: "s.credenciales",
      exps: `(SELECT COUNT(*) FROM va_experiencia_servicio x
               WHERE x.rif_comercio = s.rif_comercio AND x.nombre_servicio = s.nombre)`,
    },
  },
  hist: {
    vista: "va_historial",
    k: `CASE tipo WHEN 'R' THEN ${clave("'R'", "estado", "municipio", "nombre", "fecha_hora")}
                  ELSE ${clave("'H'", "estado", "municipio", "parroquia", "nombre", "fecha_hora")} END`,
    textos: {
      fh: minutos("fecha_hora"), tipo: "CASE tipo WHEN 'R' THEN 'Ruta completada' ELSE 'Paso por hito' END",
      ref: "CONCAT(nombre, ' ', parroquia, ' ', municipio, ', ', estado)",
    },
  },
  histr: {
    vista: "va_historial",
    donde: "tipo = 'R'",
    grupo: "estado, municipio, nombre",
    k: `CONCAT('R:', ${clave("estado", "municipio", "nombre")})`,
    textos: { n: "CONCAT(nombre, ' ', municipio, ', ', estado)", ult: minutos("MAX(fecha_hora)") },
    numeros: { veces: "COUNT(*)" },
  },
  "rep-afluencia": {
    ...deConsulta("rep01_afluencia"),
    k: clave("tipo", "estado", "municipio", "parroquia", "nombre"),
    orden: "t.e, t.m, t.v DESC",
    textos: {
      e: "estado", m: "municipio", p: "parroquia", tipo: "CONCAT(tipo, ' ', tipo_ruta)", h: "nombre",
      dia: "dia_mayor_afluencia", tr: "tipo_ruta", cat: "categorias",
    },
    numeros: { v: "visitas", vd: "visitantes_distintos", ext: "porcentaje_extranjeros" },
  },
  "rep-conservacion": {
    vista: "vr02_conservacion_hitos",
    k: clave("estado", "municipio", "parroquia", "hito"),
    orden: "t.op, t.crit DESC",
    textos: {
      h: "hito", p: "parroquia", m: "municipio", e: "estado", cat: "categorias", op: "estado_operativo",
      ant: "CAST(CAST(incidencia_mas_antigua AS DATE) AS TEXT)", ev: "eventos_afectados",
      // Severidades mínimas que cumple el hito
      sevmin: `CONCAT(CASE WHEN incidencias_critico > 0 THEN 'crítico; ' END,
                      CASE WHEN incidencias_critico + incidencias_medio > 0 THEN 'medio; ' END,
                      CASE WHEN incidencias_critico + incidencias_medio + incidencias_bajo > 0 THEN 'bajo' END)`,
    },
    numeros: { bajo: "incidencias_bajo", medio: "incidencias_medio", crit: "incidencias_critico" },
  },
  "rep-demanda": {
    ...deConsulta("rep03_demanda"),
    k: clave("tipo", "nombre", "parroquia", "municipio", "estado", "comercio"),
    orden: "t.ben DESC",
    textos: { tipo: "tipo", s: "nombre", com: "comercio", tip: "tipologia", rutas: "rutas" },
    numeros: {
      res: "emitidas", can: "canjeadas", anu: "canceladas", ven: "vencidas", ben: "beneficiarios",
      monto: "monto_abonado", tasa: "tasa_canje",
    },
  },
  "rep-severidad": {
    ...deConsulta("rep04_incidencias"),
    k: "CAST(numero_reporte AS TEXT)",
    orden: "t.o_sev DESC, t.dias DESC NULLS LAST, t.c",
    textos: {
      f: minutos("fecha_hora_deteccion"), o: "CONCAT(objeto, ' ', tipo_objeto, ' · ', objeto_municipio, ', ', objeto_estado)",
      g: "CONCAT(generador, ' ', tipo_generador)", sev: "severidad", st: "estado", ver: "institucion_verifica",
      est: "CAST(fecha_estimada_resolucion AS TEXT)", cie: "institucion_cierra",
      pro: "CASE WHEN fecha_prorroga IS NOT NULL THEN CONCAT(fecha_prorroga, ' · ', justificacion) END",
      to: "tipo_objeto", ob: "objeto", tg: "tipo_generador",
    },
    numeros: {
      c: "numero_reporte", dias: "dias_abiertos",
      o_sev: "CASE severidad WHEN 'bajo' THEN 1 WHEN 'medio' THEN 2 ELSE 3 END",
    },
  },
  "rep-desempeno": {
    ...deConsulta("rep05_desempeno"),
    k: clave("estado", "municipio", "ruta"),
    orden: "t.cal DESC NULLS LAST, t.r",
    textos: {
      r: "ruta", o: "CONCAT(municipio, ', ', estado)", tipo: "tipo", dif: "nivel_dificultad", m: "municipio", e: "estado",
    },
    numeros: {
      rec: "recorridos", ev: "evaluaciones_verificadas", cal: "calificacion_promedio", seg: "seguridad_promedio",
      guias: "guias_adscritos", o_dif: "CASE nivel_dificultad WHEN 'baja' THEN 1 WHEN 'media' THEN 2 WHEN 'alta' THEN 3 END",
    },
  },
  "rep-promos": {
    vista: "vr06_experiencias",
    k: clave("titulo", "fecha_activacion"),
    orden: "t.com, t.ini DESC, t.t",
    textos: {
      t: "titulo", ini: "CAST(fecha_activacion AS TEXT)", vence: "CAST(fecha_vencimiento AS TEXT)", vig: "vigencia",
      com: "comercio", guia: "CONCAT(guia_registro, ' · ', guia_licencia)", ruta: "ruta", hitos: "hitos_incluidos",
      serv: "servicios_integrados",
    },
    numeros: { precio: "precio_total", desc: "porcentaje_descuento", cupo: "cupo_maximo", cal: "calificacion_promedio" },
  },
  "rep-paradas": {
    vista: "vr07_disponibilidad_paradas",
    k: clave("codigo_terminal", "via_estado", "via_municipio", "via"),
    orden: "t.mod, t.hab, t.n, t.c, t.via",
    textos: {
      c: "codigo_terminal", n: "parada", mod: "modalidad", st: "estado_operativo",
      hor: `CONCAT(${hora("hora_apertura")}, '–', ${hora("hora_cierre")})`,
      acc: "CASE WHEN adecuacion_discapacidad THEN 'Sí' ELSE 'No' END", via: "via", vst: "estado_via",
      hab: "CASE WHEN habilitada_transbordo THEN 'Sí' ELSE 'No' END",
      ruta: lista("CONCAT(x.ruta_nombre, ' (', x.ruta_municipio, ', ', x.ruta_estado, ')')", "va_ruta_parada x",
        "x.codigo_terminal = vr07_disponibilidad_paradas.codigo_terminal", "; "),
    },
    numeros: { freq: "frecuencia_min", aforo: "aforo_maximo", inc: "incidencias_activas" },
  },
};

// Arma las dos consultas de una tabla: cuántas filas cumplen y las claves de una página.
// Los nombres de columna se comprueban contra la definición; los valores van como parámetros.
//   q y cols   texto buscado en las columnas visibles      b.x   la columna x contiene el texto
//   orden, dir, pagina, tamano                             e.x   igual     l.x   está en la lista «a; b»
const sinTildes = (x) => `TRANSLATE(LOWER(CAST(${x} AS TEXT)), 'áéíóúüñÁÉÍÓÚÜÑ', 'aeiouunaeiouun')`;
export const normal = (s) => String(s).normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();

export function armarTabla(tabla, datos, valores, permiso) {
  const { vista, de = vista, donde, grupo, k, orden, textos, numeros = {} } = tabla;
  const existe = (c) => Object.hasOwn(textos, c) || Object.hasOwn(numeros, c);
  const exigir = (c) => { if (!existe(c)) throw new RangeError(`Columna desconocida: ${c}`); return `t."${c}"`; };
  const valor = (v) => `$${valores.push(v)}`;
  const contiene = (c, v) => `POSITION(${valor(normal(v))} IN ${sinTildes(exigir(c))}) > 0`;

  const fijas = [permiso, donde].filter(Boolean).join(" AND ");
  const columnas = Object.entries({ k, ...textos, ...numeros }).map(([c, x]) => `${x} AS "${c}"`).join(", ");
  const base = `SELECT DISTINCT ${columnas} FROM ${de}${fijas && ` WHERE ${fijas}`}${grupo ? ` GROUP BY ${grupo}` : ""}`;

  const filtros = [];
  for (const [nombre, v] of datos) {
    const [, tipo, c] = /^([bel])\.(\w+)$/.exec(nombre) ?? [];
    if (!tipo || v === "") continue;
    if (tipo === "b") filtros.push(contiene(c, v));
    if (tipo === "e") filtros.push(`${exigir(c)} = ${valor(v)}`);
    if (tipo === "l") filtros.push(`POSITION(CONCAT('; ', CAST(${valor(v)} AS TEXT), '; ') IN CONCAT('; ', ${exigir(c)}, '; ')) > 0`);
  }
  const q = datos.get("q"), visibles = (datos.get("cols") ?? "").split(",").filter(Boolean);
  if (q && visibles.length) filtros.push(`(${visibles.map((c) => contiene(c, q)).join(" OR ")})`);

  const c = datos.get("orden"), sentido = datos.get("dir") === "-1" ? "DESC" : "ASC";
  const por = !c ? orden : Object.hasOwn(numeros, `o_${c}`) ? `t."o_${c}"` : Object.hasOwn(numeros, c) ? exigir(c) : sinTildes(exigir(c));
  const desde = `FROM (${base}) t${filtros.length ? ` WHERE ${filtros.join(" AND ")}` : ""}`;
  return {
    total: `SELECT COUNT(*) AS total ${desde}`,
    pagina: (tamano, salto) => `SELECT t.k ${desde} ORDER BY ${por ? `${c ? `${por} ${sentido} NULLS LAST` : por}, ` : ""}t.k LIMIT ${tamano} OFFSET ${salto}`,
  };
}
