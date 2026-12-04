-- =============================================================================
--  RutasVenezuela · Reportes (vistas y funciones PL/pgSQL)
--  Usa SQL estándar (CASE WHEN en lugar de FILTER), JOIN SQL99, parámetros con
--  %TYPE y la vista vw_incidencias_vigentes (RR-44).
--
--  Autores:
--    Carlota  : REP-01, REP-05, REP-07
--    Mauricio : REP-02, REP-04
--    Luis     : REP-03, REP-06
-- =============================================================================

-- -----------------------------------------------------------------------------
-- REP-01: afluencia por hito (pasos registrados) y por ruta (recorridos
--         realizados) en un rango de fechas (límites opcionales).
-- Autor: Carlota · RF-REP-01
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rep01_afluencia(
    p_desde date DEFAULT NULL,
    p_hasta date DEFAULT NULL
)
RETURNS TABLE (
    tipo                 text,
    estado               varchar,
    municipio            varchar,
    nombre               varchar,
    visitas              bigint,
    visitantes_distintos bigint
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public, pg_temp AS $fn$
BEGIN
    RETURN QUERY
    SELECT 'hito'::text,
           f.hito_estado,
           f.hito_municipio,
           f.hito_nombre,
           count(*),
           count(DISTINCT f.tipo_doc_visitante || '|' || f.num_doc_visitante)
      FROM registra_fecha_hora f
     WHERE (p_desde IS NULL OR f.fecha_hora::date >= p_desde)
       AND (p_hasta IS NULL OR f.fecha_hora::date <= p_hasta)
     GROUP BY f.hito_estado, f.hito_municipio, f.hito_nombre
    UNION ALL
    SELECT 'ruta'::text,
           f.ruta_estado,
           f.ruta_municipio,
           f.ruta_nombre,
           count(*),
           count(DISTINCT f.tipo_doc_visitante || '|' || f.num_doc_visitante)
      FROM realiza_fecha_hora f
     WHERE (p_desde IS NULL OR f.fecha_hora::date >= p_desde)
       AND (p_hasta IS NULL OR f.fecha_hora::date <= p_hasta)
     GROUP BY f.ruta_estado, f.ruta_municipio, f.ruta_nombre
     ORDER BY 1, 5 DESC, 4;
END
$fn$;

-- -----------------------------------------------------------------------------
-- REP-02: estado de conservación de los hitos por estado y municipio, con el
--         número de incidencias activas vigentes que los afectan.
-- Autor: Mauricio · RF-REP-02
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_rep02_conservacion_hitos AS
SELECT h.nombre_estado AS estado,
       h.nombre_municipio AS municipio,
       count(*) AS total_hitos,
       sum(CASE WHEN h.estado_operativo = 'disponible' THEN 1 ELSE 0 END) AS disponibles,
       sum(CASE WHEN h.estado_operativo = 'en restauración' THEN 1 ELSE 0 END) AS en_restauracion,
       sum(CASE WHEN h.estado_operativo = 'clausurado temporalmente' THEN 1 ELSE 0 END) AS clausurados,
       sum(CASE
               WHEN EXISTS (
                   SELECT 1
                     FROM vw_incidencias_vigentes iv
                    WHERE (iv.hito_estado, iv.hito_municipio, iv.hito_parroquia, iv.hito_nombre) =
                          (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre)
               ) THEN 1
               ELSE 0
           END) AS con_incidencia_activa,
       round(100.0 * sum(CASE WHEN h.estado_operativo = 'disponible' THEN 1 ELSE 0 END) / count(*), 1) AS pct_disponible
  FROM hito h
 GROUP BY h.nombre_estado, h.nombre_municipio
 ORDER BY h.nombre_estado, h.nombre_municipio;

-- -----------------------------------------------------------------------------
-- REP-03: demanda de servicios medida en credenciales, por comercio, servicio y
--         tipología, con beneficiarios y monto abonado.
-- Autor: Luis · RF-REP-03
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rep03_demanda_servicios(
    p_rif       comercio.rif%TYPE DEFAULT NULL,
    p_tipologia servicio.tipologia%TYPE DEFAULT NULL
)
RETURNS TABLE (
    comercio      varchar,
    rif           varchar,
    servicio      varchar,
    tipologia     varchar,
    credenciales  bigint,
    canjeadas     bigint,
    beneficiarios bigint,
    monto_abonado numeric
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public, pg_temp AS $fn$
BEGIN
    RETURN QUERY
    SELECT m.razon_social,
           m.rif,
           s.nombre,
           s.tipologia,
           count(c.codigo_verificacion),
           sum(CASE WHEN c.estado = 'canjeado' THEN 1 ELSE 0 END)::bigint,
           COALESCE(sum(c.cantidad_beneficiarios), 0)::bigint,
           COALESCE(sum(c.monto_abonado), 0)
      FROM servicio s
      JOIN comercio m
        ON m.rif = s.rif_comercio
      LEFT JOIN credencial c
        ON (c.rif_comercio, c.nombre_servicio) = (s.rif_comercio, s.nombre)
     WHERE (p_rif IS NULL OR m.rif = p_rif)
       AND (p_tipologia IS NULL OR s.tipologia = p_tipologia)
     GROUP BY m.razon_social, m.rif, s.nombre, s.tipologia
     ORDER BY 5 DESC, m.razon_social, s.nombre;
END
$fn$;

-- -----------------------------------------------------------------------------
-- REP-04: incidencias por severidad y estado dentro de un rango de fechas de
--         detección (los dos límites son opcionales).
-- Autor: Mauricio · RF-REP-04
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rep04_incidencias(
    p_desde date DEFAULT NULL,
    p_hasta date DEFAULT NULL
)
RETURNS TABLE (
    severidad                varchar,
    estado                   varchar,
    incidencias              bigint,
    en_hitos                 bigint,
    en_vias                  bigint,
    dias_promedio_resolucion numeric
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public, pg_temp AS $fn$
BEGIN
    RETURN QUERY
    SELECT COALESCE(i.severidad, 'sin asignar'),
           i.estado,
           count(*),
           sum(CASE WHEN i.hito_nombre IS NOT NULL THEN 1 ELSE 0 END)::bigint,
           sum(CASE WHEN i.via_nombre IS NOT NULL THEN 1 ELSE 0 END)::bigint,
           round(avg(i.fecha_estimada_resolucion - i.fecha_hora_deteccion::date), 1)
      FROM incidencia i
     WHERE (p_desde IS NULL OR i.fecha_hora_deteccion::date >= p_desde)
       AND (p_hasta IS NULL OR i.fecha_hora_deteccion::date <= p_hasta)
     GROUP BY i.severidad, i.estado
     ORDER BY array_position(ARRAY['crítico','medio','bajo'], i.severidad::text), i.estado;
END
$fn$;

-- -----------------------------------------------------------------------------
-- REP-05: desempeño y calidad de cada ruta: recorridos, evaluaciones,
--         calificación e índice de seguridad promedio e incidencias activas
--         vigentes en las vías que recorre.
-- Autor: Carlota · RF-REP-05
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_rep05_desempeno_rutas AS
SELECT r.nombre_estado AS estado,
       r.nombre_municipio AS municipio,
       r.nombre AS ruta,
       r.nivel_dificultad,
       (SELECT count(*)
          FROM realiza_fecha_hora f
         WHERE (f.ruta_estado, f.ruta_municipio, f.ruta_nombre) =
               (r.nombre_estado, r.nombre_municipio, r.nombre)) AS recorridos,
       (SELECT count(*)
          FROM evaluacion e
         WHERE (e.ruta_estado, e.ruta_municipio, e.ruta_nombre) =
               (r.nombre_estado, r.nombre_municipio, r.nombre)) AS evaluaciones,
       (SELECT round(avg(e.calificacion), 2)
          FROM evaluacion e
         WHERE (e.ruta_estado, e.ruta_municipio, e.ruta_nombre) =
               (r.nombre_estado, r.nombre_municipio, r.nombre)) AS calificacion_promedio,
       (SELECT round(avg(e.indice_seguridad), 2)
          FROM evaluacion e
         WHERE (e.ruta_estado, e.ruta_municipio, e.ruta_nombre) =
               (r.nombre_estado, r.nombre_municipio, r.nombre)) AS seguridad_promedio,
       (SELECT count(*)
          FROM vw_incidencias_vigentes iv
          JOIN transcurrido t
            ON (t.via_estado, t.via_municipio, t.via_nombre) =
               (iv.via_estado, iv.via_municipio, iv.via_nombre)
         WHERE (t.ruta_estado, t.ruta_municipio, t.ruta_nombre) =
               (r.nombre_estado, r.nombre_municipio, r.nombre)) AS incidencias_activas_en_vias
  FROM ruta r
 ORDER BY calificacion_promedio DESC NULLS LAST, recorridos DESC;

-- -----------------------------------------------------------------------------
-- REP-06: experiencias promocionales por comercio y guía, con su ruta, precio,
--         cupo y servicios integrados.
-- Autor: Luis · RF-REP-06
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_rep06_experiencias AS
SELECT m.razon_social AS comercio,
       g.num_registro_turistico || ' / ' || g.codigo_licencia AS guia,
       e.titulo,
       e.fecha_activacion,
       e.fecha_vencimiento,
       e.ruta_nombre AS ruta,
       e.precio_total,
       e.porcentaje_descuento,
       e.cupo_maximo,
       (SELECT count(*)
          FROM incluye i
         WHERE (i.exp_titulo, i.exp_fecha_activacion) = (e.titulo, e.fecha_activacion)) AS hitos,
       (SELECT string_agg(x.nombre_servicio, ', ' ORDER BY x.nombre_servicio)
          FROM integra x
         WHERE (x.exp_titulo, x.exp_fecha_activacion) = (e.titulo, e.fecha_activacion)) AS servicios_integrados
  FROM experiencia e
  JOIN comercio m
    ON m.rif = e.rif_comercio
  LEFT JOIN guia g
    ON (g.num_registro_turistico, g.codigo_licencia) = (e.guia_registro, e.guia_licencia)
 ORDER BY m.razon_social, e.fecha_activacion DESC;

-- -----------------------------------------------------------------------------
-- REP-07: disponibilidad operativa de las paradas: estado, vías adyacentes
--         habilitadas o cerradas e incidencias activas vigentes en esas vías.
--         Sin doble conteo cuando una vía tiene múltiples incidencias.
-- Autor: Carlota · RF-REP-07
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_rep07_disponibilidad_paradas AS
SELECT p.codigo_terminal,
       p.nombre AS parada,
       p.nombre_modalidad AS modalidad,
       p.estado_operativo,
       p.hora_apertura,
       p.hora_cierre,
       sum(CASE WHEN v.estado_habilitacion = 'habilitada' THEN 1 ELSE 0 END) AS vias_habilitadas,
       sum(CASE WHEN v.nombre IS NOT NULL AND v.estado_habilitacion <> 'habilitada' THEN 1 ELSE 0 END) AS vias_cerradas,
       (SELECT count(DISTINCT iv.numero_reporte)
          FROM adyacente_a a2
          JOIN vw_incidencias_vigentes iv
            ON (iv.via_estado, iv.via_municipio, iv.via_nombre) =
               (a2.via_estado, a2.via_municipio, a2.via_nombre)
         WHERE a2.codigo_terminal = p.codigo_terminal) AS incidencias_activas,
       (p.estado_operativo = 'activa'
        AND sum(CASE WHEN v.estado_habilitacion = 'habilitada' THEN 1 ELSE 0 END) > 0) AS operativa
  FROM parada p
  LEFT JOIN adyacente_a a
    ON a.codigo_terminal = p.codigo_terminal
  LEFT JOIN via v
    ON (v.nombre_estado, v.nombre_municipio, v.nombre) =
       (a.via_estado, a.via_municipio, a.via_nombre)
 GROUP BY p.codigo_terminal, p.nombre, p.nombre_modalidad, p.estado_operativo, p.hora_apertura, p.hora_cierre
 ORDER BY p.nombre;
