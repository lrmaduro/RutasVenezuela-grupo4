-- =============================================================================
--  RutasVenezuela · Consultas de valor agregado (PL/pgSQL)
--  Todas las consultas están implementadas como funciones almacenadas en
--  LANGUAGE plpgsql, usando JOIN SQL99, parámetros con %TYPE y la vista
--  vw_incidencias_vigentes (RR-44).
--
--  Autores:
--    Mauricio : C01 (RF-VA-01), C05 (RF-VA-05)
--    Carlota  : C02 (RF-VA-02), C06 (RF-VA-06)
--    Luis     : C03 (RF-VA-03), C04 (RF-VA-04), C07 (RF-VA-07)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- C01: ficha de un hito (ubicación, categorías, horario, estado) y las rutas
--      donde está incluido.
-- Autor: Mauricio · RF-VA-01
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c01_ficha_hito(
    p_estado    hito.nombre_estado%TYPE,
    p_municipio hito.nombre_municipio%TYPE,
    p_parroquia hito.nombre_parroquia%TYPE,
    p_hito      hito.nombre%TYPE
)
RETURNS TABLE (
    estado           varchar,
    municipio        varchar,
    parroquia        varchar,
    hito             varchar,
    latitud          numeric,
    longitud         numeric,
    elevacion        numeric,
    estado_operativo varchar,
    libre_acceso     boolean,
    categorias       text,
    horario_visita   text,
    ruta             varchar,
    ruta_municipio   varchar,
    ruta_estado      varchar,
    orden_en_ruta    smallint
)
LANGUAGE plpgsql STABLE AS $fn$
BEGIN
    RETURN QUERY
    SELECT h.nombre_estado,
           h.nombre_municipio,
           h.nombre_parroquia,
           h.nombre,
           h.latitud,
           h.longitud,
           h.elevacion,
           h.estado_operativo,
           h.libre_acceso,
           (SELECT string_agg(c.nombre_categoria, ', ' ORDER BY c.nombre_categoria)
              FROM clasificado_en c
             WHERE (c.hito_estado, c.hito_municipio, c.hito_parroquia, c.hito_nombre) =
                   (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre)),
           (SELECT string_agg(f.dia_semana || ' ' || to_char(f.hora_apertura, 'HH24:MI') || '-' || to_char(f.hora_cierre, 'HH24:MI'),
                              '; ' ORDER BY array_position(ARRAY['lunes','martes','miércoles','jueves','viernes','sábado','domingo'], f.dia_semana::text))
              FROM horario_visita f
             WHERE (f.hito_estado, f.hito_municipio, f.hito_parroquia, f.hito_nombre) =
                   (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre)),
           ih.ruta_nombre,
           ih.ruta_municipio,
           ih.ruta_estado,
           ih.orden
      FROM hito h
      LEFT JOIN incluye_hito ih
        ON (ih.hito_estado, ih.hito_municipio, ih.hito_parroquia, ih.hito_nombre) =
           (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre)
     WHERE (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre) =
           (p_estado, p_municipio, p_parroquia, p_hito)
     ORDER BY ih.ruta_estado, ih.ruta_municipio, ih.ruta_nombre;
END
$fn$;

-- -----------------------------------------------------------------------------
-- C02: rutas de una categoría dentro de un estado o de un municipio.
--      p_municipio es opcional: si es NULL se lista todo el estado.
-- Autor: Carlota · RF-VA-02
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c02_rutas_por_categoria(
    p_categoria categoria.nombre%TYPE,
    p_estado    ruta.nombre_estado%TYPE,
    p_municipio ruta.nombre_municipio%TYPE DEFAULT NULL
)
RETURNS TABLE (
    estado               varchar,
    municipio            varchar,
    ruta                 varchar,
    categorias           text,
    nivel_dificultad     varchar,
    duracion_estimada    interval,
    mejor_horario_inicio time,
    hitos                bigint,
    paradas              bigint
)
LANGUAGE plpgsql STABLE AS $fn$
BEGIN
    RETURN QUERY
    SELECT r.nombre_estado,
           r.nombre_municipio,
           r.nombre,
           (SELECT string_agg(k.nombre_categoria, ', ' ORDER BY k.nombre_categoria)
              FROM categoriza k
             WHERE (k.ruta_estado, k.ruta_municipio, k.ruta_nombre) =
                   (r.nombre_estado, r.nombre_municipio, r.nombre)),
           r.nivel_dificultad,
           r.duracion_estimada,
           r.mejor_horario_inicio,
           (SELECT count(*)
              FROM incluye_hito ih
             WHERE (ih.ruta_estado, ih.ruta_municipio, ih.ruta_nombre) =
                   (r.nombre_estado, r.nombre_municipio, r.nombre)),
           (SELECT count(*)
              FROM incluye_parada ip
             WHERE (ip.ruta_estado, ip.ruta_municipio, ip.ruta_nombre) =
                   (r.nombre_estado, r.nombre_municipio, r.nombre))
      FROM ruta r
      JOIN categoriza c
        ON (c.ruta_estado, c.ruta_municipio, c.ruta_nombre) =
           (r.nombre_estado, r.nombre_municipio, r.nombre)
     WHERE c.nombre_categoria = p_categoria
       AND r.nombre_estado = p_estado
       AND (p_municipio IS NULL OR r.nombre_municipio = p_municipio)
     ORDER BY r.nombre_municipio, r.nombre;
