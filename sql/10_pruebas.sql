-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  10_pruebas.sql · Pruebas de las restricciones, procedimientos, vistas y reportes.
--  Cada prueba va entre BEGIN y ROLLBACK: no cambia los datos cargados.
--    «debe fallar: RR-xx (texto)»  la base rechaza la operación con ese mensaje
--                                  o con el nombre de esa restricción.
--    «debe funcionar»              la operación termina sin error.
--  Las pruebas de seguridad (sección 7) cambian de cuenta con SET ROLE y esperan
--  el mensaje del servidor en inglés (permission denied ...).
--  En psql los errores esperados se muestran y el script sigue. En pgAdmin se
--  ejecuta bloque por bloque (seleccionar de BEGIN a ROLLBACK y F5).
-- =============================================================================

-- =============================================================================
-- 1. TERRITORIO, PATRIMONIO Y REALIDAD AUMENTADA · Autor: Mauricio
-- =============================================================================
-- debe fallar: RR-01 (debe conservar al menos un municipio)
BEGIN;
DELETE FROM municipio WHERE nombre_estado = 'Distrito Capital';
ROLLBACK;

-- debe fallar: RR-02 (debe conservar al menos una parroquia)
BEGIN;
DELETE FROM parroquia WHERE nombre_estado = 'Falcón' AND nombre_municipio = 'Colina';
ROLLBACK;

-- debe funcionar: RR-01 y RR-02, estado nuevo con su municipio y parroquia, y su borrado en cascada
BEGIN;
CALL sp_registrar_estado('Yaracuy', 'San Felipe', 'San Felipe');
CALL sp_eliminar_territorio('estado', NULL, NULL, 'Yaracuy');
ROLLBACK;

-- debe funcionar: cambiar el nombre de una parroquia, un municipio y un estado con hitos, rutas y evaluaciones
BEGIN;
CALL sp_renombrar_territorio('parroquia', 'Distrito Capital', 'Libertador', 'Catedral', 'Parroquia de prueba');
CALL sp_renombrar_territorio('municipio', 'Distrito Capital', NULL, 'Libertador', 'Municipio de prueba');
CALL sp_renombrar_territorio('estado', NULL, NULL, 'Distrito Capital', 'Estado de prueba');
CALL sp_renombrar_territorio('estado', NULL, NULL, 'Sucre', 'Otro estado de prueba');
ROLLBACK;

-- debe fallar: RR-03 (dom_hito_estado_operativo)
BEGIN;
UPDATE hito SET estado_operativo = 'abierto' WHERE nombre = 'Catedral de Caracas';
ROLLBACK;

-- debe fallar: RR-04 (exp_horario_visita_r_04)
BEGIN;
UPDATE horario_visita SET hora_cierre = '06:00' WHERE hito_nombre = 'Catedral de Caracas';
ROLLBACK;

-- debe fallar: RR-04 (dom_horario_visita_dia_semana)
BEGIN;
UPDATE horario_visita SET dia_semana = 'feriado' WHERE hito_nombre = 'Catedral de Caracas' AND dia_semana = 'lunes';
ROLLBACK;

-- debe fallar: RR-05 (dom_hito_latitud)
BEGIN;
UPDATE hito SET latitud = 95 WHERE nombre = 'Catedral de Caracas';
ROLLBACK;

-- debe fallar: RR-06 (exp_evento_r_06)
BEGIN;
UPDATE evento SET fecha_fin = '2000-01-01' WHERE nombre = 'Feria de la Chinita';
ROLLBACK;

-- debe fallar: RR-07 (debe conservar al menos una categoría)
BEGIN;
DELETE FROM clasificado_en WHERE hito_nombre = 'Plaza Altamira';
ROLLBACK;

-- debe funcionar: RR-07, hito nuevo con su primera categoría
BEGIN;
CALL sp_registrar_hito('Distrito Capital', 'Libertador', 'Catedral', 'Hito de prueba', 10.5, -66.9, 900, 'disponible', TRUE, 'histórico');
ROLLBACK;

-- debe fallar: RR-08 (debe programarse en al menos un hito)
BEGIN;
DELETE FROM programa WHERE nombre_evento = 'Feria de la Chinita';
ROLLBACK;

-- debe funcionar: RR-08, evento nuevo con su primer hito
BEGIN;
CALL sp_registrar_evento('Evento de prueba', '2027-01-10', '2027-01-12', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas');
ROLLBACK;

-- debe fallar: RR-09 (debe conservar al menos una fecha y hora)
BEGIN;
DELETE FROM registra_fecha_hora WHERE num_doc_visitante = 'V-18234567' AND hito_nombre = 'Catedral de Caracas';
ROLLBACK;

-- debe funcionar: RR-09, paso nuevo, corregido y eliminado
BEGIN;
CALL sp_registrar_paso('cédula de identidad', 'V-20111222', 'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', '2026-12-01 10:00');
CALL sp_modificar_paso('cédula de identidad', 'V-20111222', 'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', '2026-12-01 10:00', '2026-12-01 11:00');
CALL sp_eliminar_paso('cédula de identidad', 'V-20111222', 'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', '2026-12-01 11:00');
ROLLBACK;

-- =============================================================================
-- 2. RED DE MOVILIDAD Y RUTAS · Autor: Carlota
-- =============================================================================
-- debe fallar: RR-10 (dom_via_estado_habilitacion)
BEGIN;
UPDATE via SET estado_habilitacion = 'cerrada' WHERE nombre = 'Calle Colón';
ROLLBACK;

-- debe fallar: RR-11 (exp_parada_r_11)
BEGIN;
UPDATE parada SET hora_cierre = '01:00' WHERE codigo_terminal = 'BUS-COR-01';
ROLLBACK;

-- debe fallar: RR-12 (debe permitir al menos una modalidad)
BEGIN;
DELETE FROM permite WHERE via_nombre = 'Calle 23 Vargas';
ROLLBACK;

-- debe fallar: RR-13 (debe ser adyacente a al menos una vía)
BEGIN;
DELETE FROM adyacente_a WHERE codigo_terminal = 'BUS-COR-01';
ROLLBACK;

-- debe fallar: RR-14 (debe conservar una vía adyacente habilitada)
BEGIN;
DELETE FROM adyacente_a WHERE codigo_terminal = 'BUS-CUM-01' AND via_nombre = 'Av. Humboldt';
ROLLBACK;

-- debe fallar: RR-14 (no puede estar activa sin una vía adyacente habilitada)
BEGIN;
UPDATE parada SET estado_operativo = 'activa' WHERE codigo_terminal = 'BUS-MER-02';
ROLLBACK;

-- debe funcionar: RR-14 y RR-15, al cerrar la única vía de una parada, esta pasa a «en mantenimiento» y deja de ser transbordo
BEGIN;
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM vc06_paradas_ruta WHERE codigo_terminal = 'BUS-COR-01' AND habilitada_transbordo) THEN
        RAISE EXCEPTION 'BUS-COR-01 debía ser transbordo antes del cierre';
    END IF;
    CALL sp_modificar_via('Falcón', 'Miranda', 'Av. Los Médanos', 'Falcón', 'Miranda', 'Av. Los Médanos',
                          'avenida', 'asfalto', 'cierre total por mantenimiento');
    IF (SELECT estado_operativo FROM parada WHERE codigo_terminal = 'BUS-COR-01') <> 'en mantenimiento' THEN
        RAISE EXCEPTION 'La parada no pasó a en mantenimiento';
    END IF;
    IF EXISTS (SELECT 1 FROM vc06_paradas_ruta WHERE codigo_terminal = 'BUS-COR-01' AND habilitada_transbordo) THEN
        RAISE EXCEPTION 'La parada sigue como transbordo';
    END IF;
END $$;
ROLLBACK;

