-- =============================================================================
--  PARTE DE CARLOTA (comentada)
--  Todo el contenido de este archivo está dentro de un bloque de comentario para
--  que el gestor no lo ejecute. Para activarlo: borrar la línea que abre el
--  comentario (barra-asterisco, justo debajo de este encabezado) y la línea que
--  lo cierra (asterisco-barra, al final del archivo).
-- =============================================================================
/*
-- =============================================================================
--  RutasVenezuela · Reportes (Carlota)
--  Autor: Carlota
--  Reportes: REP-01 (afluencia por hito y ruta), REP-05 (desempeño y calidad de
--  rutas) y REP-07 (disponibilidad operativa de paradas)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- REP-01: afluencia por hito (pasos registrados) y por ruta (recorridos
--         realizados) en un rango de fechas (límites opcionales).
-- Autor: Carlota · RF-REP-01
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rep01_afluencia(p_desde date DEFAULT NULL, p_hasta date DEFAULT NULL)
RETURNS TABLE (tipo text, estado varchar, municipio varchar, nombre varchar,
               visitas bigint, visitantes_distintos bigint)
LANGUAGE sql STABLE AS $fn$
    SELECT 'hito', f.hito_estado, f.hito_municipio, f.hito_nombre,
           count(*), count(DISTINCT (f.tipo_doc_visitante, f.num_doc_visitante))
      FROM registra_fecha_hora f
     WHERE (p_desde IS NULL OR f.fecha_hora::date >= p_desde) AND (p_hasta IS NULL OR f.fecha_hora::date <= p_hasta)
     GROUP BY f.hito_estado, f.hito_municipio, f.hito_nombre
    UNION ALL
    SELECT 'ruta', f.ruta_estado, f.ruta_municipio, f.ruta_nombre,
           count(*), count(DISTINCT (f.tipo_doc_visitante, f.num_doc_visitante))
      FROM realiza_fecha_hora f
     WHERE (p_desde IS NULL OR f.fecha_hora::date >= p_desde) AND (p_hasta IS NULL OR f.fecha_hora::date <= p_hasta)
     GROUP BY f.ruta_estado, f.ruta_municipio, f.ruta_nombre
     ORDER BY 1, 5 DESC, 4;
$fn$;

-- -----------------------------------------------------------------------------
-- REP-05: desempeño y calidad de cada ruta: recorridos, evaluaciones,
--         calificación e índice de seguridad promedio e incidencias activas en
--         las vías que recorre.
-- Autor: Carlota · RF-REP-05
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_rep05_desempeno_rutas AS
SELECT r.nombre_estado AS estado, r.nombre_municipio AS municipio, r.nombre AS ruta, r.nivel_dificultad,
       (SELECT count(*) FROM realiza_fecha_hora f WHERE (f.ruta_estado, f.ruta_municipio, f.ruta_nombre) = (r.nombre_estado, r.nombre_municipio, r.nombre)) AS recorridos,
       (SELECT count(*) FROM evaluacion e WHERE (e.ruta_estado, e.ruta_municipio, e.ruta_nombre) = (r.nombre_estado, r.nombre_municipio, r.nombre)) AS evaluaciones,
       (SELECT round(avg(e.calificacion), 2) FROM evaluacion e WHERE (e.ruta_estado, e.ruta_municipio, e.ruta_nombre) = (r.nombre_estado, r.nombre_municipio, r.nombre)) AS calificacion_promedio,
       (SELECT round(avg(e.indice_seguridad), 2) FROM evaluacion e WHERE (e.ruta_estado, e.ruta_municipio, e.ruta_nombre) = (r.nombre_estado, r.nombre_municipio, r.nombre)) AS seguridad_promedio,
       (SELECT count(*) FROM incidencia i
          JOIN transcurrido t ON (t.via_estado, t.via_municipio, t.via_nombre) = (i.via_estado, i.via_municipio, i.via_nombre)
         WHERE (t.ruta_estado, t.ruta_municipio, t.ruta_nombre) = (r.nombre_estado, r.nombre_municipio, r.nombre)
           AND i.estado = 'activo') AS incidencias_activas_en_vias
  FROM ruta r
 ORDER BY calificacion_promedio DESC NULLS LAST, recorridos DESC;

-- -----------------------------------------------------------------------------
-- REP-07: disponibilidad operativa de las paradas: estado, vías adyacentes
--         habilitadas o cerradas e incidencias activas en esas vías.
-- Autor: Carlota · RF-REP-07
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_rep07_disponibilidad_paradas AS
SELECT p.codigo_terminal, p.nombre AS parada, p.nombre_modalidad AS modalidad, p.estado_operativo,
       p.hora_apertura, p.hora_cierre,
       count(v.nombre) FILTER (WHERE v.estado_habilitacion = 'habilitada') AS vias_habilitadas,
       count(v.nombre) FILTER (WHERE v.estado_habilitacion <> 'habilitada') AS vias_cerradas,
       count(DISTINCT i.numero_reporte) FILTER (WHERE i.estado = 'activo') AS incidencias_activas,
       (p.estado_operativo = 'activa'
        AND count(v.nombre) FILTER (WHERE v.estado_habilitacion = 'habilitada') > 0) AS operativa
  FROM parada p
  LEFT JOIN adyacente_a a ON a.codigo_terminal = p.codigo_terminal
  LEFT JOIN via v ON (v.nombre_estado, v.nombre_municipio, v.nombre) = (a.via_estado, a.via_municipio, a.via_nombre)
  LEFT JOIN incidencia i ON (i.via_estado, i.via_municipio, i.via_nombre) = (v.nombre_estado, v.nombre_municipio, v.nombre)
 GROUP BY p.codigo_terminal, p.nombre, p.nombre_modalidad, p.estado_operativo, p.hora_apertura, p.hora_cierre
 ORDER BY p.nombre;
*/
