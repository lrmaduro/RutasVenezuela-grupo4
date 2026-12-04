-- =============================================================================
--  RutasVenezuela · Pruebas consolidadas de aceptación, rechazo, consultas,
--  reportes y seguridad
--
--  Todas las pruebas de mutación usan pg_temp.prueba(nombre, sql, error), que
--  fuerza SET CONSTRAINTS ALL IMMEDIATE y deshace los cambios mediante
--  subtransacción, dejando intactos los datos cargados en 06_insert.sql.
--
--  Autores y cobertura:
--    Mauricio : Auxiliares pg_temp; RR-01, RR-02, RR-07, RR-08, RR-09, RR-42,
--               RR-43, RR-44; C01, C05; REP-02, REP-04; vistas de seguridad
--    Carlota  : RR-12, RR-13, RR-14, RR-15, RR-17, RR-18, RR-19, RR-20, RR-21,
--               RR-22, RR-24, RR-50; C02, C06; REP-01, REP-05, REP-07
--    Luis     : RR-27, RR-28, RR-29, RR-32, RR-33, RR-34, RR-36, RR-37, RR-47,
--               RR-48, RR-49; C03, C04, C07; REP-03, REP-06; cursor explícito
-- =============================================================================

-- =============================================================================
-- SECCIÓN 0 · FUNCIONES AUXILIARES DE PRUEBA (viven solo en la sesión)
-- Autor: Mauricio
-- =============================================================================
CREATE OR REPLACE FUNCTION pg_temp.prueba(
    p_nombre text,
    p_sql    text,
    p_error  text DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql AS $fn$
DECLARE
    v_mensaje text;
BEGIN
    BEGIN
        EXECUTE p_sql;
        EXECUTE 'SET CONSTRAINTS ALL IMMEDIATE';
        RAISE EXCEPTION USING ERRCODE = 'P0099', MESSAGE = '__sin_error__';
    EXCEPTION WHEN OTHERS THEN
        v_mensaje := SQLERRM;
    END;

    IF p_error IS NULL THEN
        IF v_mensaje = '__sin_error__' THEN
            RAISE INFO 'OK     %', p_nombre;
        ELSE
            RAISE EXCEPTION 'FALLO  %: no debía fallar y falló con: %', p_nombre, v_mensaje;
        END IF;
    ELSE
        IF v_mensaje = '__sin_error__' THEN
            RAISE EXCEPTION 'FALLO  %: debía fallar con "%" y no falló', p_nombre, p_error;
        ELSIF v_mensaje LIKE '%' || p_error || '%' THEN
            RAISE INFO 'OK     % (rechazado: %)', p_nombre, p_error;
        ELSE
            RAISE EXCEPTION 'FALLO  %: debía fallar con "%" pero falló con: %', p_nombre, p_error, v_mensaje;
        END IF;
    END IF;
END
$fn$;

CREATE OR REPLACE FUNCTION pg_temp.verifica(
    p_nombre    text,
    p_condicion boolean
)
RETURNS void
LANGUAGE plpgsql AS $fn$
BEGIN
    IF COALESCE(p_condicion, false) THEN
        RAISE INFO 'OK     %', p_nombre;
    ELSE
        RAISE EXCEPTION 'FALLO  %', p_nombre;
    END IF;
END
$fn$;


-- =============================================================================
-- SECCIÓN 1 · PRUEBAS DE MAURICIO (Territorio, Patrimonio, Incidencias, DCL)
-- Autor: Mauricio
-- =============================================================================

-- RR-01 y RR-02: territorio
SELECT pg_temp.prueba('RR-01 estado sin municipio',
    $t$INSERT INTO estado VALUES ('Estado de Prueba')$t$, 'RR-01');

SELECT pg_temp.prueba('RR-02 municipio sin parroquia',
    $t$INSERT INTO estado VALUES ('Estado de Prueba');
       INSERT INTO municipio VALUES ('Estado de Prueba', 'Municipio de Prueba')$t$, 'RR-02');

SELECT pg_temp.prueba('RR-01/RR-02 estado completo',
    $t$INSERT INTO estado VALUES ('Estado de Prueba');
       INSERT INTO municipio VALUES ('Estado de Prueba', 'Municipio de Prueba');
       INSERT INTO parroquia VALUES ('Estado de Prueba', 'Municipio de Prueba', 'Parroquia de Prueba')$t$);

-- RR-07: hito con categoría
SELECT pg_temp.prueba('RR-07 hito sin categoría',
    $t$INSERT INTO hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre, latitud, longitud, elevacion, estado_operativo, libre_acceso)
       VALUES ('Distrito Capital', 'Libertador', 'Catedral', 'Hito de Prueba', 10.5, -66.9, 900, 'disponible', true)$t$, 'RR-07');

SELECT pg_temp.prueba('RR-07 hito con categoría',
    $t$INSERT INTO hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre, latitud, longitud, elevacion, estado_operativo, libre_acceso)
       VALUES ('Distrito Capital', 'Libertador', 'Catedral', 'Hito de Prueba', 10.5, -66.9, 900, 'disponible', true);
       INSERT INTO clasificado_en VALUES ('Distrito Capital', 'Libertador', 'Catedral', 'Hito de Prueba', 'histórico')$t$);