-- debe funcionar: RR-14 y RR-15, una parada con otra vía habilitada sigue activa, pero no es transbordo por la vía cerrada
BEGIN;
UPDATE via SET estado_habilitacion = 'cierre total por mantenimiento' WHERE nombre = 'Calle Carabobo';
DO $$
BEGIN
    IF (SELECT estado_operativo FROM parada WHERE codigo_terminal = 'BUS-MCB-02') <> 'activa' THEN
        RAISE EXCEPTION 'La parada tiene otra vía habilitada y debía seguir activa';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM vc06_paradas_ruta
                    WHERE codigo_terminal = 'BUS-MCB-02' AND via_compartida = 'Calle Carabobo'
                      AND NOT via_habilitada AND NOT habilitada_transbordo) THEN
        RAISE EXCEPTION 'C06 ofrece el transbordo por la vía cerrada';
    END IF;
END $$;
ROLLBACK;

-- debe fallar: RR-15 (comparte con la ruta Centro de Maracaibo a Pie una vía con cierre total)
BEGIN;
UPDATE via SET estado_habilitacion = 'cierre total por mantenimiento' WHERE nombre = 'Calle Carabobo';
CALL sp_agregar_parada_ruta('Zulia', 'Maracaibo', 'Centro de Maracaibo a Pie', 'BUS-MCB-02');
ROLLBACK;

-- debe fallar: RR-15 (está cerrada y es adyacente a una parada de la ruta)
BEGIN;
INSERT INTO transcurrido (ruta_estado, ruta_municipio, ruta_nombre, via_estado, via_municipio, via_nombre)
VALUES ('Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná', 'Sucre', 'Sucre', 'Av. Perimetral');
ROLLBACK;

-- debe fallar: RR-13 (debe ser adyacente a al menos una vía)
BEGIN;
CALL sp_registrar_parada('PRUEBA-01', 'Parada sin vía', 10, TRUE, 10.5, -66.9, 900, '06:00', '20:00', 'activa', 'metro',
                         NULL, NULL, NULL);
ROLLBACK;

-- debe funcionar: RR-12, RR-13 y RR-14, vía y parada nuevas
BEGIN;
CALL sp_registrar_via('Falcón', 'Miranda', 'Calle de prueba', 'calle', 'asfalto', 'habilitada', 'autobús');
CALL sp_registrar_parada('BUS-PRU-01', 'Parada de prueba', 20, TRUE, 11.4, -69.6, 20, '06:00', '20:00', 'activa', 'autobús', 'Falcón', 'Miranda', 'Calle de prueba');
ROLLBACK;

-- debe fallar: RR-16 (dom_ruta_nivel_dificultad)
BEGIN;
UPDATE ruta SET nivel_dificultad = 'otra' WHERE nombre = 'Ruta Colonial de Coro';
ROLLBACK;

-- debe fallar: RR-17 (ya es fija; no puede ser también dinámica)
BEGIN;
INSERT INTO dinamica (ruta_estado, ruta_municipio, ruta_nombre, tipo_doc_autor, num_doc_autor)
VALUES ('Falcón', 'Miranda', 'Ruta Colonial de Coro', 'cédula de identidad', 'V-18234567');
ROLLBACK;

-- debe fallar: RR-17 (no puede quedar sin tipo)
BEGIN;
DELETE FROM fija WHERE ruta_nombre = 'Ruta Colonial de Coro';
ROLLBACK;

-- debe fallar: RR-18 (debe conservar al menos un hito)
BEGIN;
INSERT INTO ruta (nombre_estado, nombre_municipio, nombre) VALUES ('Distrito Capital', 'Libertador', 'Ruta de prueba');
CALL sp_agregar_parada_ruta('Distrito Capital', 'Libertador', 'Ruta de prueba', 'MTR-CCS-01');
CALL sp_agregar_parada_ruta('Distrito Capital', 'Libertador', 'Ruta de prueba', 'MTR-CCS-02');
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden)
VALUES ('Distrito Capital', 'Libertador', 'Ruta de prueba', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 3);
DELETE FROM incluye_hito WHERE ruta_nombre = 'Ruta de prueba';
ROLLBACK;

-- debe fallar: RR-21 (solo se puede quitar el último elemento)
BEGIN;
DELETE FROM incluye_hito WHERE ruta_nombre = 'Ruta Colonial de Coro' AND orden = 1;
ROLLBACK;

-- debe fallar: RR-19 (debe transcurrir por al menos una vía)
BEGIN;
DELETE FROM transcurrido WHERE ruta_nombre = 'Mi día en Caracas colonial';
ROLLBACK;

-- debe fallar: RR-20 (debe conservar al menos una modalidad preferida)
BEGIN;
DELETE FROM prefiere WHERE ruta_nombre = 'Mi día en Caracas colonial';
ROLLBACK;

-- debe fallar: RR-21 (el siguiente orden de la ruta)
BEGIN;
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden)
VALUES ('Distrito Capital', 'Libertador', 'Mi día en Caracas colonial', 'MTR-CCS-01', 9);
ROLLBACK;

-- debe fallar: RR-22 (debe tener al menos dos hitos)
BEGIN;
CALL sp_crear_ruta_fija('Ruta de un hito', CAST(60 AS SMALLINT), '09:00', 'baja',
                        'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', NULL, NULL, NULL, NULL,
                        'Distrito Capital', 'Libertador', 'Av. Urdaneta', 'histórico');
ROLLBACK;

-- debe fallar: RR-22 (debe conservar al menos dos elementos)
BEGIN;
DELETE FROM incluye_hito WHERE ruta_nombre = 'Aventura en la Gran Sabana' AND orden = 2;
ROLLBACK;

-- debe fallar: RR-23 (debe estar en el municipio de la ruta)
BEGIN;
INSERT INTO ruta (nombre_estado, nombre_municipio, nombre) VALUES ('Zulia', 'Maracaibo', 'Ruta de prueba');
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden)
VALUES ('Zulia', 'Maracaibo', 'Ruta de prueba', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 1);
ROLLBACK;

-- debe fallar: RR-24 (debe conservar al menos una fecha y hora)
BEGIN;
DELETE FROM realiza_fecha_hora WHERE num_doc_visitante = 'V-20111222';
ROLLBACK;

-- debe fallar: RR-50 (debe conservar al menos una categoría)
BEGIN;
DELETE FROM categoriza WHERE ruta_nombre = 'Mi día en Caracas colonial';
ROLLBACK;

-- debe funcionar: RR-17 a RR-23 y RR-50, ruta dinámica con un tercer hito y una segunda modalidad
BEGIN;
CALL sp_crear_ruta_dinamica('cédula de identidad', 'V-18234567', 'Ruta de prueba', CAST(120 AS SMALLINT), '09:00', 'baja',
                            'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas',
                            'Distrito Capital', 'Libertador', 'Catedral', 'Capitolio Nacional',
                            'Distrito Capital', 'Libertador', 'Av. Urdaneta', 'histórico', 'metro');
CALL sp_agregar_hito_ruta('cédula de identidad', 'V-18234567', 'Distrito Capital', 'Libertador', 'Ruta de prueba',
                          'Distrito Capital', 'Libertador', 'Altagracia', 'Panteón Nacional');
CALL sp_agregar_modalidad_ruta('cédula de identidad', 'V-18234567', 'Distrito Capital', 'Libertador', 'Ruta de prueba', 'autobús');
DELETE FROM ruta WHERE nombre = 'Ruta de prueba';
ROLLBACK;

-- debe funcionar: RR-24, recorrido nuevo y eliminado
BEGIN;
CALL sp_registrar_recorrido('cédula de identidad', 'V-20111222', 'Falcón', 'Miranda', 'Ruta Colonial de Coro', '2026-12-01 08:00');
CALL sp_eliminar_recorrido('cédula de identidad', 'V-20111222', 'Falcón', 'Miranda', 'Ruta Colonial de Coro', '2026-12-01 08:00');
ROLLBACK;

-- =============================================================================
-- 3. ACTORES, OFERTA Y ACCESO · Autor: Luis
-- =============================================================================
-- debe fallar: RR-25 (ak_comercio_razon_social)
BEGIN;
UPDATE comercio SET razon_social = 'Café Ávila Caracas, C.A.' WHERE rif = 'J-30456721-0';
ROLLBACK;

