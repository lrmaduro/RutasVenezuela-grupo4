-- =============================================================================
--  PARTE DE LUIS (comentada)
--  Todo el contenido de este archivo está dentro de un bloque de comentario para
--  que el gestor no lo ejecute. Para activarlo: borrar la línea que abre el
--  comentario (barra-asterisco, justo debajo de este encabezado) y la línea que
--  lo cierra (asterisco-barra, al final del archivo).
-- =============================================================================
/*
-- =============================================================================
--  RutasVenezuela · Pruebas (Luis)
--  Autor: Luis
--  Reglas: RR-27, RR-28, RR-29, RR-32, RR-33, RR-36, RR-37, RR-47, RR-48, RR-49;
--  consultas C03, C04 y C07; reportes REP-03 y REP-06
--  Requiere 07_pruebas_comun.sql (lo carga 00_ejecutar_todo.sql).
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

-- RR-36 y RR-37: canje dentro del horario
DO $t$
DECLARE
    c record;
BEGIN
    SELECT * INTO c FROM credencial WHERE estado = 'emitido' AND hito_nombre IS NOT NULL
      AND EXISTS (SELECT 1 FROM horario_visita f WHERE (f.hito_estado, f.hito_municipio, f.hito_parroquia, f.hito_nombre) =
                  (hito_estado, hito_municipio, hito_parroquia, hito_nombre)) LIMIT 1;
    IF c.codigo_verificacion IS NOT NULL THEN
        PERFORM pg_temp.prueba('RR-36 canje de hito fuera del horario',
            format($q$UPDATE credencial SET estado = 'canjeado', fecha_hora_canje = %L::date + time '03:00' WHERE codigo_verificacion = %L$q$,
                   c.fecha_hora_visita, c.codigo_verificacion), 'RR-36');
        PERFORM pg_temp.prueba('RR-36 sp_canjear_credencial dentro del horario',
            format('CALL sp_canjear_credencial(%L, %L::timestamp)', c.codigo_verificacion, c.fecha_hora_visita));
    END IF;
    SELECT * INTO c FROM credencial WHERE estado = 'emitido' AND rif_comercio IS NOT NULL LIMIT 1;
    IF c.codigo_verificacion IS NOT NULL THEN
        PERFORM pg_temp.prueba('RR-37 canje de servicio fuera del horario del comercio',
            format($q$UPDATE credencial SET estado = 'canjeado', fecha_hora_canje = %L::date + time '03:00' WHERE codigo_verificacion = %L$q$,
                   c.fecha_hora_visita, c.codigo_verificacion), 'RR-37');
    END IF;
END
$t$;

-- RR-47, RR-48, RR-49: evaluaciones respaldadas por un recorrido o un paso
DO $t$
DECLARE
    v record; r record; h record;
BEGIN
    -- ruta: visitante sin recorrido
    SELECT vi.tipo_documento AS tipo, vi.numero_documento AS num, ru.nombre_estado AS e, ru.nombre_municipio AS m, ru.nombre AS n INTO r
      FROM visitante vi, ruta ru
     WHERE NOT EXISTS (SELECT 1 FROM realiza z WHERE (z.tipo_doc_visitante, z.num_doc_visitante) = (vi.tipo_documento, vi.numero_documento)
                          AND (z.ruta_estado, z.ruta_municipio, z.ruta_nombre) = (ru.nombre_estado, ru.nombre_municipio, ru.nombre))
     LIMIT 1;
    IF r.tipo IS NOT NULL THEN
        PERFORM pg_temp.prueba('RR-47 evaluar una ruta que no se realizó',
            format($q$INSERT INTO evaluacion (codigo_resena, calificacion, indice_seguridad, fecha_emision, opinion, verificacion_recorrido,
                                              tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre)
                      VALUES ('RES-PRUEBA', 4, 4, CURRENT_DATE, 'prueba', true, %L, %L, %L, %L, %L)$q$, r.tipo, r.num, r.e, r.m, r.n), 'RR-47');
    END IF;
    -- hito: visitante sin paso registrado
    SELECT vi.tipo_documento AS tipo, vi.numero_documento AS num, hi.nombre_estado AS e, hi.nombre_municipio AS m,
           hi.nombre_parroquia AS p, hi.nombre AS n INTO h
      FROM visitante vi, hito hi
     WHERE NOT EXISTS (SELECT 1 FROM registra z WHERE (z.tipo_doc_visitante, z.num_doc_visitante) = (vi.tipo_documento, vi.numero_documento)
                          AND (z.hito_estado, z.hito_municipio, z.hito_parroquia, z.hito_nombre) = (hi.nombre_estado, hi.nombre_municipio, hi.nombre_parroquia, hi.nombre))
     LIMIT 1;
    IF h.tipo IS NOT NULL THEN
        PERFORM pg_temp.prueba('RR-48 evaluar un hito sin paso registrado',
            format($q$INSERT INTO evaluacion (codigo_resena, calificacion, indice_seguridad, fecha_emision, opinion, verificacion_recorrido,
                                              tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre)
                      VALUES ('RES-PRUEBA', 4, 4, CURRENT_DATE, 'prueba', true, %L, %L, %L, %L, %L, %L)$q$, h.tipo, h.num, h.e, h.m, h.p, h.n), 'RR-48');
    END IF;
    -- ruta con respaldo: el trigger calcula verificacion_recorrido (RR-49)
    SELECT f.tipo_doc_visitante AS tipo, f.num_doc_visitante AS num, f.ruta_estado AS e, f.ruta_municipio AS m, f.ruta_nombre AS n INTO v
      FROM realiza_fecha_hora f
     WHERE f.fecha_hora::date <= CURRENT_DATE
       AND NOT EXISTS (SELECT 1 FROM evaluacion x WHERE (x.tipo_doc_visitante, x.num_doc_visitante) = (f.tipo_doc_visitante, f.num_doc_visitante)
                          AND (x.ruta_estado, x.ruta_municipio, x.ruta_nombre) = (f.ruta_estado, f.ruta_municipio, f.ruta_nombre))
     LIMIT 1;
    IF v.tipo IS NOT NULL THEN
        PERFORM pg_temp.prueba('RR-47/RR-49 evaluación de una ruta realizada queda verificada',
            format($q$CALL sp_registrar_evaluacion('RES-PRUEBA', %L, %L, 4::smallint, 4::smallint, 'prueba', %L, %L, %L);
                      DO $x$ BEGIN ASSERT (SELECT verificacion_recorrido FROM evaluacion WHERE codigo_resena = 'RES-PRUEBA'); END $x$$q$,
                   v.tipo, v.num, v.e, v.m, v.n));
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
SELECT pg_temp.verifica('C07 credencial emitida de fecha futura es canjeable',
    (SELECT bool_and(canjeable) FROM fn_c07_validar_credencial((SELECT codigo_verificacion FROM credencial WHERE estado = 'emitido' AND fecha_hora_visita::date >= CURRENT_DATE LIMIT 1))));
SELECT pg_temp.verifica('C07 experiencias vigentes de la ruta',
    (SELECT count(*) FROM fn_c07_experiencias_vigentes('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', CURRENT_DATE)) >= 1);
SELECT pg_temp.verifica('REP-03 devuelve filas', (SELECT count(*) FROM fn_rep03_demanda_servicios()) > 0);
SELECT pg_temp.verifica('REP-06 devuelve una fila por experiencia', (SELECT count(*) FROM v_rep06_experiencias) = (SELECT count(*) FROM experiencia));
*/
