-- =============================================================================
--  PARTE DE CARLOTA (comentada)
--  Todo el contenido de este archivo está dentro de un bloque de comentario para
--  que el gestor no lo ejecute. Para activarlo: borrar la línea que abre el
--  comentario (barra-asterisco, justo debajo de este encabezado) y la línea que
--  lo cierra (asterisco-barra, al final del archivo).
-- =============================================================================
/*
-- =============================================================================
--  RutasVenezuela · Consultas de valor agregado (Carlota)
--  Autor: Carlota
--  Consultas: C02 (rutas por categoría) y C06 (paradas de una ruta)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- C02: rutas de una categoría dentro de un estado o de un municipio.
--      p_municipio es opcional: si es NULL se lista todo el estado.
-- Autor: Carlota · RF-VA-02
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c02_rutas_por_categoria(p_categoria varchar, p_estado varchar,
                                                      p_municipio varchar DEFAULT NULL)
RETURNS TABLE (estado varchar, municipio varchar, ruta varchar, categorias text,
               nivel_dificultad varchar, duracion_estimada interval, mejor_horario_inicio time,
               hitos bigint, paradas bigint)
LANGUAGE sql STABLE AS $fn$
    SELECT r.nombre_estado, r.nombre_municipio, r.nombre,
           (SELECT string_agg(k.nombre_categoria, ', ' ORDER BY k.nombre_categoria)
              FROM categoriza k WHERE (k.ruta_estado, k.ruta_municipio, k.ruta_nombre) = (r.nombre_estado, r.nombre_municipio, r.nombre)),
           r.nivel_dificultad, r.duracion_estimada, r.mejor_horario_inicio,
           (SELECT count(*) FROM incluye_hito ih WHERE (ih.ruta_estado, ih.ruta_municipio, ih.ruta_nombre) = (r.nombre_estado, r.nombre_municipio, r.nombre)),
           (SELECT count(*) FROM incluye_parada ip WHERE (ip.ruta_estado, ip.ruta_municipio, ip.ruta_nombre) = (r.nombre_estado, r.nombre_municipio, r.nombre))
      FROM ruta r
      JOIN categoriza c ON (c.ruta_estado, c.ruta_municipio, c.ruta_nombre) = (r.nombre_estado, r.nombre_municipio, r.nombre)
     WHERE c.nombre_categoria = p_categoria
       AND r.nombre_estado = p_estado
       AND (p_municipio IS NULL OR r.nombre_municipio = p_municipio)
     ORDER BY r.nombre_municipio, r.nombre;
$fn$;

-- -----------------------------------------------------------------------------
-- C06: paradas a lo largo de una ruta cuyas vías compartidas con la ruta están
--      operativas (habilitadas) y no tienen incidencias activas.
-- Autor: Carlota · RF-VA-06
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c06_paradas_de_ruta(p_estado varchar, p_municipio varchar, p_ruta varchar)
RETURNS TABLE (orden smallint, codigo_terminal varchar, parada varchar, modalidad varchar,
               estado_operativo varchar, hora_apertura time, hora_cierre time,
               tarifa_basica numeric, adecuacion_discapacidad boolean, vias_compartidas text)
LANGUAGE sql STABLE AS $fn$
    SELECT ip.orden, p.codigo_terminal, p.nombre, p.nombre_modalidad, p.estado_operativo,
           p.hora_apertura, p.hora_cierre, p.tarifa_basica, p.adecuacion_discapacidad,
           (SELECT string_agg(v.nombre, ', ' ORDER BY v.nombre)
              FROM adyacente_a a
              JOIN transcurrido t ON (t.via_estado, t.via_municipio, t.via_nombre) = (a.via_estado, a.via_municipio, a.via_nombre)
                                 AND (t.ruta_estado, t.ruta_municipio, t.ruta_nombre) = (ip.ruta_estado, ip.ruta_municipio, ip.ruta_nombre)
              JOIN via v ON (v.nombre_estado, v.nombre_municipio, v.nombre) = (a.via_estado, a.via_municipio, a.via_nombre)
             WHERE a.codigo_terminal = p.codigo_terminal)
      FROM incluye_parada ip
      JOIN parada p ON p.codigo_terminal = ip.codigo_terminal
     WHERE (ip.ruta_estado, ip.ruta_municipio, ip.ruta_nombre) = (p_estado, p_municipio, p_ruta)
       AND EXISTS (SELECT 1 FROM adyacente_a a
                     JOIN transcurrido t ON (t.via_estado, t.via_municipio, t.via_nombre) = (a.via_estado, a.via_municipio, a.via_nombre)
                                        AND (t.ruta_estado, t.ruta_municipio, t.ruta_nombre) = (ip.ruta_estado, ip.ruta_municipio, ip.ruta_nombre)
                     JOIN via v ON (v.nombre_estado, v.nombre_municipio, v.nombre) = (a.via_estado, a.via_municipio, a.via_nombre)
                    WHERE a.codigo_terminal = p.codigo_terminal
                      AND v.estado_habilitacion = 'habilitada'
                      AND NOT EXISTS (SELECT 1 FROM incidencia i
                                       WHERE (i.via_estado, i.via_municipio, i.via_nombre) = (v.nombre_estado, v.nombre_municipio, v.nombre)
                                         AND i.estado = 'activo'))
     ORDER BY ip.orden;
$fn$;
*/