-- debe fallar: RR-26 (ak_institucion_denominacion)
BEGIN;
UPDATE institucion SET denominacion_oficial = 'Instituto Nacional de Parques' WHERE rif_institucional = 'G-20000101-0';
ROLLBACK;

-- debe fallar: RR-27 (debe dominar al menos un idioma)
BEGIN;
DELETE FROM domina WHERE guia_registro = 'RNT-2301';
ROLLBACK;

-- debe fallar: RR-28 (ya pertenece a otro actor)
BEGIN;
UPDATE visitante SET id_generador = 19 WHERE numero_documento = 'V-18234567';
ROLLBACK;

-- debe fallar: RR-29 (ya pertenece a un guía)
BEGIN;
UPDATE comercio SET id_validador = 1 WHERE rif = 'J-30456721-0';
ROLLBACK;

-- debe funcionar: RR-27, RR-28, RR-29 y RR-51, registro de los cuatro actores
BEGIN;
CALL sp_registrar_visitante('cédula de identidad', 'V-99999999', 'Ana', NULL, 'Prueba', NULL, 'Venezuela', NULL, 'O+', 'sha256$prueba', 'español');
CALL sp_registrar_guia('RNT-9999', 'LG-9999', 'Guía de prueba', CAST(3 AS SMALLINT), 500, 'Mérida', 'sha256$prueba', 'español');
CALL sp_registrar_comercio('J-99999999-9', 'Comercio de prueba, C.A.', 'restaurante', 8.6, -71.1, '08:00', '17:00', 'sha256$prueba');
CALL sp_registrar_institucion('G-99999999-9', 'Institución de prueba', 'municipal', 'sha256$prueba');
ROLLBACK;

-- debe fallar: RR-30 (exp_experiencia_r_30)
BEGIN;
UPDATE experiencia SET fecha_vencimiento = fecha_activacion WHERE titulo = 'Caracas Colonial con Café';
ROLLBACK;

-- debe fallar: RR-31 (dom_experiencia_porcentaje_descuento)
BEGIN;
UPDATE experiencia SET porcentaje_descuento = 120 WHERE titulo = 'Caracas Colonial con Café';
ROLLBACK;

-- debe fallar: RR-32 (debe incluir al menos un hito o un servicio)
BEGIN;
DELETE FROM incluye WHERE exp_titulo = 'Ciudad Bolívar, Cuna del Congreso';
ROLLBACK;

-- debe fallar: RR-33 (no forma parte de la ruta de la experiencia)
BEGIN;
INSERT INTO incluye (exp_titulo, exp_fecha_activacion, hito_estado, hito_municipio, hito_parroquia, hito_nombre)
VALUES ('Caracas Colonial con Café', '2026-11-02', 'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt');
ROLLBACK;

-- debe funcionar: RR-32 y RR-33, experiencia nueva de un comercio con un hito y un servicio
BEGIN;
CALL sp_crear_experiencia('comercio', 'J-30456721-0', NULL, 'Experiencia de prueba', '2026-12-10', 'Prueba', 1000, 5, 0,
                          '2027-01-10', NULL, NULL, 'RNT-2520', 'LG-9020', 'Falcón', 'Miranda', 'Ruta Colonial de Coro',
                          'Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', NULL, NULL);
CALL sp_agregar_servicio_experiencia('comercio', 'J-30456721-0', NULL, 'Experiencia de prueba', '2026-12-10', 'J-30456721-0', 'Traslado a Los Médanos');
ROLLBACK;

-- debe fallar: RR-34 (dom_credencial_cantidad_beneficiarios)
BEGIN;
UPDATE credencial SET cantidad_beneficiarios = 0 WHERE codigo_verificacion = 'CRD-2026-0004';
ROLLBACK;

-- debe fallar: RR-35 (exp_credencial_r_35)
BEGIN;
UPDATE credencial SET estado = 'canjeado' WHERE codigo_verificacion = 'CRD-2026-0004';
ROLLBACK;

-- debe fallar: RR-35 (ya fue canjeada y no puede cambiar de estado)
BEGIN;
UPDATE credencial SET estado = 'emitido', fecha_hora_canje = NULL WHERE codigo_verificacion = 'CRD-2026-0001';
ROLLBACK;

-- debe fallar: RR-36 (solo se canjea el día de su visita)
BEGIN;
UPDATE credencial SET fecha_hora_visita = '2030-01-05 10:00' WHERE codigo_verificacion = 'CRD-2026-0004';
CALL sp_canjear_credencial(11, 'CRD-2026-0004');
ROLLBACK;

-- debe fallar: RR-35 (no se puede canjear: está canjeado)
BEGIN;
CALL sp_canjear_credencial(1, 'CRD-2026-0001');
ROLLBACK;

-- debe fallar: RR-36 (exp_credencial_r_36)
BEGIN;
UPDATE credencial SET fecha_hora_canje = '2026-11-15 10:42' WHERE codigo_verificacion = 'CRD-2026-0001';
ROLLBACK;

-- debe fallar: RR-36 (está fuera del horario de visita del hito)
BEGIN;
UPDATE credencial SET fecha_hora_canje = '2026-11-14 23:30' WHERE codigo_verificacion = 'CRD-2026-0001';
ROLLBACK;

-- debe fallar: RR-37 (está fuera del horario de atención del comercio)
BEGIN;
UPDATE credencial SET fecha_hora_canje = '2026-11-28 22:00' WHERE codigo_verificacion = 'CRD-2026-0003';
ROLLBACK;

-- debe fallar: RR-38 (exp_credencial_r_38)
BEGIN;
UPDATE credencial SET rif_comercio = 'J-30678943-2', nombre_servicio = 'Equipo de montaña' WHERE codigo_verificacion = 'CRD-2026-0005';
ROLLBACK;

-- debe fallar: RR-51 (dom_visitante_tipo_documento)
BEGIN;
UPDATE visitante SET tipo_documento = 'licencia' WHERE numero_documento = 'V-24012345';
ROLLBACK;

-- debe funcionar: credencial de una experiencia, cancelación de otra y vencimiento con cursor
BEGIN;
CALL sp_emitir_credencial_experiencia('cédula de identidad', 'V-18234567', 'Caracas Colonial con Café', '2026-11-02', '2027-01-15', CAST(2 AS SMALLINT));
SELECT codigo_verificacion, monto_abonado FROM credencial WHERE codigo_verificacion LIKE 'CRD-2027-%';
CALL sp_cancelar_credencial('cédula de identidad', 'V-27345123', 'CRD-2026-0004');
CALL sp_vencer_credenciales_expiradas('2027-12-31', NULL);
ROLLBACK;

-- debe fallar: cupo (admite un máximo de 20 participantes por grupo)
BEGIN;
CALL sp_emitir_credencial_experiencia('cédula de identidad', 'V-18234567', 'Caracas Colonial con Café', '2026-11-02', '2027-01-15', CAST(21 AS SMALLINT));
ROLLBACK;

-- debe fallar: vigencia (está fuera de la vigencia de la experiencia)
BEGIN;
CALL sp_emitir_credencial_experiencia('cédula de identidad', 'V-18234567', 'Caracas Colonial con Café', '2026-11-02', '2027-04-01', CAST(2 AS SMALLINT));
ROLLBACK;

-- debe fallar: vigencia (está fuera de la vigencia de la experiencia)
BEGIN;
CALL sp_emitir_credencial_experiencia('cédula de identidad', 'V-18234567', 'Caracas Colonial con Café', '2026-11-02', '2026-11-01', CAST(2 AS SMALLINT));
ROLLBACK;

-- debe funcionar: grupo igual al cupo máximo y visita el último día de la vigencia
BEGIN;
CALL sp_emitir_credencial_experiencia('cédula de identidad', 'V-18234567', 'Caracas Colonial con Café', '2026-11-02', '2027-03-31', CAST(20 AS SMALLINT));
ROLLBACK;