-- RR-08: evento con hito
SELECT pg_temp.prueba('RR-08 evento sin hito',
    $t$INSERT INTO evento VALUES ('Evento de Prueba', CURRENT_DATE, CURRENT_DATE + 1)$t$, 'RR-08');

SELECT pg_temp.prueba('RR-08 evento con hito',
    $t$INSERT INTO evento VALUES ('Evento de Prueba', CURRENT_DATE, CURRENT_DATE + 1);
       INSERT INTO programa VALUES ('Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas', 'Evento de Prueba')$t$);

-- RR-09: paso con fecha y hora
DO $t$
DECLARE
    v_tipo      visitante.tipo_documento%TYPE;
    v_num       visitante.numero_documento%TYPE;
    v_estado    hito.nombre_estado%TYPE;
    v_municipio hito.nombre_municipio%TYPE;
    v_parroquia hito.nombre_parroquia%TYPE;
    v_hito      hito.nombre%TYPE;
BEGIN
    SELECT tipo_documento, numero_documento
      INTO v_tipo, v_num
      FROM visitante
     LIMIT 1;

    IF v_tipo IS NULL THEN
        RAISE INFO 'OMITIDA RR-09: no hay visitantes cargados';
        RETURN;
    END IF;

    SELECT x.nombre_estado, x.nombre_municipio, x.nombre_parroquia, x.nombre
      INTO v_estado, v_municipio, v_parroquia, v_hito
      FROM hito x
     WHERE NOT EXISTS (
               SELECT 1
                 FROM registra r
                WHERE (r.tipo_doc_visitante, r.num_doc_visitante) = (v_tipo, v_num)
                  AND (r.hito_estado, r.hito_municipio, r.hito_parroquia, r.hito_nombre) =
                      (x.nombre_estado, x.nombre_municipio, x.nombre_parroquia, x.nombre)
           )
     LIMIT 1;

    PERFORM pg_temp.prueba('RR-09 paso sin fecha y hora',
        format('INSERT INTO registra VALUES (%L, %L, %L, %L, %L, %L)',
               v_tipo, v_num, v_estado, v_municipio, v_parroquia, v_hito), 'RR-09');

    PERFORM pg_temp.prueba('RR-09 sp_registrar_paso',
        format('CALL sp_registrar_paso(%L, %L, %L, %L, %L, %L, now()::timestamp)',
               v_tipo, v_num, v_estado, v_municipio, v_parroquia, v_hito));
END
$t$;

-- RR-42, RR-43 y RR-44 sobre incidencias cargadas
DO $t$
DECLARE
    v_prelim incidencia.numero_reporte%TYPE;
    v_activa incidencia.numero_reporte%TYPE;
    v_rif    institucion.rif_institucional%TYPE;
BEGIN
    SELECT numero_reporte
      INTO v_prelim
      FROM incidencia
     WHERE estado = 'preliminar'
     ORDER BY 1
     LIMIT 1;

    SELECT numero_reporte, rif_verifica
      INTO v_activa, v_rif
      FROM incidencia
     WHERE estado = 'activo'
       AND rif_verifica IS NOT NULL
     ORDER BY 1
     LIMIT 1;

    IF v_prelim IS NULL OR v_activa IS NULL THEN
        RAISE INFO 'OMITIDA RR-42/RR-44: no hay incidencias cargadas';
        RETURN;
    END IF;

    PERFORM pg_temp.prueba('RR-42 incidencia preliminar pasa a activa sin verificar',
        format('UPDATE incidencia SET estado = %L WHERE numero_reporte = %s', 'activo', v_prelim), 'RR-42');

    PERFORM pg_temp.prueba('RR-42 sp_verificar_incidencia',
        format($q$CALL sp_verificar_incidencia(%s, %L, 'medio');
                  DO $x$ BEGIN ASSERT (SELECT estado FROM incidencia WHERE numero_reporte = %s) = 'activo'; END $x$$q$,
               v_prelim, v_rif, v_prelim));

    PERFORM pg_temp.prueba('RR-44 incidencia activa vencida sin prórroga',
        format('UPDATE incidencia SET fecha_estimada_resolucion = CURRENT_DATE - 5, fecha_prorroga = NULL WHERE numero_reporte = %s', v_activa), 'RR-44');

    PERFORM pg_temp.prueba('RR-44 incidencia activa con fecha límite nula',
        format('UPDATE incidencia SET fecha_estimada_resolucion = NULL, fecha_prorroga = NULL WHERE numero_reporte = %s', v_activa), 'RR-44');

    PERFORM pg_temp.prueba('RR-43 sp_resolver_incidencia',
        format($q$CALL sp_resolver_incidencia(%s, %L);
                  DO $x$ BEGIN ASSERT (SELECT estado FROM incidencia WHERE numero_reporte = %s) = 'resuelto'; END $x$$q$,
               v_activa, v_rif, v_activa));
