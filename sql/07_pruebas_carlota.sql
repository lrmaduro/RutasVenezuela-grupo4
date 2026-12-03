-- =============================================================================
--  PARTE DE CARLOTA (comentada)
--  Todo el contenido de este archivo está dentro de un bloque de comentario para
--  que el gestor no lo ejecute. Para activarlo: borrar la línea que abre el
--  comentario (barra-asterisco, justo debajo de este encabezado) y la línea que
--  lo cierra (asterisco-barra, al final del archivo).
-- =============================================================================
/*
-- =============================================================================
--  RutasVenezuela · Pruebas (Carlota)
--  Autor: Carlota
--  Reglas: RR-12, RR-13, RR-14, RR-17, RR-18, RR-19, RR-21, RR-22, RR-24, RR-50;
--  consultas C02 y C06; reportes REP-01, REP-05 y REP-07
--  Requiere 07_pruebas_comun.sql (lo carga 00_ejecutar_todo.sql).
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

-- RR-24 y procedimiento de recorrido (usa un visitante cargado)
DO $t$
DECLARE
    v_tipo varchar; v_num varchar; r record;
BEGIN
    SELECT tipo_documento, numero_documento INTO v_tipo, v_num FROM visitante LIMIT 1;
    IF v_tipo IS NULL THEN
        RAISE INFO 'OMITIDA RR-24: no hay visitantes cargados';
        RETURN;
    END IF;
    SELECT * INTO r FROM ruta x
     WHERE NOT EXISTS (SELECT 1 FROM realiza z WHERE (z.tipo_doc_visitante, z.num_doc_visitante) = (v_tipo, v_num)
                          AND (z.ruta_estado, z.ruta_municipio, z.ruta_nombre) = (x.nombre_estado, x.nombre_municipio, x.nombre))
     LIMIT 1;
    PERFORM pg_temp.prueba('RR-24 recorrido sin fecha y hora',
        format('INSERT INTO realiza VALUES (%L, %L, %L, %L, %L)', v_tipo, v_num, r.nombre_estado, r.nombre_municipio, r.nombre), 'RR-24');
    PERFORM pg_temp.prueba('RR-24 sp_registrar_recorrido',
        format('CALL sp_registrar_recorrido(%L, %L, %L, %L, %L, now()::timestamp)', v_tipo, v_num, r.nombre_estado, r.nombre_municipio, r.nombre));
END
$t$;

-- RR-20: ruta dinámica con modalidad preferida
DO $t$
DECLARE
    v_tipo varchar; v_num varchar;
BEGIN
    SELECT tipo_documento, numero_documento INTO v_tipo, v_num FROM visitante LIMIT 1;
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
                  INSERT INTO categoriza VALUES ('Distrito Capital', 'Libertador', 'Ruta Dinámica de Prueba', 'urbano')$q$, v_tipo, v_num), 'RR-20');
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
*/