-- debe funcionar: inicio de sesión con la contraseña de prueba
BEGIN;
SELECT fn_login('visitante', 'cédula de identidad V-18234567', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d') AS entra,
       fn_login('visitante', 'cédula de identidad V-18234567', 'sha256$otra') AS no_entra;
ROLLBACK;

-- debe funcionar: el guía entra con registro y licencia, y no solo con el registro
BEGIN;
DO $$
DECLARE
    v_hash guia.contrasena%TYPE;
BEGIN
    SELECT contrasena INTO v_hash FROM guia WHERE num_registro_turistico = 'RNT-2301' AND codigo_licencia = 'LG-9001';
    IF NOT fn_login('guia', 'RNT-2301 LG-9001', v_hash) THEN
        RAISE EXCEPTION 'El guía no entra con su registro y su licencia';
    ELSIF fn_login('guia', 'RNT-2301', v_hash) THEN
        RAISE EXCEPTION 'El guía entra solo con su registro';
    END IF;
END $$;
ROLLBACK;

-- =============================================================================
-- 4. INCIDENCIAS · Autor: Mauricio
-- =============================================================================
-- debe fallar: RR-39 (exp_incidencia_r_39)
BEGIN;
UPDATE incidencia SET hito_estado = NULL, hito_municipio = NULL, hito_parroquia = NULL, hito_nombre = NULL WHERE numero_reporte = 3;
ROLLBACK;

-- debe fallar: RR-40 (dom_incidencia_severidad)
BEGIN;
UPDATE incidencia SET severidad = 'grave' WHERE numero_reporte = 3;
ROLLBACK;

-- debe fallar: RR-41 (exp_incidencia_r_41)
BEGIN;
UPDATE incidencia SET fecha_prorroga = '2027-03-01', justificacion = NULL WHERE numero_reporte = 3;
ROLLBACK;

-- debe fallar: RR-41 (La fecha estimada de resolución no puede ser anterior a la fecha de detección)
BEGIN;
CALL sp_reportar_incidencia('visitante', 'cédula de identidad', 'V-18234567', '2026-12-05 10:00', '2026-12-01', 'Prueba', 'bajo',
                            'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
ROLLBACK;

-- debe fallar: RR-41 (La fecha estimada de resolución no puede ser anterior a la fecha de detección)
BEGIN;
CALL sp_reportar_incidencia('ente', 'G-20000101-0', NULL, '2026-12-05 10:00', '2026-12-01', 'Prueba', 'bajo',
                            'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
ROLLBACK;

-- debe fallar: RR-42 (es preliminar si y solo si no la verificó una institución)
BEGIN;
UPDATE incidencia SET estado = 'activo' WHERE numero_reporte = 4;
ROLLBACK;

-- debe fallar: RR-43 (exp_incidencia_r_43)
BEGIN;
UPDATE incidencia SET estado = 'resuelto' WHERE numero_reporte = 3;
ROLLBACK;

-- debe fallar: RR-44 (no puede estar activa)
BEGIN;
UPDATE incidencia SET estado = 'activo', rif_cierra = NULL WHERE numero_reporte = 6;
ROLLBACK;

-- debe fallar: RR-52 (exp_incidencia_r_52)
BEGIN;
UPDATE incidencia SET tramo_fin_latitud = NULL WHERE numero_reporte = 1;
ROLLBACK;

-- debe fallar: RR-52 (El inicio y el fin del tramo deben ser distintos)
BEGIN;
CALL sp_reportar_incidencia('visitante', 'cédula de identidad', 'V-18234567', '2026-12-05 10:00', '2028-01-15', 'Prueba', 'bajo',
                            NULL, NULL, NULL, NULL, 'Zulia', 'Maracaibo', 'Calle Carabobo', 10.64, -71.61, 10.64, -71.61);
ROLLBACK;

-- debe funcionar: RR-44, estado_mostrado es «vencida» solo si la incidencia activa pasó su fecha límite
BEGIN;
ALTER TABLE incidencia DISABLE TRIGGER trg_incidencia_estado;   -- excepción: simula que pasó el tiempo desde que se activó
UPDATE incidencia SET fecha_hora_deteccion = '2026-01-10 08:00', fecha_estimada_resolucion = '2026-01-20' WHERE numero_reporte = 3;
DO $$
BEGIN
    IF (SELECT estado_mostrado FROM va_incidencia WHERE numero_reporte = 3) <> 'vencida' THEN
        RAISE EXCEPTION 'La incidencia con fecha pasada y sin prórroga debía salir vencida';
    END IF;
    UPDATE incidencia SET fecha_prorroga = '2026-01-30', justificacion = 'Prueba' WHERE numero_reporte = 3;
    IF (SELECT estado_mostrado FROM va_incidencia WHERE numero_reporte = 3) <> 'vencida' THEN
        RAISE EXCEPTION 'La incidencia con la prórroga pasada debía salir vencida';
    END IF;
    UPDATE incidencia SET fecha_prorroga = CURRENT_DATE WHERE numero_reporte = 3;   -- excepción: CURRENT_DATE, el último día sigue vigente
    IF (SELECT estado_mostrado FROM va_incidencia WHERE numero_reporte = 3) <> 'activo' THEN
        RAISE EXCEPTION 'La incidencia con prórroga vigente debía salir activo';
    END IF;
    IF (SELECT estado_mostrado FROM va_incidencia WHERE numero_reporte = 6) <> 'resuelto' THEN
        RAISE EXCEPTION 'La incidencia resuelta debía salir resuelto';
    END IF;
END $$;
ROLLBACK;

-- debe funcionar: ciclo completo de una incidencia de un visitante (reporte, verificación, prórroga y cierre)
BEGIN;
CALL sp_reportar_incidencia('visitante', 'cédula de identidad', 'V-18234567', '2026-12-05 10:00', '2028-01-15', 'Prueba', 'bajo',
                            'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
CALL sp_verificar_incidencia('G-20000101-0', 21, 'medio');
CALL sp_prorrogar_incidencia(21, '2028-02-15', 'Faltan materiales', 'medio');
CALL sp_resolver_incidencia('G-20000101-0', 21);
ROLLBACK;

-- debe funcionar: REP-07 cuenta una incidencia nueva en la vía (con su tramo) de la parada BUS-COR-01
BEGIN;
CALL sp_reportar_incidencia('ente', 'G-20000505-4', NULL, '2026-12-05 10:00', '2028-01-15', 'Prueba', 'bajo',
                            NULL, NULL, NULL, NULL, 'Falcón', 'Miranda', 'Av. Los Médanos', 11.415, -69.68, 11.418, -69.676);
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM vr07_disponibilidad_paradas
                    WHERE codigo_terminal = 'BUS-COR-01' AND via = 'Av. Los Médanos'
                      AND incidencias_activas = 1 AND NOT habilitada_transbordo) THEN
        RAISE EXCEPTION 'REP-07 no refleja la incidencia de la vía';
    END IF;
END $$;
ROLLBACK;

-- =============================================================================
-- 5. EVALUACIONES · Autor: Luis
-- =============================================================================
-- debe fallar: RR-45 (exp_evaluacion_r_45)
BEGIN;
UPDATE evaluacion SET ruta_estado = NULL, ruta_municipio = NULL, ruta_nombre = NULL WHERE codigo_resena = 'RES-0001';
ROLLBACK;

-- debe fallar: RR-46 (necesita la calificación y el índice de seguridad)
BEGIN;
CALL sp_registrar_evaluacion('cédula de identidad', 'V-18234567', NULL, NULL, 'Sin estrellas', NULL, NULL, NULL,
                             'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas');
ROLLBACK;

-- debe fallar: RR-46 (dom_evaluacion_calificacion)
BEGIN;
UPDATE evaluacion SET calificacion = 6 WHERE codigo_resena = 'RES-0001';
ROLLBACK;

-- debe fallar: RR-47 (el visitante no ha realizado la ruta)
BEGIN;
CALL sp_registrar_evaluacion('cédula de identidad', 'V-20111222', CAST(5 AS SMALLINT), CAST(5 AS SMALLINT), 'Prueba',
                             'Falcón', 'Miranda', 'Ruta Colonial de Coro', NULL, NULL, NULL, NULL);
ROLLBACK;

-- debe fallar: RR-48 (el visitante no registró su paso por el hito)
BEGIN;
CALL sp_registrar_evaluacion('cédula de identidad', 'V-20111222', CAST(5 AS SMALLINT), CAST(5 AS SMALLINT), 'Prueba',
                             NULL, NULL, NULL, 'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt');
ROLLBACK;

-- debe fallar: RR-47 (respalda una evaluación de la ruta)
BEGIN;
DELETE FROM realiza;
ROLLBACK;

-- debe fallar: RR-47 (respalda una evaluación de la ruta)
BEGIN;
UPDATE realiza_fecha_hora SET fecha_hora = '2030-01-01 08:00'
 WHERE num_doc_visitante = 'V-20111222' AND ruta_nombre = 'Ruta del Casco Histórico de Caracas';
ROLLBACK;

-- debe fallar: RR-48 (respalda una evaluación del hito)
BEGIN;
DELETE FROM registra;
ROLLBACK;

-- debe funcionar: RR-49, la evaluación queda con el recorrido verificado aunque se indique FALSE
BEGIN;
UPDATE evaluacion SET verificacion_recorrido = FALSE WHERE codigo_resena = 'RES-0001';
SELECT verificacion_recorrido FROM evaluacion WHERE codigo_resena = 'RES-0001';
ROLLBACK;

-- =============================================================================
-- 6. CONSULTAS Y REPORTES
-- =============================================================================
-- debe funcionar: consultas de valor agregado · Autores: Mauricio (C01, C05), Carlota (C02, C06), Luis (C03, C04, C07)
BEGIN;
SELECT * FROM vc01_ficha_hito WHERE hito = 'Catedral de Caracas';
SELECT * FROM vc01_horario_hito WHERE hito = 'Catedral de Caracas';
SELECT * FROM vc02_rutas_categoria WHERE categoria = 'histórico' AND estado = 'Mérida';
SELECT * FROM vc03_servicios_recorrido WHERE ruta_nombre = 'Ruta Colonial de Coro' AND distancia_km <= 5;
SELECT * FROM vc04_promedio_ruta;
SELECT * FROM vc04_valoraciones_ruta WHERE ruta_nombre = 'Ruta Colonial de Coro';
SELECT id_recurso_3d, hito, fn_distancia_km(10.5061, -66.9146, latitud, longitud) * 1000 AS distancia_m
  FROM vc05_anclajes
 WHERE fn_distancia_km(10.5061, -66.9146, latitud, longitud) * 1000 <= 1000
 ORDER BY distancia_m;
SELECT * FROM vc06_paradas_ruta WHERE ruta_nombre = 'Ruta Colonial de Coro';
SELECT * FROM vc07_credencial WHERE codigo_verificacion = 'CRD-2026-0004';
SELECT * FROM vc07_experiencias_vigentes;
ROLLBACK;

-- debe funcionar: reportes · Autores: Carlota (REP-01, 05, 07), Mauricio (REP-02, 04), Luis (REP-03, 06)
BEGIN;
SELECT * FROM vr01_afluencia WHERE fecha BETWEEN '2026-11-01' AND '2026-11-30';
SELECT * FROM vr02_conservacion_hitos;
SELECT * FROM vr03_demanda_servicios;
SELECT * FROM vr04_incidencias;
SELECT * FROM vr05_desempeno_rutas;
SELECT * FROM vr06_experiencias;
SELECT * FROM vr07_disponibilidad_paradas;
ROLLBACK;

-- Las pruebas siguientes comparan cada vista con un cálculo hecho sobre las tablas.

-- debe funcionar: C03 mide desde el hito de orden 1 a 30 km/h · Autor: Luis
BEGIN;
DO $$
BEGIN
    IF fn_minutos_traslado(15) <> 30 THEN
        RAISE EXCEPTION '15 km a 30 km/h son 30 minutos';
    END IF;
    IF (SELECT COUNT(*) FROM vc03_servicios_recorrido) <> (SELECT COUNT(*) FROM ruta) * (SELECT COUNT(*) FROM servicio) THEN
        RAISE EXCEPTION 'C03 no tiene una fila por ruta y servicio';
    END IF;
    IF EXISTS (SELECT 1 FROM vc03_servicios_recorrido v
                 JOIN comercio c ON c.rif = v.rif_comercio
                 JOIN hito h ON h.nombre = 'Catedral de Coro' AND h.nombre_estado = 'Falcón'
                WHERE v.ruta_nombre = 'Ruta Colonial de Coro' AND v.hito_inicio = 'Catedral de Coro'
                  AND v.tiempo_estimado_min_desde_inicio <> fn_distancia_km(h.latitud, h.longitud, c.latitud, c.longitud) * 2)
       OR NOT EXISTS (SELECT 1 FROM vc03_servicios_recorrido
                       WHERE ruta_nombre = 'Ruta Colonial de Coro' AND hito_inicio = 'Catedral de Coro') THEN
        RAISE EXCEPTION 'C03 no calcula bien el tiempo desde el inicio';
    END IF;
END $$;
ROLLBACK;

-- debe funcionar: C05 devuelve todos los anclajes, y con dentro_radio el que está a 0 m del origen · Autor: Mauricio
BEGIN;
DO $$
DECLARE
    v_lat NUMERIC;
    v_lon NUMERIC;
BEGIN
    SELECT latitud, longitud INTO v_lat, v_lon FROM anclaje WHERE id_recurso_3d = 'RA-CCS-PLZ-001';
    IF (SELECT COUNT(DISTINCT id_recurso_3d) FROM vc05_anclajes) <> (SELECT COUNT(*) FROM anclaje) THEN
        RAISE EXCEPTION 'C05 no tiene todos los anclajes';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM vc05_anclajes
                    WHERE id_recurso_3d = 'RA-CCS-PLZ-001' AND fn_distancia_km(v_lat, v_lon, latitud, longitud) = 0
                      AND fn_distancia_km(v_lat, v_lon, latitud, longitud) * 1000 <= radio_activacion) THEN
        RAISE EXCEPTION 'El anclaje a 0 m no está dentro del radio';
    END IF;
    IF EXISTS (SELECT 1 FROM vc05_anclajes
                WHERE id_recurso_3d = 'RA-CCS-PLZ-001'
                  AND fn_distancia_km(v_lat + 1, v_lon, latitud, longitud) * 1000 <= radio_activacion) THEN
        RAISE EXCEPTION 'El anclaje a 111 km está dentro del radio';
    END IF;
END $$;
ROLLBACK;

-- debe fallar: RR-05 (la latitud debe estar entre -90 y 90)
BEGIN;
SELECT fn_distancia_km(95, -66.9, latitud, longitud) FROM vc05_anclajes;
ROLLBACK;

-- debe fallar: RR-05 (la longitud debe estar entre -180 y 180)
BEGIN;
SELECT fn_distancia_km(10.5, -200, latitud, longitud) FROM vc05_anclajes;
ROLLBACK;

-- debe funcionar: RR-05, distancia desde una posición válida · Autor: Mauricio
BEGIN;
SELECT fn_distancia_km(10.5, -66.9, latitud, longitud) FROM vc05_anclajes;
ROLLBACK;

-- debe funcionar: una ruta nueva sale en va_mis_rutas de su autor, en orden, y no en las de otro visitante · Autor: Carlota
BEGIN;
DO $$
DECLARE
    v_fila  RECORD;
    v_orden INTEGER := 0;
BEGIN
    CALL sp_crear_ruta_dinamica('cédula de identidad', 'V-18234567', 'Ruta de prueba', CAST(60 AS SMALLINT), '09:00', 'baja',
                                'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt',
                                'Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo',
                                'Zulia', 'Maracaibo', 'Calle Carabobo', 'urbano', 'a pie');
    CALL sp_agregar_parada_ruta('Zulia', 'Maracaibo', 'Ruta de prueba', 'BUS-MCB-02');
    FOR v_fila IN SELECT orden, tipo_elemento, elemento FROM va_mis_rutas
                   WHERE tipo_doc_autor = 'cédula de identidad' AND num_doc_autor = 'V-18234567'
                     AND nombre = 'Ruta de prueba' LOOP
        v_orden := v_orden + 1;
        IF v_fila.orden <> v_orden
           OR (v_orden = 1 AND v_fila.elemento <> 'Teatro Baralt')
           OR (v_orden = 3 AND v_fila.tipo_elemento <> 'Parada') THEN
            RAISE EXCEPTION 'La secuencia de la ruta no sale en orden';
        END IF;
    END LOOP;
    IF v_orden <> 3 THEN
        RAISE EXCEPTION 'La ruta nueva debía tener 3 elementos y tiene %', v_orden;
    END IF;
    IF EXISTS (SELECT 1 FROM va_mis_rutas WHERE num_doc_autor = 'V-20111222' AND nombre = 'Ruta de prueba') THEN
        RAISE EXCEPTION 'La ruta sale en las de otro visitante';
    END IF;
END $$;
ROLLBACK;

-- debe funcionar: C06 lista todas las paradas de las rutas y no habilita las que no están activas · Autor: Carlota
BEGIN;
DO $$
BEGIN
    IF (SELECT COUNT(DISTINCT ruta_estado || ruta_municipio || ruta_nombre || codigo_terminal) FROM vc06_paradas_ruta)
       <> (SELECT COUNT(*) FROM incluye_parada) THEN
        RAISE EXCEPTION 'C06 no lista todas las paradas';
    END IF;
    IF EXISTS (SELECT 1 FROM vc06_paradas_ruta v
                 JOIN parada p ON p.codigo_terminal = v.codigo_terminal
                WHERE p.estado_operativo <> 'activa' AND (v.parada_activa OR v.habilitada_transbordo))
       OR NOT EXISTS (SELECT 1 FROM vc06_paradas_ruta WHERE codigo_terminal = 'TLF-MER-03' AND NOT habilitada_transbordo) THEN
        RAISE EXCEPTION 'C06 habilita una parada que no está activa';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM vc06_paradas_ruta
                    WHERE codigo_terminal = 'BUS-MCB-02' AND via_compartida = 'Av. 5 de Julio'
                      AND via_habilitada AND incidencias_vigentes = 1 AND NOT habilitada_transbordo) THEN
        RAISE EXCEPTION 'C06 no cuenta la incidencia de la Av. 5 de Julio';
    END IF;
END $$;
ROLLBACK;

-- debe funcionar: C06 y REP-07 coinciden en las paradas habilitadas para transbordo · Autor: Carlota
BEGIN;
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM vc06_paradas_ruta
                WHERE habilitada_transbordo AND NOT fn_parada_habilitada(codigo_terminal)) THEN
        RAISE EXCEPTION 'C06 habilita una parada que REP-07 no habilita';
    END IF;
    IF EXISTS (SELECT 1 FROM vr07_disponibilidad_paradas r
                WHERE r.habilitada_transbordo
                  AND EXISTS (SELECT 1 FROM incluye_parada v WHERE v.codigo_terminal = r.codigo_terminal)
                  AND NOT EXISTS (SELECT 1 FROM vc06_paradas_ruta v
                                   WHERE v.codigo_terminal = r.codigo_terminal AND v.habilitada_transbordo)) THEN
        RAISE EXCEPTION 'REP-07 habilita una parada que C06 no habilita';
    END IF;