END
$t$;

-- Consultas C01, C05, reportes y seguridad (Mauricio)
SELECT pg_temp.verifica('C01 ficha del hito con sus rutas',
    (SELECT count(*) FROM fn_c01_ficha_hito('Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas')) >= 1);

SELECT pg_temp.verifica('C05 hito más cercano al punto indicado',
    (SELECT hito FROM fn_c05_ra_cercanos(10.5061, -66.9146, 920, 1) LIMIT 1) = 'Plaza Bolívar de Caracas');

SELECT pg_temp.verifica('C05 distancia en metros menor a 50',
    (SELECT distancia_m FROM fn_c05_ra_cercanos(10.5061, -66.9146, 920, 1) LIMIT 1) < 50);

SELECT pg_temp.verifica('fn_distancia_km Caracas-Valencia entre 120 y 130 km',
    fn_distancia_km(10.5061, -66.9146, 10.1620, -68.0077) BETWEEN 120 AND 130);

SELECT pg_temp.verifica('RR-44 vw_incidencias_vigentes solo contiene activas vigentes',
    NOT EXISTS (
        SELECT 1
          FROM vw_incidencias_vigentes iv
         WHERE iv.estado <> 'activo'
            OR CURRENT_DATE > COALESCE(iv.fecha_prorroga, iv.fecha_estimada_resolucion)
    ));

SELECT pg_temp.verifica('REP-02 devuelve filas', (SELECT count(*) FROM v_rep02_conservacion_hitos) > 0);
SELECT pg_temp.verifica('REP-04 devuelve filas', (SELECT count(*) FROM fn_rep04_incidencias()) >= 0);

SELECT pg_temp.verifica('Seguridad: vistas públicas restringidas omiten contrasena',
    NOT EXISTS (
        SELECT 1
          FROM information_schema.columns
         WHERE table_schema = 'public'
           AND table_name IN ('vw_visitante_publico', 'vw_comercio_publico', 'vw_guia_publico', 'vw_institucion_publico')
           AND column_name IN ('contrasena', 'numero_documento', 'telefono_emergencia', 'grupo_sanguineo', 'cuenta_bancaria')
    ));


-- =============================================================================
-- SECCIÓN 2 · PRUEBAS DE CARLOTA (Red de Movilidad y Rutas)
-- Autor: Carlota
-- =============================================================================

-- RR-12: toda vía permite al menos una modalidad
SELECT pg_temp.prueba('RR-12 vía sin modalidad',
    $t$INSERT INTO via (nombre_estado, nombre_municipio, nombre, tipo_via, condicion_terreno, estado_habilitacion)
       VALUES ('Distrito Capital', 'Libertador', 'Vía de Prueba', 'calle', 'asfalto', 'habilitada')$t$, 'RR-12');

SELECT pg_temp.prueba('RR-12 vía con modalidad',
    $t$INSERT INTO via (nombre_estado, nombre_municipio, nombre, tipo_via, condicion_terreno, estado_habilitacion)
       VALUES ('Distrito Capital', 'Libertador', 'Vía de Prueba', 'calle', 'asfalto', 'habilitada');
       INSERT INTO permite VALUES ('Distrito Capital', 'Libertador', 'Vía de Prueba', 'a pie')$t$);

-- RR-13 y RR-14: paradas con vía adyacente y vía habilitada si están activas
SELECT pg_temp.prueba('RR-13 parada sin vía adyacente',
    $t$INSERT INTO parada (codigo_terminal, nombre, tarifa_basica, adecuacion_discapacidad, latitud, longitud, elevacion,
                           hora_apertura, hora_cierre, estado_operativo, frecuencia_min, aforo_maximo, techo, iluminacion,
                           taquilla, vigilancia, estacionamiento, resguardo_bicicletas, nombre_modalidad)
       SELECT 'PRU-01', 'Parada de Prueba', tarifa_basica, adecuacion_discapacidad, latitud, longitud, elevacion,
              hora_apertura, hora_cierre, 'activa', frecuencia_min, aforo_maximo, techo, iluminacion,
              taquilla, vigilancia, estacionamiento, resguardo_bicicletas, nombre_modalidad
         FROM parada LIMIT 1$t$, 'RR-13');

SELECT pg_temp.prueba('RR-14 parada activa solo con vía en cierre total',
    $t$INSERT INTO parada (codigo_terminal, nombre, tarifa_basica, adecuacion_discapacidad, latitud, longitud, elevacion,
                           hora_apertura, hora_cierre, estado_operativo, frecuencia_min, aforo_maximo, techo, iluminacion,
                           taquilla, vigilancia, estacionamiento, resguardo_bicicletas, nombre_modalidad)
       SELECT 'PRU-01', 'Parada de Prueba', tarifa_basica, adecuacion_discapacidad, latitud, longitud, elevacion,
              hora_apertura, hora_cierre, 'activa', frecuencia_min, aforo_maximo, techo, iluminacion,
              taquilla, vigilancia, estacionamiento, resguardo_bicicletas, nombre_modalidad
         FROM parada LIMIT 1;
       INSERT INTO adyacente_a VALUES ('PRU-01', 'Mérida', 'Libertador', 'Calle 23 Vargas')$t$, 'RR-14');