END
$fn$;

-- -----------------------------------------------------------------------------
-- C03: servicios de una tipología ofrecidos por comercios cercanos a los hitos
--      de un recorrido (ruta), con el tiempo estimado de llegada desde el hito
--      más cercano (SQL estándar con ROW_NUMBER).
-- Autor: Luis · RF-VA-03
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c03_servicios_en_recorrido(
    p_tipologia     servicio.tipologia%TYPE,
    p_estado        ruta.nombre_estado%TYPE,
    p_municipio     ruta.nombre_municipio%TYPE,
    p_ruta          ruta.nombre%TYPE,
    p_radio_km      numeric DEFAULT 2,
    p_velocidad_kmh numeric DEFAULT 30
)
RETURNS TABLE (
    comercio            varchar,
    rif                 varchar,
    servicio            varchar,
    tipologia           varchar,
    hito_mas_cercano    varchar,
    distancia_km        numeric,
    tiempo_estimado_min numeric,
    hora_apertura       time,
    hora_cierre         time
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public, pg_temp AS $fn$
BEGIN
    IF p_velocidad_kmh IS NULL OR p_velocidad_kmh <= 0 THEN
        RAISE EXCEPTION 'La velocidad promedio debe ser mayor que cero';
    END IF;

    RETURN QUERY
    SELECT candidatos.razon_social,
           candidatos.rif_comercio,
           candidatos.nombre_servicio,
           candidatos.tipologia_servicio,
           candidatos.nombre_hito,
           round(candidatos.dist_km::numeric, 2),
           round((candidatos.dist_km / p_velocidad_kmh * 60)::numeric, 0),
           candidatos.hora_apertura,
           candidatos.hora_cierre
      FROM (
            SELECT m.razon_social,
                   s.rif_comercio,
                   s.nombre AS nombre_servicio,
                   s.tipologia AS tipologia_servicio,
                   h.nombre AS nombre_hito,
                   fn_distancia_km(m.latitud, m.longitud, h.latitud, h.longitud) AS dist_km,
                   m.hora_apertura,
                   m.hora_cierre,
                   row_number() OVER (
                       PARTITION BY s.rif_comercio, s.nombre
                       ORDER BY fn_distancia_km(m.latitud, m.longitud, h.latitud, h.longitud), h.nombre
                   ) AS posicion_cercania
              FROM servicio s
              JOIN comercio m
                ON m.rif = s.rif_comercio
              JOIN incluye_hito ih
                ON (ih.ruta_estado, ih.ruta_municipio, ih.ruta_nombre) =
                   (p_estado, p_municipio, p_ruta)
              JOIN hito h
                ON (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre) =
                   (ih.hito_estado, ih.hito_municipio, ih.hito_parroquia, ih.hito_nombre)
             WHERE s.tipologia = p_tipologia
               AND fn_distancia_km(m.latitud, m.longitud, h.latitud, h.longitud) <= p_radio_km
           ) candidatos
     WHERE candidatos.posicion_cercania = 1
     ORDER BY candidatos.dist_km, candidatos.razon_social, candidatos.nombre_servicio;
END
$fn$;

-- -----------------------------------------------------------------------------
-- C04: valoraciones, índice de seguridad y comentarios de una ruta, con el
--      promedio y el total en cada fila.
-- Autor: Luis · RF-VA-04
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c04_valoraciones_ruta(
    p_estado    ruta.nombre_estado%TYPE,
    p_municipio ruta.nombre_municipio%TYPE,
    p_ruta      ruta.nombre%TYPE
)
RETURNS TABLE (
    codigo_resena         varchar,
    fecha_emision         date,
    calificacion          smallint,
    indice_seguridad      smallint,
    opinion               text,
    verificada            boolean,
    promedio_calificacion numeric,
    promedio_seguridad    numeric,
    total_evaluaciones    bigint
)
LANGUAGE plpgsql STABLE AS $fn$
BEGIN
    RETURN QUERY
    SELECT e.codigo_resena,
           e.fecha_emision,
           e.calificacion,
           e.indice_seguridad,
           e.opinion,
           e.verificacion_recorrido,
           round(avg(e.calificacion) OVER (), 2),
           round(avg(e.indice_seguridad) OVER (), 2),
           count(*) OVER ()
      FROM evaluacion e
     WHERE (e.ruta_estado, e.ruta_municipio, e.ruta_nombre) = (p_estado, p_municipio, p_ruta)
     ORDER BY e.fecha_emision DESC, e.codigo_resena;
END
$fn$;

-- -----------------------------------------------------------------------------
-- C05: realidad aumentada. Dadas latitud, longitud y elevación del dispositivo,
--      devuelve los hitos con anclaje dentro del radio indicado, sus
--      hipervínculos y la distancia en metros.
-- Autor: Mauricio · RF-VA-05
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c05_ra_cercanos(
    p_latitud   anclaje.latitud%TYPE,
    p_longitud  anclaje.longitud%TYPE,
    p_elevacion anclaje.altitud_suelo%TYPE DEFAULT NULL,
    p_radio_km  numeric DEFAULT 1
)
RETURNS TABLE (
    estado                  varchar,
    municipio               varchar,
    parroquia               varchar,
    hito                    varchar,
    id_recurso_3d           varchar,
    hipervinculos           text,
    distancia_m             numeric,
    diferencia_elevacion_m  numeric,
    dentro_radio_activacion boolean
)
LANGUAGE plpgsql STABLE AS $fn$
BEGIN
    RETURN QUERY
    SELECT a.hito_estado,
           a.hito_municipio,
           a.hito_parroquia,
           a.hito_nombre,
           a.id_recurso_3d,
           (SELECT string_agg(v.hipervinculo, E'\n' ORDER BY v.hipervinculo)
              FROM anclaje_hipervinculo v
             WHERE v.id_recurso_3d = a.id_recurso_3d),
           round((fn_distancia_km(p_latitud, p_longitud, a.latitud, a.longitud) * 1000)::numeric, 1),
           CASE
               WHEN p_elevacion IS NULL THEN NULL
               ELSE round(p_elevacion - a.altitud_suelo, 1)
           END,
           fn_distancia_km(p_latitud, p_longitud, a.latitud, a.longitud) * 1000 <= a.radio_activacion
      FROM anclaje a
     WHERE fn_distancia_km(p_latitud, p_longitud, a.latitud, a.longitud) <= p_radio_km
     ORDER BY 7;
END
$fn$;

-- -----------------------------------------------------------------------------
-- C06: paradas a lo largo de una ruta cuyas vías compartidas con la ruta están
--      habilitadas y no tienen incidencias activas vigentes (vw_incidencias_vigentes).
-- Autor: Carlota · RF-VA-06, RR-14, RR-15, RR-44
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c06_paradas_de_ruta(
    p_estado    ruta.nombre_estado%TYPE,
    p_municipio ruta.nombre_municipio%TYPE,
    p_ruta      ruta.nombre%TYPE
)
RETURNS TABLE (
    orden                   smallint,
    codigo_terminal         varchar,
    parada                  varchar,
    modalidad               varchar,
    estado_operativo        varchar,
    hora_apertura           time,
    hora_cierre             time,
    tarifa_basica           numeric,
    adecuacion_discapacidad boolean,
    vias_compartidas        text
)
LANGUAGE plpgsql STABLE AS $fn$
BEGIN
    RETURN QUERY
    SELECT ip.orden,
           p.codigo_terminal,
           p.nombre,
           p.nombre_modalidad,
           p.estado_operativo,
           p.hora_apertura,
           p.hora_cierre,
           p.tarifa_basica,
           p.adecuacion_discapacidad,
           (SELECT string_agg(v.nombre, ', ' ORDER BY v.nombre)
              FROM adyacente_a a
              JOIN transcurrido t
                ON (t.via_estado, t.via_municipio, t.via_nombre) =
                   (a.via_estado, a.via_municipio, a.via_nombre)
               AND (t.ruta_estado, t.ruta_municipio, t.ruta_nombre) =
                   (ip.ruta_estado, ip.ruta_municipio, ip.ruta_nombre)
              JOIN via v
                ON (v.nombre_estado, v.nombre_municipio, v.nombre) =
                   (a.via_estado, a.via_municipio, a.via_nombre)
             WHERE a.codigo_terminal = p.codigo_terminal)
      FROM incluye_parada ip
      JOIN parada p
        ON p.codigo_terminal = ip.codigo_terminal
     WHERE (ip.ruta_estado, ip.ruta_municipio, ip.ruta_nombre) = (p_estado, p_municipio, p_ruta)
       AND EXISTS (
               SELECT 1
                 FROM adyacente_a a
                 JOIN transcurrido t
                   ON (t.via_estado, t.via_municipio, t.via_nombre) =
                      (a.via_estado, a.via_municipio, a.via_nombre)
                  AND (t.ruta_estado, t.ruta_municipio, t.ruta_nombre) =
                      (ip.ruta_estado, ip.ruta_municipio, ip.ruta_nombre)
                 JOIN via v
                   ON (v.nombre_estado, v.nombre_municipio, v.nombre) =
                      (a.via_estado, a.via_municipio, a.via_nombre)
                WHERE a.codigo_terminal = p.codigo_terminal
                  AND v.estado_habilitacion = 'habilitada'
                  AND NOT EXISTS (
                          SELECT 1
                            FROM vw_incidencias_vigentes iv
                           WHERE (iv.via_estado, iv.via_municipio, iv.via_nombre) =
                                 (v.nombre_estado, v.nombre_municipio, v.nombre)
                      )
           )
     ORDER BY ip.orden;
END
$fn$;

-- -----------------------------------------------------------------------------
-- C07 (a): validar una credencial por su código de verificación.
-- Autor: Luis · RF-VA-07
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c07_validar_credencial(
    p_codigo credencial.codigo_verificacion%TYPE
)
RETURNS TABLE (
    codigo_verificacion    varchar,
    estado                 varchar,
    fecha_hora_visita      timestamp,
    titular                text,
    hito                   varchar,
    comercio               varchar,
    servicio               varchar,
    cantidad_beneficiarios smallint,
    canjeable              boolean
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public, pg_temp AS $fn$
BEGIN
    RETURN QUERY
    SELECT c.codigo_verificacion,
           c.estado,
           c.fecha_hora_visita,
           concat_ws(' ', v.primer_nombre, v.primer_apellido),
           c.hito_nombre,
           m.razon_social,
           c.nombre_servicio,
           c.cantidad_beneficiarios,
           (c.estado = 'emitido'
            AND c.fecha_hora_visita IS NOT NULL
            AND c.fecha_hora_visita::date >= CURRENT_DATE)
      FROM credencial c
      JOIN visitante v
        ON (v.tipo_documento, v.numero_documento) = (c.tipo_doc_visitante, c.num_doc_visitante)
      LEFT JOIN comercio m
        ON m.rif = c.rif_comercio
     WHERE c.codigo_verificacion = p_codigo;
END
$fn$;

-- -----------------------------------------------------------------------------
-- C07 (b): experiencias vigentes de un recorrido (ruta) en una fecha dada.
-- Autor: Luis · RF-VA-07
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_c07_experiencias_vigentes(
    p_estado    ruta.nombre_estado%TYPE,
    p_municipio ruta.nombre_municipio%TYPE,
    p_ruta      ruta.nombre%TYPE,
    p_fecha     date DEFAULT CURRENT_DATE
)
RETURNS TABLE (
    titulo               varchar,
    descripcion          text,
    precio_total         numeric,
    porcentaje_descuento numeric,
    cupo_maximo          integer,
    fecha_activacion     date,
    fecha_vencimiento    date,
    codigo_promocional   varchar,
    comercio             varchar
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public, pg_temp AS $fn$
BEGIN
    RETURN QUERY
    SELECT e.titulo,
           e.descripcion,
           e.precio_total,
           e.porcentaje_descuento,
           e.cupo_maximo,
           e.fecha_activacion,
           e.fecha_vencimiento,
           e.codigo_promocional,
           m.razon_social
      FROM experiencia e
      JOIN comercio m
        ON m.rif = e.rif_comercio
     WHERE (e.ruta_estado, e.ruta_municipio, e.ruta_nombre) = (p_estado, p_municipio, p_ruta)
       AND e.fecha_activacion <= p_fecha
       AND (e.fecha_vencimiento IS NULL OR e.fecha_vencimiento >= p_fecha)
     ORDER BY e.fecha_activacion DESC, e.titulo;
END
$fn$;