END $$;
ROLLBACK;

-- debe funcionar: REP-01 cuenta los pasos, los recorridos y los visitantes extranjeros de las tablas · Autor: Carlota
BEGIN;
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM vr01_afluencia)
       <> (SELECT COUNT(*) FROM registra_fecha_hora) + (SELECT COUNT(*) FROM realiza_fecha_hora) THEN
        RAISE EXCEPTION 'REP-01 no tiene todas las visitas';
    END IF;
    IF (SELECT COUNT(DISTINCT visitante_extranjero) FROM vr01_afluencia WHERE tipo = 'Ruta')
       <> (SELECT COUNT(*) FROM visitante v
            WHERE v.pais_origen <> 'Venezuela'
              AND EXISTS (SELECT 1 FROM realiza_fecha_hora r
                           WHERE r.tipo_doc_visitante = v.tipo_documento AND r.num_doc_visitante = v.numero_documento)) THEN
        RAISE EXCEPTION 'REP-01 no cuenta bien los visitantes extranjeros';
    END IF;
    IF (SELECT COUNT(*) FROM vr01_afluencia WHERE fecha BETWEEN '2026-11-01' AND '2026-11-30')
       <> (SELECT COUNT(*) FROM registra_fecha_hora WHERE fecha_hora >= '2026-11-01' AND fecha_hora < '2026-12-01')
        + (SELECT COUNT(*) FROM realiza_fecha_hora WHERE fecha_hora >= '2026-11-01' AND fecha_hora < '2026-12-01') THEN
        RAISE EXCEPTION 'REP-01 no filtra bien el rango de fechas';
    END IF;