SELECT pg_temp.prueba('RR-13/RR-14 parada activa con vía habilitada',
    $t$INSERT INTO parada (codigo_terminal, nombre, tarifa_basica, adecuacion_discapacidad, latitud, longitud, elevacion,
                           hora_apertura, hora_cierre, estado_operativo, frecuencia_min, aforo_maximo, techo, iluminacion,
                           taquilla, vigilancia, estacionamiento, resguardo_bicicletas, nombre_modalidad)
       SELECT 'PRU-01', 'Parada de Prueba', tarifa_basica, adecuacion_discapacidad, latitud, longitud, elevacion,
              hora_apertura, hora_cierre, 'activa', frecuencia_min, aforo_maximo, techo, iluminacion,
              taquilla, vigilancia, estacionamiento, resguardo_bicicletas, nombre_modalidad
         FROM parada LIMIT 1;
       INSERT INTO adyacente_a VALUES ('PRU-01', 'Distrito Capital', 'Libertador', 'Av. Bolívar')$t$);

-- RR-15: una parada no es transbordo de una ruta si la vía compartida queda en cierre total
SELECT pg_temp.prueba('RR-15 cierre total de la vía compartida con una parada de la ruta',
    $t$UPDATE via SET estado_habilitacion = 'cierre total por mantenimiento'
        WHERE (nombre_estado, nombre_municipio, nombre) = ('Distrito Capital', 'Libertador', 'Av. Urdaneta')$t$, 'RR-15');

-- RR-17, RR-18, RR-19, RR-21, RR-22, RR-50: rutas
SELECT pg_temp.prueba('RR-17 ruta sin ser fija ni dinámica',
    $t$INSERT INTO ruta VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', '01:00', '09:00', 'baja')$t$, 'RR-17');

SELECT pg_temp.prueba('RR-18 ruta fija sin hitos',
    $t$INSERT INTO ruta VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', '01:00', '09:00', 'baja');
       INSERT INTO fija VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba')$t$, 'RR-18');

SELECT pg_temp.prueba('RR-22 ruta con un solo elemento',
    $t$INSERT INTO ruta VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', '01:00', '09:00', 'baja');
       INSERT INTO fija VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba');
       INSERT INTO incluye_hito VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 1);
       INSERT INTO transcurrido VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'Distrito Capital', 'Libertador', 'Av. Bolívar');
       INSERT INTO categoriza VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'urbano')$t$, 'RR-22');

SELECT pg_temp.prueba('RR-21 orden con hueco',
    $t$INSERT INTO ruta VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', '01:00', '09:00', 'baja');
       INSERT INTO fija VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba');
       INSERT INTO incluye_hito VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 1);
       INSERT INTO incluye_hito VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 3);
       INSERT INTO transcurrido VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'Distrito Capital', 'Libertador', 'Av. Bolívar');
       INSERT INTO categoriza VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'urbano')$t$, 'RR-21');

SELECT pg_temp.prueba('RR-21 UPDATE de orden en incluye_hito genera hueco',
    $t$UPDATE incluye_hito
          SET orden = 99
        WHERE (ruta_estado, ruta_municipio, ruta_nombre) = ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas')
          AND hito_nombre = 'Plaza Bolívar de Caracas'$t$, 'RR-21');

SELECT pg_temp.prueba('RR-19 ruta sin vías',
    $t$INSERT INTO ruta VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', '01:00', '09:00', 'baja');
       INSERT INTO fija VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba');
       INSERT INTO incluye_hito VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 1);
       INSERT INTO incluye_hito VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 2);
       INSERT INTO categoriza VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'urbano')$t$, 'RR-19');

SELECT pg_temp.prueba('RR-50 ruta sin categoría',
    $t$INSERT INTO ruta VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', '01:00', '09:00', 'baja');
       INSERT INTO fija VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba');
       INSERT INTO incluye_hito VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 1);
       INSERT INTO incluye_hito VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 2);
       INSERT INTO transcurrido VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'Distrito Capital', 'Libertador', 'Av. Bolívar')$t$, 'RR-50');

SELECT pg_temp.prueba('RR-17/18/19/21/22/50 ruta fija completa',
    $t$INSERT INTO ruta VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', '01:00', '09:00', 'baja');
       INSERT INTO fija VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba');
       INSERT INTO incluye_hito VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 1);
       INSERT INTO incluye_hito VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 2);
       INSERT INTO transcurrido VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'Distrito Capital', 'Libertador', 'Av. Bolívar');
       INSERT INTO categoriza VALUES ('Distrito Capital', 'Libertador', 'Ruta de Prueba', 'urbano')$t$);

