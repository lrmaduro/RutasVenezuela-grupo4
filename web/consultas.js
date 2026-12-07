// RutasVenezuela · Consultas con parámetros que no son un simple WHERE sobre una vista.
// El navegador solo manda el nombre y los valores. Un parámetro vacío llega como
// NULL; los obligatorios llevan «*». Sin roles, la consulta es pública.
// Autor: Mauricio
export const CONSULTAS = {
  // RF-VA-03 desde la posición actual
  servicios_desde_posicion: {
    params: ["*estado", "*municipio", "*ruta", "tipologia", "*latitud", "*longitud", "distancia_maxima"],
    sql: `SELECT v.*, fn_distancia_km($5, $6, v.latitud, v.longitud) AS distancia_km_desde_posicion,
                 fn_minutos_traslado(fn_distancia_km($5, $6, v.latitud, v.longitud)) AS tiempo_estimado_min_desde_posicion
            FROM vc03_servicios_recorrido v
           WHERE v.ruta_estado = $1 AND v.ruta_municipio = $2 AND v.ruta_nombre = $3
             AND (v.tipologia = $4 OR $4 IS NULL) AND (v.distancia_km <= $7 OR $7 IS NULL)
           ORDER BY distancia_km_desde_posicion, v.servicio`,
  },
  // RF-VA-05: anclajes cercanos a una latitud, longitud y elevación de origen
  anclajes_cercanos: {
    params: ["*latitud", "*longitud", "*elevacion", "radio"],
    sql: `SELECT v.*, fn_distancia_km($1, $2, v.latitud, v.longitud) * 1000 AS distancia_m,
                 $3 - v.altitud_suelo AS diferencia_elevacion_m,
                 fn_distancia_km($1, $2, v.latitud, v.longitud) * 1000 <= v.radio_activacion AS dentro_radio
            FROM vc05_anclajes v
           WHERE fn_distancia_km($1, $2, v.latitud, v.longitud) * 1000 <= $4 OR $4 IS NULL
           ORDER BY distancia_m, v.id_recurso_3d, v.hipervinculo`,
  },
  // Consultas «Uso» de los reportes 01, 03, 04 y 05 (sql/08_reportes.sql)
  rep01_afluencia: {
    roles: ["ente"], params: ["desde", "hasta"],
    sql: `SELECT estado, municipio, parroquia, tipo, nombre, tipo_ruta, categorias, COUNT(*) AS visitas,
                 COUNT(DISTINCT visitante) AS visitantes_distintos,
                 COUNT(DISTINCT visitante_extranjero) * 100.0 / COUNT(DISTINCT visitante) AS porcentaje_extranjeros,
                 fn_dia_mayor_afluencia(tipo, estado, municipio, parroquia, nombre, $1, $2) AS dia_mayor_afluencia
            FROM vr01_afluencia
           WHERE (fecha >= $1 OR $1 IS NULL) AND (fecha <= $2 OR $2 IS NULL)
           GROUP BY estado, municipio, parroquia, tipo, nombre, tipo_ruta, categorias
           ORDER BY estado, municipio, visitas DESC, nombre`,
  },
  rep03_demanda: {
    roles: ["ente"], params: ["desde", "hasta", "estado_credencial"],
    sql: `SELECT tipo, nombre, parroquia, municipio, estado, comercio, tipologia, rutas, COUNT(*) AS emitidas,
                 SUM(canjeada) AS canjeadas, SUM(cancelada) AS canceladas, SUM(vencida) AS vencidas,
                 SUM(cantidad_beneficiarios) AS beneficiarios, SUM(monto_abonado) AS monto_abonado,
                 SUM(canjeada) * 100.0 / COUNT(*) AS tasa_canje
            FROM vr03_demanda_servicios
           WHERE (fecha_visita >= $1 OR $1 IS NULL) AND (fecha_visita <= $2 OR $2 IS NULL)
             AND (estado_credencial = $3 OR $3 IS NULL)
           GROUP BY tipo, nombre, parroquia, municipio, estado, rif_comercio, comercio, tipologia, rutas
           ORDER BY beneficiarios DESC, nombre`,
  },
  rep04_incidencias: {
    roles: ["ente"], params: ["desde", "hasta"],
    sql: `SELECT * FROM vr04_incidencias
           WHERE (fecha_deteccion >= $1 OR $1 IS NULL) AND (fecha_deteccion <= $2 OR $2 IS NULL)`,
  },
  rep05_desempeno: {
    roles: ["ente"], params: ["desde", "hasta"],
    sql: `SELECT ruta, municipio, estado, tipo, nivel_dificultad, recorridos,
                 COUNT(codigo_resena) AS evaluaciones_verificadas, AVG(calificacion) AS calificacion_promedio,
                 AVG(indice_seguridad) AS seguridad_promedio, guias_adscritos
            FROM vr05_desempeno_rutas
           WHERE (fecha_emision >= $1 OR $1 IS NULL) AND (fecha_emision <= $2 OR $2 IS NULL)
           GROUP BY ruta, municipio, estado, tipo, nivel_dificultad, recorridos, guias_adscritos
           ORDER BY COUNT(codigo_resena) = 0, calificacion_promedio DESC, ruta`,
  },
  // Observatorio: visitas por día y estado
  visitas_por_dia: {
    roles: ["ente"], params: [],
    sql: "SELECT estado, fecha, COUNT(*) AS visitas FROM vr01_afluencia GROUP BY estado, fecha ORDER BY fecha, estado",
  },
};