END $$;
ROLLBACK;

-- debe funcionar: REP-01 da el día de mayor afluencia del rango (2 pasos en lunes, 1 en martes) · Autor: Carlota
BEGIN;
CALL sp_registrar_paso('cédula de identidad', 'V-18234567', 'Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', '2026-08-03 10:00');
CALL sp_registrar_paso('cédula de identidad', 'V-18234567', 'Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', '2026-08-10 10:00');
CALL sp_registrar_paso('cédula de identidad', 'V-18234567', 'Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', '2026-08-11 10:00');
DO $$
DECLARE
    v_dia VARCHAR;
BEGIN
    v_dia := fn_dia_mayor_afluencia('Hito', 'Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', '2026-08-01', '2026-08-31');
    IF v_dia IS NULL OR v_dia <> 'lunes' THEN
        RAISE EXCEPTION 'El día de mayor afluencia debía ser lunes';
    END IF;
    v_dia := fn_dia_mayor_afluencia('Hito', 'Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', '2026-08-10', '2026-08-11');
    IF v_dia IS NULL OR v_dia <> 'lunes; martes' THEN
        RAISE EXCEPTION 'El empate debía dar lunes y martes';
    END IF;
END $$;
ROLLBACK;

-- debe funcionar: REP-02 muestra un hito con 2 incidencias críticas, la más antigua y su evento afectado · Autor: Mauricio
BEGIN;
DELETE FROM evento WHERE nombre = 'Festival de Música en el Teresa Carreño';
CALL sp_registrar_evento('Evento de prueba', '2028-01-10', '2028-01-11', 'Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño');
CALL sp_reportar_incidencia('ente', 'G-20000202-1', NULL, '2026-12-02 10:00', '2028-01-15', 'Prueba', 'crítico',
                            'Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
CALL sp_reportar_incidencia('ente', 'G-20000202-1', NULL, '2026-12-03 10:00', '2028-01-15', 'Prueba', 'crítico',
                            'Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
CALL sp_reportar_incidencia('ente', 'G-20000202-1', NULL, '2026-12-01 10:00', '2028-01-15', 'Prueba', 'medio',
                            'Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM vr02_conservacion_hitos) <> (SELECT COUNT(*) FROM hito) THEN
        RAISE EXCEPTION 'REP-02 no tiene una fila por hito';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM vr02_conservacion_hitos
                    WHERE hito = 'Teatro Teresa Carreño' AND incidencias_critico = 2 AND incidencias_medio = 1
                      AND incidencias_bajo = 0 AND incidencia_mas_antigua = '2026-12-01 10:00'
                      AND eventos_afectados = 'Evento de prueba') THEN
        RAISE EXCEPTION 'REP-02 no cuenta bien las incidencias del hito';
    END IF;
    IF (SELECT SUM(incidencias_bajo + incidencias_medio + incidencias_critico) FROM vr02_conservacion_hitos)
       <> (SELECT COUNT(*) FROM incidencia
            WHERE estado = 'activo' AND hito_nombre IS NOT NULL
              AND (fecha_prorroga >= CURRENT_DATE
                OR (fecha_prorroga IS NULL AND fecha_estimada_resolucion >= CURRENT_DATE))) THEN
        RAISE EXCEPTION 'REP-02 no suma las incidencias activas de los hitos';
    END IF;
END $$;
ROLLBACK;

-- debe funcionar: REP-03 suma las credenciales de cada estado, los beneficiarios y los montos · Autor: Luis
BEGIN;
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM vr03_demanda_servicios) <> (SELECT COUNT(*) FROM credencial)
       OR (SELECT SUM(canjeada) FROM vr03_demanda_servicios) <> (SELECT COUNT(*) FROM credencial WHERE estado = 'canjeado')
       OR (SELECT SUM(cancelada) FROM vr03_demanda_servicios) <> (SELECT COUNT(*) FROM credencial WHERE estado = 'cancelado')
       OR (SELECT SUM(vencida) FROM vr03_demanda_servicios) <> (SELECT COUNT(*) FROM credencial WHERE estado = 'vencido') THEN
        RAISE EXCEPTION 'REP-03 no cuenta bien las credenciales';
    END IF;
    IF (SELECT SUM(cantidad_beneficiarios) FROM vr03_demanda_servicios) <> (SELECT SUM(cantidad_beneficiarios) FROM credencial)
       OR (SELECT SUM(monto_abonado) FROM vr03_demanda_servicios) <> (SELECT SUM(monto_abonado) FROM credencial) THEN
        RAISE EXCEPTION 'REP-03 no suma bien los beneficiarios o los montos';
    END IF;
    IF (SELECT COUNT(*) FROM vr03_demanda_servicios WHERE tipo = 'Hito')
       <> (SELECT COUNT(*) FROM credencial WHERE hito_nombre IS NOT NULL) THEN
        RAISE EXCEPTION 'REP-03 no separa los hitos de los servicios';
    END IF;
END $$;
ROLLBACK;

-- debe funcionar: REP-04 tiene una fila por incidencia, con su generador, y cuenta los días abiertos · Autor: Mauricio
BEGIN;
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM vr04_incidencias) <> (SELECT COUNT(*) FROM incidencia) THEN
        RAISE EXCEPTION 'REP-04 no tiene una fila por incidencia';
    END IF;
    IF (SELECT COUNT(*) FROM vr04_incidencias WHERE tipo_generador = 'guía')
       <> (SELECT COUNT(*) FROM incidencia i JOIN guia g ON g.id_generador = i.id_generador) THEN
        RAISE EXCEPTION 'REP-04 no identifica a los guías';
    END IF;
    IF EXISTS (SELECT 1 FROM vr04_incidencias
                WHERE (estado = 'resuelto' AND dias_abiertos IS NOT NULL)
                   OR (estado <> 'resuelto' AND fecha_deteccion + dias_abiertos <> CURRENT_DATE)) THEN
        RAISE EXCEPTION 'REP-04 no cuenta bien los días abiertos';
    END IF;