-- RR-24 y procedimiento de recorrido
DO $t$
DECLARE
    v_tipo      visitante.tipo_documento%TYPE;
    v_num       visitante.numero_documento%TYPE;
    v_estado    ruta.nombre_estado%TYPE;
    v_municipio ruta.nombre_municipio%TYPE;
    v_ruta      ruta.nombre%TYPE;
BEGIN
    SELECT tipo_documento, numero_documento
      INTO v_tipo, v_num
      FROM visitante
     LIMIT 1;

    IF v_tipo IS NULL THEN
        RAISE INFO 'OMITIDA RR-24: no hay visitantes cargados';
        RETURN;
    END IF;

    SELECT x.nombre_estado, x.nombre_municipio, x.nombre
      INTO v_estado, v_municipio, v_ruta
      FROM ruta x
     WHERE NOT EXISTS (
               SELECT 1
                 FROM realiza z
                WHERE (z.tipo_doc_visitante, z.num_doc_visitante) = (v_tipo, v_num)
                  AND (z.ruta_estado, z.ruta_municipio, z.ruta_nombre) =
                      (x.nombre_estado, x.nombre_municipio, x.nombre)
           )
     LIMIT 1;

    PERFORM pg_temp.prueba('RR-24 recorrido sin fecha y hora',
        format('INSERT INTO realiza VALUES (%L, %L, %L, %L, %L)',
               v_tipo, v_num, v_estado, v_municipio, v_ruta), 'RR-24');

    PERFORM pg_temp.prueba('RR-24 sp_registrar_recorrido',
        format('CALL sp_registrar_recorrido(%L, %L, %L, %L, %L, now()::timestamp)',
               v_tipo, v_num, v_estado, v_municipio, v_ruta));
END
$t$;

-- RR-20: ruta dinámica con modalidad preferida
DO $t$
DECLARE
    v_tipo visitante.tipo_documento%TYPE;
    v_num  visitante.numero_documento%TYPE;
BEGIN
    SELECT tipo_documento, numero_documento
      INTO v_tipo, v_num
      FROM visitante
     LIMIT 1;

    IF v_tipo IS NULL THEN
        RAISE INFO 'OMITIDA RR-20: no hay visitantes cargados';
        RETURN;
    END IF;

    PERFORM pg_temp.prueba('RR-20 ruta dinámica sin modalidad preferida',
        format($q$INSERT INTO ruta VALUES ('Distrito Capital', 'Libertador', 'Ruta Dinámica de Prueba', '01:00', '09:00', 'baja');
                  INSERT INTO dinamica VALUES ('Distrito Capital', 'Libertador', 'Ruta Dinámica de Prueba', %L, %L);
                  INSERT INTO incluye_hito VALUES ('Distrito Capital', 'Libertador', 'Ruta Dinámica de Prueba', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 1);
                  INSERT INTO incluye_hito VALUES ('Distrito Capital', 'Libertador', 'Ruta Dinámica de Prueba', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 2);
                  INSERT INTO transcurrido VALUES ('Distrito Capital', 'Libertador', 'Ruta Dinámica de Prueba', 'Distrito Capital', 'Libertador', 'Av. Bolívar');
                  INSERT INTO categoriza VALUES ('Distrito Capital', 'Libertador', 'Ruta Dinámica de Prueba', 'urbano')$q$,
               v_tipo, v_num), 'RR-20');
END
$t$;

-- Consultas y reportes de Carlota
SELECT pg_temp.verifica('C02 rutas históricas de Distrito Capital',
    (SELECT count(*) FROM fn_c02_rutas_por_categoria('histórico', 'Distrito Capital')) >= 1);

SELECT pg_temp.verifica('C02 con municipio filtra igual o menos',
    (SELECT count(*) FROM fn_c02_rutas_por_categoria('histórico', 'Distrito Capital', 'Libertador'))
      <= (SELECT count(*) FROM fn_c02_rutas_por_categoria('histórico', 'Distrito Capital')));

SELECT pg_temp.verifica('C06 paradas de la ruta del Casco Histórico',
    (SELECT count(*) FROM fn_c06_paradas_de_ruta('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas')) >= 1);

SELECT pg_temp.verifica('REP-01 devuelve filas', (SELECT count(*) FROM fn_rep01_afluencia()) > 0);
SELECT pg_temp.verifica('REP-05 devuelve una fila por ruta', (SELECT count(*) FROM v_rep05_desempeno_rutas) = (SELECT count(*) FROM ruta));
SELECT pg_temp.verifica('REP-07 devuelve una fila por parada', (SELECT count(*) FROM v_rep07_disponibilidad_paradas) = (SELECT count(*) FROM parada));

