-- =============================================================================
--  PARTE DE LUIS (comentada)
--  Todo el contenido de este archivo está dentro de un bloque de comentario para
--  que el gestor no lo ejecute. Para activarlo: borrar la línea que abre el
--  comentario (barra-asterisco, justo debajo de este encabezado) y la línea que
--  lo cierra (asterisco-barra, al final del archivo).
-- =============================================================================
/*
-- =============================================================================
--  RutasVenezuela · Consultas de valor agregado (Luis)
--  Autor: Luis
--  Consultas: C03 (servicios a lo largo de un recorrido), C04 (valoraciones de
--  una ruta) y C07 (validación de credenciales y experiencias vigentes)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- C03: servicios de una tipología ofrecidos por comercios cercanos a los hitos
--      de un recorrido (ruta), con el tiempo estimado de llegada desde el hito
--      más cercano. p_radio_km: cercanía máxima (por defecto 2 km);
--      p_velocidad_kmh: velocidad media supuesta para el traslado (por defecto 30).
-- Autor: Luis · RF-VA-03
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c03_servicios_en_recorrido(p_tipologia varchar, p_estado varchar,
                                                         p_municipio varchar, p_ruta varchar,
                                                         p_radio_km numeric DEFAULT 2,
                                                         p_velocidad_kmh numeric DEFAULT 30)
RETURNS TABLE (comercio varchar, rif varchar, servicio varchar, tipologia varchar,
               hito_mas_cercano varchar, distancia_km numeric, tiempo_estimado_min numeric,
               hora_apertura time, hora_cierre time)
LANGUAGE sql STABLE AS $fn$
    SELECT DISTINCT ON (s.rif_comercio, s.nombre)
           m.razon_social, m.rif, s.nombre, s.tipologia,
           h.nombre, round(fn_distancia_km(m.latitud, m.longitud, h.latitud, h.longitud)::numeric, 2),
           round((fn_distancia_km(m.latitud, m.longitud, h.latitud, h.longitud) / p_velocidad_kmh * 60)::numeric, 0),
           m.hora_apertura, m.hora_cierre
      FROM servicio s
      JOIN comercio m ON m.rif = s.rif_comercio
      JOIN incluye_hito ih ON (ih.ruta_estado, ih.ruta_municipio, ih.ruta_nombre) = (p_estado, p_municipio, p_ruta)
      JOIN hito h ON (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre) =
                     (ih.hito_estado, ih.hito_municipio, ih.hito_parroquia, ih.hito_nombre)
     WHERE s.tipologia = p_tipologia
       AND fn_distancia_km(m.latitud, m.longitud, h.latitud, h.longitud) <= p_radio_km
     ORDER BY s.rif_comercio, s.nombre, fn_distancia_km(m.latitud, m.longitud, h.latitud, h.longitud);
$fn$;

-- -----------------------------------------------------------------------------
-- C04: valoraciones, índice de seguridad y comentarios de una ruta, con el
--      promedio y el total en cada fila.
-- Autor: Luis · RF-VA-04
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c04_valoraciones_ruta(p_estado varchar, p_municipio varchar, p_ruta varchar)
RETURNS TABLE (codigo_resena varchar, fecha_emision date, calificacion smallint, indice_seguridad smallint,
               opinion text, verificada boolean,
               promedio_calificacion numeric, promedio_seguridad numeric, total_evaluaciones bigint)
LANGUAGE sql STABLE AS $fn$
    SELECT e.codigo_resena, e.fecha_emision, e.calificacion, e.indice_seguridad, e.opinion, e.verificacion_recorrido,
           round(avg(e.calificacion) OVER (), 2), round(avg(e.indice_seguridad) OVER (), 2), count(*) OVER ()
      FROM evaluacion e
     WHERE (e.ruta_estado, e.ruta_municipio, e.ruta_nombre) = (p_estado, p_municipio, p_ruta)
     ORDER BY e.fecha_emision DESC, e.codigo_resena;
$fn$;

-- -----------------------------------------------------------------------------
-- C07 (a): validar una credencial por su código de verificación.
--          Es canjeable si está emitida y su fecha de visita es hoy o posterior.
-- Autor: Luis · RF-VA-07
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c07_validar_credencial(p_codigo varchar)
RETURNS TABLE (codigo_verificacion varchar, estado varchar, fecha_hora_visita timestamp,
               titular text, hito varchar, comercio varchar, servicio varchar,
               cantidad_beneficiarios smallint, canjeable boolean)
LANGUAGE sql STABLE AS $fn$
    SELECT c.codigo_verificacion, c.estado, c.fecha_hora_visita,
           v.primer_nombre || ' ' || v.primer_apellido,
           c.hito_nombre, m.razon_social, c.nombre_servicio, c.cantidad_beneficiarios,
           (c.estado = 'emitido' AND c.fecha_hora_visita::date >= CURRENT_DATE)
      FROM credencial c
      JOIN visitante v ON (v.tipo_documento, v.numero_documento) = (c.tipo_doc_visitante, c.num_doc_visitante)
      LEFT JOIN comercio m ON m.rif = c.rif_comercio
     WHERE c.codigo_verificacion = p_codigo;
$fn$;

-- -----------------------------------------------------------------------------
-- C07 (b): experiencias vigentes de un recorrido (ruta) en una fecha dada.
-- Autor: Luis · RF-VA-07
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c07_experiencias_vigentes(p_estado varchar, p_municipio varchar, p_ruta varchar,
                                                        p_fecha date DEFAULT CURRENT_DATE)
RETURNS TABLE (titulo varchar, descripcion text, precio_total numeric, porcentaje_descuento numeric,
               cupo_maximo integer, fecha_activacion date, fecha_vencimiento date, codigo_promocional varchar,
               comercio varchar)
LANGUAGE sql STABLE AS $fn$
    SELECT e.titulo, e.descripcion, e.precio_total, e.porcentaje_descuento, e.cupo_maximo,
           e.fecha_activacion, e.fecha_vencimiento, e.codigo_promocional, m.razon_social
      FROM experiencia e
      JOIN comercio m ON m.rif = e.rif_comercio
     WHERE (e.ruta_estado, e.ruta_municipio, e.ruta_nombre) = (p_estado, p_municipio, p_ruta)
       AND e.fecha_activacion <= p_fecha
       AND (e.fecha_vencimiento IS NULL OR e.fecha_vencimiento >= p_fecha)
     ORDER BY e.fecha_activacion DESC, e.titulo;
$fn$;
*/
