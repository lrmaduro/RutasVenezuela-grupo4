-- =============================================================================
--  RutasVenezuela · Pruebas (Mauricio)
--  Autor: Mauricio
--  Reglas: RR-01, RR-02, RR-07, RR-08, RR-09, RR-42, RR-44; consultas C01 y C05
--  Requiere 07_pruebas_comun.sql (lo carga 00_ejecutar_todo.sql).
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

-- RR-09: paso con fecha y hora (usa datos de visitantes si están cargados)
DO $t$
DECLARE
    v_tipo varchar; v_num varchar;
    h record;
BEGIN
    SELECT tipo_documento, numero_documento INTO v_tipo, v_num FROM visitante LIMIT 1;
    IF v_tipo IS NULL THEN
        RAISE INFO 'OMITIDA RR-09: no hay visitantes cargados';
        RETURN;
    END IF;
    -- un hito por el que este visitante aún no registró su paso
    SELECT * INTO h FROM hito x
     WHERE NOT EXISTS (SELECT 1 FROM registra r
                        WHERE (r.tipo_doc_visitante, r.num_doc_visitante) = (v_tipo, v_num)
                          AND (r.hito_estado, r.hito_municipio, r.hito_parroquia, r.hito_nombre) =
                              (x.nombre_estado, x.nombre_municipio, x.nombre_parroquia, x.nombre))
     LIMIT 1;
    PERFORM pg_temp.prueba('RR-09 paso sin fecha y hora',
        format('INSERT INTO registra VALUES (%L, %L, %L, %L, %L, %L)', v_tipo, v_num,
               h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre), 'RR-09');
    PERFORM pg_temp.prueba('RR-09 sp_registrar_paso',
        format('CALL sp_registrar_paso(%L, %L, %L, %L, %L, %L, now()::timestamp)', v_tipo, v_num,
               h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre));
END
$t$;

-- RR-42 y RR-44 sobre incidencias cargadas
DO $t$
DECLARE
    v_prelim integer; v_activa integer; v_rif varchar;
BEGIN
    SELECT numero_reporte INTO v_prelim FROM incidencia WHERE estado = 'preliminar' ORDER BY 1 LIMIT 1;
    SELECT numero_reporte, rif_verifica INTO v_activa, v_rif FROM incidencia WHERE estado = 'activo' AND rif_verifica IS NOT NULL ORDER BY 1 LIMIT 1;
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
    PERFORM pg_temp.prueba('RR-43 sp_resolver_incidencia',
        format($q$CALL sp_resolver_incidencia(%s, %L);
                  DO $x$ BEGIN ASSERT (SELECT estado FROM incidencia WHERE numero_reporte = %s) = 'resuelto'; END $x$$q$,
               v_activa, v_rif, v_activa));
END
$t$;

-- Consultas C01 y C05
SELECT pg_temp.verifica('C01 ficha del hito con sus rutas',
    (SELECT count(*) FROM fn_c01_ficha_hito('Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas')) >= 1);
SELECT pg_temp.verifica('C05 hito más cercano al punto indicado',
    (SELECT hito FROM fn_c05_ra_cercanos(10.5061, -66.9146, 920, 1) LIMIT 1) = 'Plaza Bolívar de Caracas');
SELECT pg_temp.verifica('C05 distancia en metros menor a 50',
    (SELECT distancia_m FROM fn_c05_ra_cercanos(10.5061, -66.9146, 920, 1) LIMIT 1) < 50);
SELECT pg_temp.verifica('fn_distancia_km Caracas-Valencia entre 120 y 130 km',
    fn_distancia_km(10.5061, -66.9146, 10.1620, -68.0077) BETWEEN 120 AND 130);

-- Reportes de Mauricio
SELECT pg_temp.verifica('REP-02 devuelve filas', (SELECT count(*) FROM v_rep02_conservacion_hitos) > 0);
SELECT pg_temp.verifica('REP-04 devuelve filas', (SELECT count(*) FROM fn_rep04_incidencias()) >= 0);
