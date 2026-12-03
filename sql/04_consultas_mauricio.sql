-- =============================================================================
--  RutasVenezuela · Consultas de valor agregado (Mauricio)
--  Autor: Mauricio
--  Consultas: C01 (ficha del hito y sus rutas) y C05 (realidad aumentada)
--  Cada consulta es una función; se invoca con SELECT * FROM fn_cNN(...).
-- =============================================================================

-- -----------------------------------------------------------------------------
-- C01: ficha de un hito (ubicación, categorías, horario, estado) y las rutas
--      donde está incluido. Un hito sin rutas devuelve una sola fila con los
--      datos de la ficha y las columnas de ruta en NULL.
-- Autor: Mauricio · RF-VA-01
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c01_ficha_hito(p_estado varchar, p_municipio varchar,
                                             p_parroquia varchar, p_hito varchar)
RETURNS TABLE (estado varchar, municipio varchar, parroquia varchar, hito varchar,
               latitud numeric, longitud numeric, elevacion numeric,
               estado_operativo varchar, libre_acceso boolean,
               categorias text, horario_visita text,
               ruta varchar, ruta_municipio varchar, ruta_estado varchar, orden_en_ruta smallint)
LANGUAGE sql STABLE AS $fn$
    SELECT h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre,
           h.latitud, h.longitud, h.elevacion, h.estado_operativo, h.libre_acceso,
           (SELECT string_agg(c.nombre_categoria, ', ' ORDER BY c.nombre_categoria)
              FROM clasificado_en c
             WHERE (c.hito_estado, c.hito_municipio, c.hito_parroquia, c.hito_nombre) =
                   (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre)),
           (SELECT string_agg(f.dia_semana || ' ' || to_char(f.hora_apertura, 'HH24:MI') || '-' || to_char(f.hora_cierre, 'HH24:MI'),
                              '; ' ORDER BY array_position(ARRAY['lunes','martes','miércoles','jueves','viernes','sábado','domingo'], f.dia_semana::text))
              FROM horario_visita f
             WHERE (f.hito_estado, f.hito_municipio, f.hito_parroquia, f.hito_nombre) =
                   (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre)),
           ih.ruta_nombre, ih.ruta_municipio, ih.ruta_estado, ih.orden
      FROM hito h
      LEFT JOIN incluye_hito ih
             ON (ih.hito_estado, ih.hito_municipio, ih.hito_parroquia, ih.hito_nombre) =
                (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre)
     WHERE (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre) =
           (p_estado, p_municipio, p_parroquia, p_hito)
     ORDER BY ih.ruta_estado, ih.ruta_municipio, ih.ruta_nombre;
$fn$;

-- -----------------------------------------------------------------------------
-- C05: realidad aumentada. Dadas latitud, longitud y elevación del dispositivo,
--      devuelve los hitos con anclaje dentro del radio indicado, con el recurso
--      3D, los hipervínculos informativos y la distancia en metros.
--      p_radio_km: radio de búsqueda (por defecto 1 km).
--      p_elevacion es opcional; si se da, se informa la diferencia de elevación
--      con respecto al suelo del anclaje.
-- Autor: Mauricio · RF-VA-05
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c05_ra_cercanos(p_latitud numeric, p_longitud numeric,
                                              p_elevacion numeric DEFAULT NULL,
                                              p_radio_km numeric DEFAULT 1)
RETURNS TABLE (estado varchar, municipio varchar, parroquia varchar, hito varchar,
               id_recurso_3d varchar, hipervinculos text,
               distancia_m numeric, diferencia_elevacion_m numeric, dentro_radio_activacion boolean)
LANGUAGE sql STABLE AS $fn$
    SELECT a.hito_estado, a.hito_municipio, a.hito_parroquia, a.hito_nombre,
           a.id_recurso_3d,
           (SELECT string_agg(v.hipervinculo, E'\n' ORDER BY v.hipervinculo)
              FROM anclaje_hipervinculo v WHERE v.id_recurso_3d = a.id_recurso_3d),
           round((fn_distancia_km(p_latitud, p_longitud, a.latitud, a.longitud) * 1000)::numeric, 1),
           CASE WHEN p_elevacion IS NULL THEN NULL ELSE round(p_elevacion - a.altitud_suelo, 1) END,
           fn_distancia_km(p_latitud, p_longitud, a.latitud, a.longitud) * 1000 <= a.radio_activacion
      FROM anclaje a
     WHERE fn_distancia_km(p_latitud, p_longitud, a.latitud, a.longitud) <= p_radio_km
     ORDER BY 7;
$fn$;
