-- =============================================================================
--  PARTE DE LUIS (comentada)
--  Todo el contenido de este archivo está dentro de un bloque de comentario para
--  que el gestor no lo ejecute. Para activarlo: borrar la línea que abre el
--  comentario (barra-asterisco, justo debajo de este encabezado) y la línea que
--  lo cierra (asterisco-barra, al final del archivo).
-- =============================================================================
/*
-- =============================================================================
--  RutasVenezuela · Reportes (Luis)
--  Autor: Luis
--  Reportes: REP-03 (demanda de servicios) y REP-06 (experiencias por comercio
--  y guía)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- REP-03: demanda de servicios medida en credenciales, por comercio, servicio y
--         tipología, con beneficiarios y monto abonado. Parámetros opcionales:
--         comercio (RIF) y tipología.
-- Autor: Luis · RF-REP-03
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rep03_demanda_servicios(p_rif varchar DEFAULT NULL, p_tipologia varchar DEFAULT NULL)
RETURNS TABLE (comercio varchar, rif varchar, servicio varchar, tipologia varchar,
               credenciales bigint, canjeadas bigint, beneficiarios bigint, monto_abonado numeric)
LANGUAGE sql STABLE AS $fn$
    SELECT m.razon_social, m.rif, s.nombre, s.tipologia,
           count(c.codigo_verificacion),
           count(c.codigo_verificacion) FILTER (WHERE c.estado = 'canjeado'),
           COALESCE(sum(c.cantidad_beneficiarios), 0),
           COALESCE(sum(c.monto_abonado), 0)
      FROM servicio s
      JOIN comercio m ON m.rif = s.rif_comercio
      LEFT JOIN credencial c ON (c.rif_comercio, c.nombre_servicio) = (s.rif_comercio, s.nombre)
     WHERE (p_rif IS NULL OR m.rif = p_rif)
       AND (p_tipologia IS NULL OR s.tipologia = p_tipologia)
     GROUP BY m.razon_social, m.rif, s.nombre, s.tipologia
     ORDER BY 5 DESC, m.razon_social, s.nombre;
$fn$;

-- -----------------------------------------------------------------------------
-- REP-06: experiencias promocionales por comercio y guía, con su ruta, precio,
--         cupo y servicios integrados.
-- Autor: Luis · RF-REP-06
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_rep06_experiencias AS
SELECT m.razon_social AS comercio, g.num_registro_turistico || ' / ' || g.codigo_licencia AS guia,
       e.titulo, e.fecha_activacion, e.fecha_vencimiento, e.ruta_nombre AS ruta,
       e.precio_total, e.porcentaje_descuento, e.cupo_maximo,
       (SELECT count(*) FROM incluye i WHERE (i.exp_titulo, i.exp_fecha_activacion) = (e.titulo, e.fecha_activacion)) AS hitos,
       (SELECT string_agg(x.nombre_servicio, ', ' ORDER BY x.nombre_servicio)
          FROM integra x WHERE (x.exp_titulo, x.exp_fecha_activacion) = (e.titulo, e.fecha_activacion)) AS servicios_integrados
  FROM experiencia e
  JOIN comercio m ON m.rif = e.rif_comercio
  LEFT JOIN guia g ON (g.num_registro_turistico, g.codigo_licencia) = (e.guia_registro, e.guia_licencia)
 ORDER BY m.razon_social, e.fecha_activacion DESC;
*/
