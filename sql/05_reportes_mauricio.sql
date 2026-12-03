-- =============================================================================
--  RutasVenezuela · Reportes (Mauricio)
--  Autor: Mauricio
--  Reportes: REP-02 (estado de conservación) y REP-04 (incidencias por
--  severidad y estado)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- REP-02: estado de conservación de los hitos por estado y municipio, con el
--         número de incidencias activas que los afectan.
-- Autor: Mauricio · RF-REP-02
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_rep02_conservacion_hitos AS
SELECT h.nombre_estado AS estado, h.nombre_municipio AS municipio,
       count(*)                                                        AS total_hitos,
       count(*) FILTER (WHERE h.estado_operativo = 'disponible')       AS disponibles,
       count(*) FILTER (WHERE h.estado_operativo = 'en restauración')  AS en_restauracion,
       count(*) FILTER (WHERE h.estado_operativo = 'clausurado temporalmente') AS clausurados,
       count(*) FILTER (WHERE EXISTS (SELECT 1 FROM incidencia i
                                       WHERE (i.hito_estado, i.hito_municipio, i.hito_parroquia, i.hito_nombre) =
                                             (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre)
                                         AND i.estado = 'activo'))      AS con_incidencia_activa,
       round(100.0 * count(*) FILTER (WHERE h.estado_operativo = 'disponible') / count(*), 1) AS pct_disponible
  FROM hito h
 GROUP BY h.nombre_estado, h.nombre_municipio
 ORDER BY h.nombre_estado, h.nombre_municipio;

-- -----------------------------------------------------------------------------
-- REP-04: incidencias por severidad y estado dentro de un rango de fechas de
--         detección (los dos límites son opcionales).
-- Autor: Mauricio · RF-REP-04
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rep04_incidencias(p_desde date DEFAULT NULL, p_hasta date DEFAULT NULL)
RETURNS TABLE (severidad varchar, estado varchar, incidencias bigint,
               en_hitos bigint, en_vias bigint, dias_promedio_resolucion numeric)
LANGUAGE sql STABLE AS $fn$
    SELECT COALESCE(i.severidad, 'sin asignar'), i.estado, count(*),
           count(*) FILTER (WHERE i.hito_nombre IS NOT NULL),
           count(*) FILTER (WHERE i.via_nombre IS NOT NULL),
           round(avg(i.fecha_estimada_resolucion - i.fecha_hora_deteccion::date), 1)
      FROM incidencia i
     WHERE (p_desde IS NULL OR i.fecha_hora_deteccion::date >= p_desde)
       AND (p_hasta IS NULL OR i.fecha_hora_deteccion::date <= p_hasta)
     GROUP BY i.severidad, i.estado
     ORDER BY array_position(ARRAY['crítico','medio','bajo'], i.severidad::text), i.estado;
$fn$;