END $$;
ROLLBACK;

-- debe funcionar: REP-05 promedia solo las evaluaciones verificadas de cada ruta · Autor: Carlota
BEGIN;
DO $$
BEGIN
    IF (SELECT COUNT(codigo_resena) FROM vr05_desempeno_rutas)
       <> (SELECT COUNT(*) FROM evaluacion WHERE ruta_nombre IS NOT NULL AND verificacion_recorrido) THEN
        RAISE EXCEPTION 'REP-05 no tiene todas las evaluaciones verificadas';
    END IF;
    IF (SELECT COUNT(DISTINCT estado || municipio || ruta) FROM vr05_desempeno_rutas) <> (SELECT COUNT(*) FROM ruta) THEN
        RAISE EXCEPTION 'REP-05 no tiene todas las rutas';
    END IF;
    IF (SELECT AVG(calificacion) FROM vr05_desempeno_rutas WHERE ruta = 'Ruta Colonial de Coro')
       <> (SELECT AVG(calificacion) FROM evaluacion WHERE ruta_nombre = 'Ruta Colonial de Coro' AND verificacion_recorrido) THEN
        RAISE EXCEPTION 'REP-05 no promedia bien la calificación';
    END IF;
END $$;
ROLLBACK;

-- debe funcionar: REP-06 clasifica cada experiencia como vigente, vencida o por activar · Autor: Luis
BEGIN;
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM vr06_experiencias) <> (SELECT COUNT(*) FROM experiencia) THEN
        RAISE EXCEPTION 'REP-06 no tiene una fila por experiencia';
    END IF;
    IF (SELECT COUNT(*) FROM vr06_experiencias WHERE vigencia = 'vigente')
       <> (SELECT COUNT(*) FROM experiencia
            WHERE fecha_activacion <= CURRENT_DATE AND (fecha_vencimiento IS NULL OR fecha_vencimiento >= CURRENT_DATE))
       OR (SELECT COUNT(*) FROM vr06_experiencias WHERE vigencia = 'por activar')
       <> (SELECT COUNT(*) FROM experiencia WHERE fecha_activacion > CURRENT_DATE) THEN
        RAISE EXCEPTION 'REP-06 no calcula bien la vigencia';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM vr06_experiencias
                    WHERE titulo = 'Ruta del Chocolate de Paria' AND hitos_incluidos IS NULL
                      AND servicios_integrados = 'Ruta de la hacienda; Taller de chocolatería') THEN
        RAISE EXCEPTION 'REP-06 no lista bien los servicios';
    END IF;
END $$;
ROLLBACK;

-- debe funcionar: REP-07 tiene una fila por vía adyacente, y una parada fuera de servicio no está habilitada · Autor: Carlota
BEGIN;
UPDATE parada SET estado_operativo = 'fuera de servicio' WHERE codigo_terminal = 'BUS-COR-01';
DO $$
BEGIN
    IF (SELECT COUNT(via) FROM vr07_disponibilidad_paradas) <> (SELECT COUNT(*) FROM adyacente_a)
       OR (SELECT COUNT(DISTINCT codigo_terminal) FROM vr07_disponibilidad_paradas) <> (SELECT COUNT(*) FROM parada) THEN
        RAISE EXCEPTION 'REP-07 no tiene todas las paradas y vías';
    END IF;
    IF EXISTS (SELECT 1 FROM vr07_disponibilidad_paradas WHERE codigo_terminal = 'BUS-COR-01' AND habilitada_transbordo) THEN
        RAISE EXCEPTION 'REP-07 habilita una parada fuera de servicio';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM vr07_disponibilidad_paradas WHERE codigo_terminal = 'BUS-CUM-01' AND habilitada_transbordo) THEN
        RAISE EXCEPTION 'REP-07 no habilita una parada con una vía abierta y otra cerrada';
    END IF;
END $$;
ROLLBACK;

-- =============================================================================
-- 7. SEGURIDAD · Autor: Mauricio
-- =============================================================================
-- debe fallar: seguridad (permission denied for procedure sp_eliminar_territorio)
BEGIN;
SET ROLE u_visitante;
CALL sp_eliminar_territorio('estado', NULL, NULL, 'Zulia');
ROLLBACK;

-- debe fallar: seguridad (permission denied for table hito)
BEGIN;
SET ROLE u_visitante;
SELECT * FROM hito;
ROLLBACK;

-- debe fallar: seguridad (permission denied for schema public)
BEGIN;
SET ROLE u_visitante;
CREATE TABLE tabla_de_prueba (codigo INTEGER);
ROLLBACK;