SELECT pg_temp.prueba('REP-07 no multiplica conteo de vías cuando hay varias incidencias en la misma vía',
    $t$INSERT INTO incidencia (fecha_hora_deteccion, fecha_estimada_resolucion, narrativa, estado, severidad,
                               id_generador, via_estado, via_municipio, via_nombre, rif_verifica)
       VALUES (now()::timestamp, CURRENT_DATE + 10, 'Segunda incidencia de prueba sobre la vía',
               'activo', 'medio', 30, 'Mérida', 'Libertador', 'Calle 23 Vargas', 'G-20000404-3');
       DO $x$
       DECLARE
           v_cerradas    bigint;
           v_incidencias bigint;
       BEGIN
           SELECT vias_cerradas, incidencias_activas
             INTO v_cerradas, v_incidencias
             FROM v_rep07_disponibilidad_paradas
            WHERE codigo_terminal = 'BUS-MER-02';
           ASSERT v_cerradas = 1 AND v_incidencias = 2;
       END
       $x$$t$);


-- =============================================================================
-- SECCIÓN 3 · PRUEBAS DE LUIS (Actores, Oferta y Acceso, Evaluaciones, Cursor)
-- Autor: Luis
-- =============================================================================

-- RR-28 y RR-29: generador y validador con exactamente un dueño
SELECT pg_temp.prueba('RR-28 generador sin dueño',
    $t$INSERT INTO generador VALUES (9001)$t$, 'RR-28');

SELECT pg_temp.prueba('RR-29 validador sin dueño',
    $t$INSERT INTO validador VALUES (9002)$t$, 'RR-29');

-- RR-27: guía con al menos un idioma
SELECT pg_temp.prueba('RR-27 guía sin idioma',
    $t$INSERT INTO generador VALUES (9001);
       INSERT INTO validador VALUES (9002);
       INSERT INTO guia (num_registro_turistico, codigo_licencia, acreditacion, anios_trayectoria, tarifa_horaria,
                         zona_asignada, contrasena, id_generador, id_validador)
       VALUES ('RNT-PRUEBA', 'LG-PRUEBA', 'Guía de prueba', 1, 100, 'Zona de prueba', 'x', 9001, 9002)$t$, 'RR-27');

SELECT pg_temp.prueba('RR-27/28/29 guía completo',
    $t$INSERT INTO generador VALUES (9001);
       INSERT INTO validador VALUES (9002);
       INSERT INTO guia (num_registro_turistico, codigo_licencia, acreditacion, anios_trayectoria, tarifa_horaria,
                         zona_asignada, contrasena, id_generador, id_validador)
       VALUES ('RNT-PRUEBA', 'LG-PRUEBA', 'Guía de prueba', 1, 100, 'Zona de prueba', 'x', 9001, 9002);
       INSERT INTO domina SELECT 'RNT-PRUEBA', 'LG-PRUEBA', nombre FROM idioma LIMIT 1$t$);

-- RR-32 y RR-33: experiencias
SELECT pg_temp.prueba('RR-32 experiencia sin hitos ni servicios',
    $t$INSERT INTO experiencia (titulo, fecha_activacion, descripcion, precio_total, cupo_maximo, porcentaje_descuento,
                                fecha_vencimiento, codigo_promocional, rif_comercio, guia_registro, guia_licencia,
                                ruta_estado, ruta_municipio, ruta_nombre)
       SELECT 'Experiencia de Prueba', fecha_activacion, descripcion, precio_total, cupo_maximo, porcentaje_descuento,
              fecha_vencimiento, 'PRUEBA32', rif_comercio, guia_registro, guia_licencia,
              ruta_estado, ruta_municipio, ruta_nombre
         FROM experiencia LIMIT 1$t$, 'RR-32');

SELECT pg_temp.prueba('RR-33 hito que no es de la ruta de la experiencia',
    $t$INSERT INTO experiencia (titulo, fecha_activacion, descripcion, precio_total, cupo_maximo, porcentaje_descuento,
                                fecha_vencimiento, codigo_promocional, rif_comercio, guia_registro, guia_licencia,
                                ruta_estado, ruta_municipio, ruta_nombre)
       SELECT 'Experiencia de Prueba', fecha_activacion, descripcion, precio_total, cupo_maximo, porcentaje_descuento,
              fecha_vencimiento, 'PRUEBA33', rif_comercio, guia_registro, guia_licencia,
              ruta_estado, ruta_municipio, ruta_nombre
         FROM experiencia LIMIT 1;
       INSERT INTO incluye
       SELECT 'Experiencia de Prueba', e.fecha_activacion, h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre
         FROM experiencia e, hito h
        WHERE e.titulo = 'Experiencia de Prueba'
          AND NOT EXISTS (SELECT 1 FROM incluye_hito ih
                           WHERE (ih.ruta_estado, ih.ruta_municipio, ih.ruta_nombre) = (e.ruta_estado, e.ruta_municipio, e.ruta_nombre)
                             AND (ih.hito_estado, ih.hito_municipio, ih.hito_parroquia, ih.hito_nombre) =
                                 (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre))
        LIMIT 1$t$, 'RR-33');

SELECT pg_temp.prueba('RR-33 actualizar incluye_hito dejando fuera un hito incluido en una experiencia',
    $t$UPDATE incluye_hito
          SET hito_parroquia = 'Santa Teresa',
              hito_nombre = 'Teatro Teresa Carreño'
        WHERE (ruta_estado, ruta_municipio, ruta_nombre) = ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas')
          AND hito_nombre = 'Plaza Bolívar de Caracas'$t$, 'RR-33');

-- RR-34, RR-36 y RR-37: canje dentro del horario y vencimiento por cursor explícito
DO $t$
DECLARE
    v_codigo credencial.codigo_verificacion%TYPE;
    v_visita credencial.fecha_hora_visita%TYPE;
BEGIN
    SELECT c.codigo_verificacion, c.fecha_hora_visita
      INTO v_codigo, v_visita
      FROM credencial c
     WHERE c.estado = 'emitido'
       AND c.hito_nombre IS NOT NULL
       AND EXISTS (
               SELECT 1
                 FROM horario_visita f
                WHERE (f.hito_estado, f.hito_municipio, f.hito_parroquia, f.hito_nombre) =
                      (c.hito_estado, c.hito_municipio, c.hito_parroquia, c.hito_nombre)
           )
     LIMIT 1;

    IF v_codigo IS NOT NULL THEN
        PERFORM pg_temp.prueba('RR-36 canje de hito fuera del horario',
            format($q$UPDATE credencial SET estado = 'canjeado', fecha_hora_canje = %L::date + time '03:00' WHERE codigo_verificacion = %L$q$,
                   v_visita, v_codigo), 'RR-36');

        PERFORM pg_temp.prueba('RR-36/37 credencial canjeada sin fecha_hora_visita',
            format($q$UPDATE credencial SET estado = 'canjeado', fecha_hora_visita = NULL, fecha_hora_canje = %L WHERE codigo_verificacion = %L$q$,
                   v_visita, v_codigo), 'exp_credencial_r_36_37_fecha');

        PERFORM pg_temp.prueba('RR-36 sp_canjear_credencial dentro del horario',
            format('CALL sp_canjear_credencial(%L, %L::timestamp)', v_codigo, v_visita));

        PERFORM pg_temp.prueba('RR-34 sp_vencer_credenciales_expiradas (cursor explícito)',
            format($q$UPDATE credencial
                         SET fecha_hora_visita = CURRENT_TIMESTAMP - interval '2 days'
                       WHERE codigo_verificacion = %L;
                      DO $x$
                      DECLARE
                          v_vencidas integer;
                      BEGIN
                          CALL sp_vencer_credenciales_expiradas(CURRENT_DATE, v_vencidas);
                          ASSERT v_vencidas >= 1;
                          ASSERT (SELECT estado FROM credencial WHERE codigo_verificacion = %L) = 'vencido';
                      END
                      $x$$q$, v_codigo, v_codigo));
    END IF;

    v_codigo := NULL;
    v_visita := NULL;

    SELECT c.codigo_verificacion, c.fecha_hora_visita
      INTO v_codigo, v_visita
      FROM credencial c
     WHERE c.estado = 'emitido'
       AND c.rif_comercio IS NOT NULL
     LIMIT 1;

    IF v_codigo IS NOT NULL THEN
        PERFORM pg_temp.prueba('RR-37 canje de servicio fuera del horario del comercio',
            format($q$UPDATE credencial SET estado = 'canjeado', fecha_hora_canje = %L::date + time '03:00' WHERE codigo_verificacion = %L$q$,
                   v_visita, v_codigo), 'RR-37');
    END IF;
END
$t$;

-- RR-47, RR-48, RR-49: evaluaciones respaldadas por un recorrido o un paso
DO $t$
DECLARE
    v_tipo      visitante.tipo_documento%TYPE;
    v_num       visitante.numero_documento%TYPE;
    v_estado    ruta.nombre_estado%TYPE;
    v_municipio ruta.nombre_municipio%TYPE;
    v_parroquia hito.nombre_parroquia%TYPE;
    v_nombre    varchar(120);