-- debe funcionar: el visitante lee las vistas (también las que calculan distancias) y reporta una incidencia
BEGIN;
SET ROLE u_visitante;
SELECT * FROM vc01_ficha_hito;
SELECT * FROM vc03_servicios_recorrido;
SELECT fn_distancia_km(10.5061, -66.9146, latitud, longitud) FROM vc05_anclajes;
SELECT fn_minutos_traslado(5);
SELECT * FROM va_hito_parada;
CALL sp_reportar_incidencia('visitante', 'cédula de identidad', 'V-18234567', '2026-12-05 10:00', '2028-01-15', 'Prueba', 'bajo',
                            'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
ROLLBACK;

-- debe funcionar: la cuenta de reportes lee los siete reportes
BEGIN;
SET ROLE u_reportes;
SELECT * FROM vr01_afluencia;
SELECT * FROM vr02_conservacion_hitos;
SELECT * FROM vr03_demanda_servicios;
SELECT * FROM vr04_incidencias;
SELECT * FROM vr05_desempeno_rutas;
SELECT * FROM vr06_experiencias;
SELECT * FROM vr07_disponibilidad_paradas
 WHERE codigo_terminal IN (SELECT codigo_terminal FROM va_ruta_parada WHERE ruta_nombre = 'Ruta Colonial de Coro');
SELECT tipo, nombre, fn_dia_mayor_afluencia(tipo, estado, municipio, parroquia, nombre, '2026-11-01', '2026-11-30')
  FROM vr01_afluencia;
ROLLBACK;

-- debe fallar: seguridad (permission denied for view vc01_ficha_hito)
BEGIN;
SET ROLE u_reportes;
SELECT * FROM vc01_ficha_hito;
ROLLBACK;

-- debe fallar: seguridad (permission denied for table credencial)
BEGIN;
SET ROLE u_reportes;
SELECT * FROM credencial;
ROLLBACK;

-- debe fallar: seguridad (permission denied for function fn_login)
BEGIN;
SET ROLE u_reportes;
SELECT fn_login('guia', 'RNT-2301 LG-9001', 'sha256$otra');
ROLLBACK;

-- debe fallar: seguridad (permission denied for table visitante)
BEGIN;
SET ROLE u_app;
SELECT * FROM visitante;
ROLLBACK;

-- debe fallar: seguridad (permission denied for table hito)
BEGIN;
SET ROLE u_app;
SELECT * FROM hito;
ROLLBACK;

-- debe fallar: seguridad (permission denied for procedure sp_vencer_credenciales_expiradas)
BEGIN;
SET ROLE u_app;
CALL sp_vencer_credenciales_expiradas('2027-12-31', NULL);
ROLLBACK;

-- debe funcionar: la aplicación lee las vistas, inicia sesión y ejecuta los procedimientos de registro
BEGIN;
SET ROLE u_app;
SELECT * FROM va_sesion;
SELECT * FROM va_ruta;
SELECT * FROM va_hito_parada;
SELECT * FROM va_mis_rutas;
SELECT * FROM vc07_credencial;
SELECT fn_login('guia', 'RNT-2301 LG-9001', 'sha256$otra');
CALL sp_registrar_hito('Zulia', 'Maracaibo', 'Bolívar', 'Hito de prueba', 10.64, -71.61, 6, 'disponible', TRUE, 'urbano');
CALL sp_registrar_evento('Evento de prueba', '2027-01-10', '2027-01-11', 'Zulia', 'Maracaibo', 'Bolívar', 'Hito de prueba');
ROLLBACK;

-- debe fallar: seguridad (permission denied for view va_mis_rutas)
BEGIN;
SET ROLE u_visitante;
SELECT * FROM va_mis_rutas;
ROLLBACK;

-- debe fallar: seguridad (permission denied for table visitante)
BEGIN;
SET ROLE u_institucion;
SELECT contrasena FROM visitante;
ROLLBACK;

-- debe fallar: seguridad (permission denied for table guia)
BEGIN;
SET ROLE u_institucion;
SELECT contrasena FROM guia;
ROLLBACK;

-- debe fallar: seguridad (permission denied for table comercio)
BEGIN;
SET ROLE u_institucion;
SELECT contrasena FROM comercio;
ROLLBACK;

-- debe fallar: seguridad (permission denied for table institucion)
BEGIN;
SET ROLE u_institucion;
SELECT contrasena FROM institucion;
ROLLBACK;

-- debe fallar: seguridad (permission denied for table institucion)
BEGIN;
SET ROLE u_institucion;
UPDATE institucion SET contrasena = 'sha256$otra';
ROLLBACK;

-- debe funcionar: la institución administra el patrimonio en las tablas y con procedimientos
BEGIN;
SET ROLE u_institucion;
UPDATE hito SET estado_operativo = 'en restauración' WHERE nombre = 'Catedral de Caracas';
DELETE FROM clasificado_en WHERE hito_nombre = 'Catedral de Caracas' AND nombre_categoria = 'religioso';
UPDATE parada SET estado_operativo = 'en mantenimiento' WHERE codigo_terminal = 'BUS-MCY-01';
UPDATE parada SET estado_operativo = 'activa' WHERE codigo_terminal = 'BUS-MCY-01';
CALL sp_agregar_catalogo('categoria', 'categoría de prueba');
ROLLBACK;

-- debe funcionar: el administrador escribe en las tablas (con sus triggers), vence credenciales y crea una tabla
BEGIN;
SET ROLE u_administrador;
UPDATE credencial SET cantidad_beneficiarios = 1 WHERE codigo_verificacion = 'CRD-2026-0001';
UPDATE estado SET nombre = 'Estado Zulia' WHERE nombre = 'Zulia';
CALL sp_vencer_credenciales_expiradas('2027-12-31', NULL);
CREATE TABLE tabla_de_prueba (codigo INTEGER);
ROLLBACK;

-- debe fallar: seguridad (permission denied for function fn_nueva)
BEGIN;
CREATE FUNCTION fn_nueva() RETURNS INTEGER LANGUAGE plpgsql AS $$ BEGIN RETURN 1; END $$;
SET ROLE u_visitante;
SELECT fn_nueva();
ROLLBACK;

-- =============================================================================
-- 8. REGRESIÓN DE AUDITORÍA (RR-36 libre acceso, seguridad y UPDATE en triggers)
-- =============================================================================
-- debe funcionar: RR-36, canje de credencial en un hito de libre acceso (sin horario_visita)
BEGIN;
CALL sp_emitir_credencial('cédula de identidad', 'V-18234567', 'Zulia', 'Maracaibo', 'Santa Lucía',
                          'Barrio Santa Lucía', NULL, NULL, CURRENT_DATE + TIME '10:00', CAST(1 AS SMALLINT), 0, 1);
DO $$
DECLARE
    v_cod credencial.codigo_verificacion%TYPE;
BEGIN
    SELECT codigo_verificacion INTO v_cod FROM credencial
     WHERE hito_nombre = 'Barrio Santa Lucía' ORDER BY codigo_verificacion DESC LIMIT 1;
    CALL sp_canjear_credencial(1, v_cod);
END $$;
ROLLBACK;

-- debe fallar: seguridad (permission denied for procedure sp_reportar_incidencia_ente)
BEGIN;
SET ROLE u_visitante;
CALL sp_reportar_incidencia('ente', 'G-20000101-0', NULL, '2026-12-06 10:00', '2028-01-15', 'Intento de suplantación',
                            'crítico', 'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', NULL, NULL, NULL,
                            NULL, NULL, NULL, NULL);
ROLLBACK;

-- debe fallar: RR-33 (no forma parte de la ruta de la experiencia)
BEGIN;
UPDATE incluye
   SET hito_estado = 'Zulia', hito_municipio = 'Maracaibo', hito_parroquia = 'Bolívar', hito_nombre = 'Teatro Baralt'
 WHERE exp_titulo = 'Caracas Colonial con Café' AND exp_fecha_activacion = '2026-11-02'
   AND hito_nombre = 'Catedral de Caracas';
ROLLBACK;

-- debe fallar: RR-33 (deben formar parte de la nueva ruta)
BEGIN;
UPDATE experiencia
   SET ruta_estado = 'Zulia', ruta_municipio = 'Maracaibo', ruta_nombre = 'Centro de Maracaibo a Pie'
 WHERE titulo = 'Caracas Colonial con Café' AND fecha_activacion = '2026-11-02';
ROLLBACK;

-- debe fallar: RR-21 (no se puede cambiar el orden de un elemento de la ruta)
BEGIN;
UPDATE incluye_hito
   SET orden = 99
 WHERE ruta_nombre = 'Ruta del Casco Histórico de Caracas' AND orden = 1;
ROLLBACK;

-- debe fallar: RR-17 (ya es dinámica; no puede ser también fija)
BEGIN;
UPDATE fija
   SET ruta_estado = 'Zulia', ruta_municipio = 'Maracaibo', ruta_nombre = 'Centro de Maracaibo a Pie'
 WHERE ruta_nombre = 'Ruta del Casco Histórico de Caracas';
ROLLBACK;