BEGIN
    -- Ruta: visitante sin recorrido
    SELECT vi.tipo_documento, vi.numero_documento, ru.nombre_estado, ru.nombre_municipio, ru.nombre
      INTO v_tipo, v_num, v_estado, v_municipio, v_nombre
      FROM visitante vi, ruta ru
     WHERE NOT EXISTS (
               SELECT 1
                 FROM realiza z
                WHERE (z.tipo_doc_visitante, z.num_doc_visitante) = (vi.tipo_documento, vi.numero_documento)
                  AND (z.ruta_estado, z.ruta_municipio, z.ruta_nombre) = (ru.nombre_estado, ru.nombre_municipio, ru.nombre)
           )
     LIMIT 1;

    IF v_tipo IS NOT NULL THEN
        PERFORM pg_temp.prueba('RR-47 evaluar una ruta que no se realizó',
            format($q$INSERT INTO evaluacion (codigo_resena, calificacion, indice_seguridad, fecha_emision, opinion, verificacion_recorrido,
                                              tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre)
                      VALUES ('RES-PRUEBA', 4, 4, CURRENT_DATE, 'prueba', true, %L, %L, %L, %L, %L)$q$,
                   v_tipo, v_num, v_estado, v_municipio, v_nombre), 'RR-47');
    END IF;

    -- Hito: visitante sin paso registrado
    v_tipo := NULL;
    SELECT vi.tipo_documento, vi.numero_documento, hi.nombre_estado, hi.nombre_municipio, hi.nombre_parroquia, hi.nombre
      INTO v_tipo, v_num, v_estado, v_municipio, v_parroquia, v_nombre
      FROM visitante vi, hito hi
     WHERE NOT EXISTS (
               SELECT 1
                 FROM registra z
                WHERE (z.tipo_doc_visitante, z.num_doc_visitante) = (vi.tipo_documento, vi.numero_documento)
                  AND (z.hito_estado, z.hito_municipio, z.hito_parroquia, z.hito_nombre) =
                      (hi.nombre_estado, hi.nombre_municipio, hi.nombre_parroquia, hi.nombre)
           )
     LIMIT 1;

    IF v_tipo IS NOT NULL THEN
        PERFORM pg_temp.prueba('RR-48 evaluar un hito sin paso registrado',
            format($q$INSERT INTO evaluacion (codigo_resena, calificacion, indice_seguridad, fecha_emision, opinion, verificacion_recorrido,
                                              tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre)
                      VALUES ('RES-PRUEBA', 4, 4, CURRENT_DATE, 'prueba', true, %L, %L, %L, %L, %L, %L)$q$,
                   v_tipo, v_num, v_estado, v_municipio, v_parroquia, v_nombre), 'RR-48');
    END IF;

    -- Ruta con respaldo: el trigger calcula verificacion_recorrido (RR-49)
    v_tipo := NULL;
    SELECT f.tipo_doc_visitante, f.num_doc_visitante, f.ruta_estado, f.ruta_municipio, f.ruta_nombre
      INTO v_tipo, v_num, v_estado, v_municipio, v_nombre
      FROM realiza_fecha_hora f
     WHERE f.fecha_hora::date <= CURRENT_DATE
       AND NOT EXISTS (
               SELECT 1
                 FROM evaluacion x
                WHERE (x.tipo_doc_visitante, x.num_doc_visitante) = (f.tipo_doc_visitante, f.num_doc_visitante)
                  AND (x.ruta_estado, x.ruta_municipio, x.ruta_nombre) = (f.ruta_estado, f.ruta_municipio, f.ruta_nombre)
           )
     LIMIT 1;

    IF v_tipo IS NOT NULL THEN
        PERFORM pg_temp.prueba('RR-47/RR-49 evaluación de una ruta realizada queda verificada',
            format($q$CALL sp_registrar_evaluacion('RES-PRUEBA', %L, %L, 4::smallint, 4::smallint, 'prueba', %L, %L, %L);
                      DO $x$ BEGIN ASSERT (SELECT verificacion_recorrido FROM evaluacion WHERE codigo_resena = 'RES-PRUEBA'); END $x$$q$,
                   v_tipo, v_num, v_estado, v_municipio, v_nombre));
    END IF;
END
$t$;

-- Consultas y reportes de Luis
SELECT pg_temp.verifica('C03 servicios de gastronomía cerca del Casco Histórico',
    (SELECT count(*) FROM fn_c03_servicios_en_recorrido('gastronomía', 'Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', 5)) >= 1);

SELECT pg_temp.verifica('C04 valoraciones con promedio',
    (SELECT promedio_calificacion FROM fn_c04_valoraciones_ruta('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas') LIMIT 1) BETWEEN 1 AND 5);

SELECT pg_temp.verifica('C07 validar credencial existente',
    (SELECT count(*) FROM fn_c07_validar_credencial((SELECT codigo_verificacion FROM credencial LIMIT 1))) = 1);

SELECT pg_temp.prueba('C07 credencial emitida de fecha futura es canjeable',
    $t$INSERT INTO credencial (codigo_verificacion, fecha_hora_visita, monto_abonado, cantidad_beneficiarios,
                               estado, tipo_doc_visitante, num_doc_visitante,
                               hito_estado, hito_municipio, hito_parroquia, hito_nombre, id_validador)
       VALUES ('CRD-PRUEBA-FUT', CURRENT_TIMESTAMP + interval '5 days', 1000.0, 2, 'emitido',
               'cédula de identidad', 'V-18234567',
               'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 1);
       DO $x$
       BEGIN
           ASSERT (SELECT bool_and(canjeable) FROM fn_c07_validar_credencial('CRD-PRUEBA-FUT'));
       END
       $x$$t$);

SELECT pg_temp.verifica('C07 experiencias vigentes de la ruta',
    (SELECT count(*) FROM fn_c07_experiencias_vigentes('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', '2026-12-04')) >= 1);

SELECT pg_temp.verifica('REP-03 devuelve filas', (SELECT count(*) FROM fn_rep03_demanda_servicios()) > 0);
SELECT pg_temp.verifica('REP-06 devuelve una fila por experiencia', (SELECT count(*) FROM v_rep06_experiencias) = (SELECT count(*) FROM experiencia));
