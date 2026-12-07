-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  05_integridad.sql · Restricciones explícitas que necesitan otras tablas
--  (triggers), funciones y procedimientos almacenados en PL/pgSQL.
--
--  Cómo se cumplen las cardinalidades mínimas («al menos uno»):
--    a) Los procedimientos sp_registrar_* / sp_crear_* insertan el padre junto
--       con su primer hijo; los hijos adicionales se agregan con sp_agregar_*.
--    b) Un trigger BEFORE DELETE en la tabla hija impide borrar el último hijo
--       mientras el padre exista. Si se borra el padre, los hijos se van en
--       cascada y el trigger lo permite (el padre ya no existe).
--  Cada función de trigger pertenece a una sola tabla; si la regla es la misma
--  al insertar y al modificar, una función atiende los dos eventos.
--  Los procedimientos que llama la aplicación son SECURITY DEFINER (se ejecutan
--  con los permisos del dueño, como los «definer rights» de Oracle): el usuario
--  de la aplicación no tiene permisos sobre las tablas.
--  Los mensajes de error empiezan por el número de la restricción (RR-xx).
--  Los procedimientos de varios pasos avisan del fallo en su sección EXCEPTION y
--  vuelven a lanzar el error con RAISE: el bloque deshace lo que hizo y quien
--  llamó recibe el mensaje original. No usan COMMIT ni ROLLBACK porque en
--  PostgreSQL un procedimiento SECURITY DEFINER no puede terminar la transacción;
--  la confirma o la deshace quien lo llama.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Limpieza: 01_drop.sql borra las tablas (y con ellas triggers y vistas), pero
-- las rutinas con privilegios otorgados quedan e impedirían borrar los roles de
-- 09_seguridad.sql al ejecutar el script otra vez.
-- Autor: Luis
-- -----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_login;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP FUNCTION IF EXISTS fn_validar_credencial;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_estado;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_municipio;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_parroquia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_renombrar_territorio;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_eliminar_territorio;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_hito;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_evento;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_via;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_modificar_via;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_eliminar_via;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_modalidad_via;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_quitar_modalidad_via;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_tridimensionalidad;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_quitar_tridimensionalidad;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_parada;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_via_parada;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_crear_ruta_fija;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_parada_ruta;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_catalogo;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_renombrar_catalogo;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_eliminar_catalogo;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_guardar_perfil_institucion;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_reportar_incidencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_reportar_incidencia_ente;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_reportar_incidencia_visitante;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_reportar_incidencia_guia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_verificar_incidencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_descartar_incidencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_prorrogar_incidencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_resolver_incidencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_servicio;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_modificar_servicio;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_eliminar_servicio;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_crear_experiencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_hito_experiencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_servicio_experiencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_canjear_credencial;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_guardar_perfil_comercio;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_guardar_perfil_guia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_quitar_especialidades;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_especialidad;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_idioma_guia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_quitar_idioma_guia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_crear_ruta_dinamica;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_hito_ruta;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_modalidad_ruta;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_paso;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_modificar_paso;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_eliminar_paso;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_recorrido;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_modificar_recorrido;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_eliminar_recorrido;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_emitir_credencial;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_emitir_credencial_experiencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_cancelar_credencial;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_evaluacion;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_guardar_perfil_visitante;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_quitar_accesibilidades;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_accesibilidad;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_visitante;   -- excepción: IF EXISTS para poder ejecutar el script varias veces

-- -----------------------------------------------------------------------------
-- 0. Funciones de apoyo
-- -----------------------------------------------------------------------------
-- Día de la semana en español de una fecha y hora (RR-36: horario por día).
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_dia_semana(p_momento TIMESTAMP)
RETURNS VARCHAR LANGUAGE plpgsql AS $$
DECLARE
    v_dia INTEGER;
BEGIN
    v_dia := EXTRACT(DOW FROM p_momento);   -- excepción: EXTRACT(DOW) para saber el día de la semana
    IF v_dia = 0 THEN RETURN 'domingo';
    ELSIF v_dia = 1 THEN RETURN 'lunes';
    ELSIF v_dia = 2 THEN RETURN 'martes';
    ELSIF v_dia = 3 THEN RETURN 'miércoles';
    ELSIF v_dia = 4 THEN RETURN 'jueves';
    ELSIF v_dia = 5 THEN RETURN 'viernes';
    END IF;
    RETURN 'sábado';
END $$;

-- Distancia aproximada en km entre dos coordenadas. Un grado de latitud mide
-- unos 111 km y, a la latitud de Venezuela (0° a 12° N), un grado de longitud
-- mide unos 109 km (111 × cos 10°). Para distancias cortas (paradas, comercios
-- y anclajes cercanos) el error es menor que el 2 %.
-- RR-05: rechaza las coordenadas fuera de rango.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_distancia_km(p_lat1 NUMERIC, p_lon1 NUMERIC, p_lat2 NUMERIC, p_lon2 NUMERIC)
RETURNS NUMERIC LANGUAGE plpgsql AS $$
DECLARE
    v_norte NUMERIC;
    v_este  NUMERIC;
BEGIN
    IF p_lat1 < -90 OR p_lat1 > 90 OR p_lat2 < -90 OR p_lat2 > 90 THEN
        RAISE EXCEPTION 'RR-05: la latitud debe estar entre -90 y 90';
    END IF;
    IF p_lon1 < -180 OR p_lon1 > 180 OR p_lon2 < -180 OR p_lon2 > 180 THEN
        RAISE EXCEPTION 'RR-05: la longitud debe estar entre -180 y 180';
    END IF;
    v_norte := (p_lat2 - p_lat1) * 111;
    v_este  := (p_lon2 - p_lon1) * 109;
    RETURN SQRT(v_norte * v_norte + v_este * v_este);   -- excepción: SQRT para la distancia
END $$;

-- Siguiente número de cuatro cifras como texto (0001, 0002, ...).
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_cuatro_cifras(p_numero INTEGER)
RETURNS VARCHAR LANGUAGE plpgsql AS $$
BEGIN
    IF p_numero < 10 THEN RETURN '000' || p_numero;
    ELSIF p_numero < 100 THEN RETURN '00' || p_numero;
    ELSIF p_numero < 1000 THEN RETURN '0' || p_numero;
    END IF;
    RETURN '' || p_numero;
END $$;

-- Al cambiar el nombre de un territorio, ON UPDATE CASCADE actualiza las tablas
-- una por una y, por un momento, unas tienen el nombre nuevo y otras el viejo.
-- Estas funciones dicen si la clave anterior (OLD) ya no existe: en ese caso solo
-- cambió el nombre y los triggers no repiten su revisión. Al insertar, OLD es
-- nulo, devuelven FALSE y la revisión se hace.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_hito_renombrado(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR, p_nombre VARCHAR)
RETURNS BOOLEAN LANGUAGE plpgsql AS $$
BEGIN
    RETURN p_nombre IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM hito WHERE nombre_estado = p_estado AND nombre_municipio = p_municipio
                          AND nombre_parroquia = p_parroquia AND nombre = p_nombre);
END $$;

-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_ruta_renombrada(p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR)
RETURNS BOOLEAN LANGUAGE plpgsql AS $$
BEGIN
    RETURN p_nombre IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM ruta WHERE nombre_estado = p_estado AND nombre_municipio = p_municipio
                          AND nombre = p_nombre);
END $$;

-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_visitante_renombrado(p_tipo_doc VARCHAR, p_num_doc VARCHAR)
RETURNS BOOLEAN LANGUAGE plpgsql AS $$
BEGIN
    RETURN p_num_doc IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM visitante WHERE tipo_documento = p_tipo_doc AND numero_documento = p_num_doc);
END $$;

-- =============================================================================
-- 1. TERRITORIO · Autor: Mauricio
-- =============================================================================
-- RR-01: todo estado tiene al menos un municipio.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_t_municipio_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM estado WHERE nombre = OLD.nombre_estado)
       AND NOT EXISTS (SELECT 1 FROM municipio
                        WHERE nombre_estado = OLD.nombre_estado AND nombre <> OLD.nombre) THEN
        RAISE EXCEPTION 'RR-01: el estado % debe conservar al menos un municipio', OLD.nombre_estado;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_municipio_borrar BEFORE DELETE ON municipio
    FOR EACH ROW EXECUTE FUNCTION fn_t_municipio_borrar();

-- RR-02: todo municipio tiene al menos una parroquia.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_t_parroquia_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM municipio
                WHERE nombre_estado = OLD.nombre_estado AND nombre = OLD.nombre_municipio)
       AND NOT EXISTS (SELECT 1 FROM parroquia
                        WHERE nombre_estado = OLD.nombre_estado AND nombre_municipio = OLD.nombre_municipio
                          AND nombre <> OLD.nombre) THEN
        RAISE EXCEPTION 'RR-02: el municipio % debe conservar al menos una parroquia', OLD.nombre_municipio;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_parroquia_borrar BEFORE DELETE ON parroquia
    FOR EACH ROW EXECUTE FUNCTION fn_t_parroquia_borrar();

-- RR-01 y RR-02: el estado se registra con su primer municipio y su primera parroquia.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_registrar_estado(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO estado (nombre) VALUES (p_estado);
    INSERT INTO municipio (nombre_estado, nombre) VALUES (p_estado, p_municipio);
    INSERT INTO parroquia (nombre_estado, nombre_municipio, nombre) VALUES (p_estado, p_municipio, p_parroquia);
END $$;

-- RR-02: el municipio se registra con su primera parroquia.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_registrar_municipio(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO municipio (nombre_estado, nombre) VALUES (p_estado, p_municipio);
    INSERT INTO parroquia (nombre_estado, nombre_municipio, nombre) VALUES (p_estado, p_municipio, p_parroquia);
END $$;

-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_agregar_parroquia(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO parroquia (nombre_estado, nombre_municipio, nombre) VALUES (p_estado, p_municipio, p_parroquia);
END $$;

-- Cambia el nombre de un estado, municipio o parroquia (las FK lo propagan con ON UPDATE CASCADE).
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_renombrar_territorio(p_nivel VARCHAR, p_estado VARCHAR, p_municipio VARCHAR,
                                                    p_viejo VARCHAR, p_nuevo VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF p_nivel = 'estado' THEN
        UPDATE estado SET nombre = p_nuevo WHERE nombre = p_viejo;
    ELSIF p_nivel = 'municipio' THEN
        UPDATE municipio SET nombre = p_nuevo WHERE nombre_estado = p_estado AND nombre = p_viejo;
    ELSIF p_nivel = 'parroquia' THEN
        UPDATE parroquia SET nombre = p_nuevo
         WHERE nombre_estado = p_estado AND nombre_municipio = p_municipio AND nombre = p_viejo;
    ELSE
        RAISE EXCEPTION 'Nivel de territorio no válido: %', p_nivel;
    END IF;
END $$;

-- Borra un nivel del territorio. Sus niveles inferiores se van en cascada; si tiene
-- hitos, vías o rutas, las FK lo impiden. RR-01 y RR-02 impiden dejar un padre vacío.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_eliminar_territorio(p_nivel VARCHAR, p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF p_nivel = 'estado' THEN
        DELETE FROM estado WHERE nombre = p_nombre;
    ELSIF p_nivel = 'municipio' THEN
        DELETE FROM municipio WHERE nombre_estado = p_estado AND nombre = p_nombre;
    ELSIF p_nivel = 'parroquia' THEN
        DELETE FROM parroquia WHERE nombre_estado = p_estado AND nombre_municipio = p_municipio AND nombre = p_nombre;
    ELSE
        RAISE EXCEPTION 'Nivel de territorio no válido: %', p_nivel;
    END IF;
END $$;

-- =============================================================================
-- 2. PATRIMONIO Y REALIDAD AUMENTADA · Autor: Mauricio
-- =============================================================================
-- RR-07: todo hito pertenece a al menos una categoría.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_t_clasificado_en_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM hito
                WHERE nombre_estado = OLD.hito_estado AND nombre_municipio = OLD.hito_municipio
                  AND nombre_parroquia = OLD.hito_parroquia AND nombre = OLD.hito_nombre)
       AND NOT EXISTS (SELECT 1 FROM clasificado_en
                        WHERE hito_estado = OLD.hito_estado AND hito_municipio = OLD.hito_municipio
                          AND hito_parroquia = OLD.hito_parroquia AND hito_nombre = OLD.hito_nombre
                          AND nombre_categoria <> OLD.nombre_categoria) THEN
        RAISE EXCEPTION 'RR-07: el hito % debe conservar al menos una categoría', OLD.hito_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_clasificado_en_borrar BEFORE DELETE ON clasificado_en
    FOR EACH ROW EXECUTE FUNCTION fn_t_clasificado_en_borrar();

-- RR-08: todo evento se programa en al menos un hito.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_t_programa_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM evento WHERE nombre = OLD.nombre_evento)
       AND NOT EXISTS (SELECT 1 FROM programa
                        WHERE nombre_evento = OLD.nombre_evento
                          AND NOT (hito_estado = OLD.hito_estado AND hito_municipio = OLD.hito_municipio
                                   AND hito_parroquia = OLD.hito_parroquia AND hito_nombre = OLD.hito_nombre)) THEN
        RAISE EXCEPTION 'RR-08: el evento % debe programarse en al menos un hito', OLD.nombre_evento;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_programa_borrar BEFORE DELETE ON programa
    FOR EACH ROW EXECUTE FUNCTION fn_t_programa_borrar();

-- RR-09: todo paso registrado tiene al menos una fecha y hora.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_t_registra_fecha_hora_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM registra
                WHERE tipo_doc_visitante = OLD.tipo_doc_visitante AND num_doc_visitante = OLD.num_doc_visitante
                  AND hito_estado = OLD.hito_estado AND hito_municipio = OLD.hito_municipio
                  AND hito_parroquia = OLD.hito_parroquia AND hito_nombre = OLD.hito_nombre)
       AND NOT EXISTS (SELECT 1 FROM registra_fecha_hora
                        WHERE tipo_doc_visitante = OLD.tipo_doc_visitante AND num_doc_visitante = OLD.num_doc_visitante
                          AND hito_estado = OLD.hito_estado AND hito_municipio = OLD.hito_municipio
                          AND hito_parroquia = OLD.hito_parroquia AND hito_nombre = OLD.hito_nombre
                          AND fecha_hora <> OLD.fecha_hora) THEN
        RAISE EXCEPTION 'RR-09: el paso por el hito % debe conservar al menos una fecha y hora', OLD.hito_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_registra_fecha_hora_borrar BEFORE DELETE ON registra_fecha_hora
    FOR EACH ROW EXECUTE FUNCTION fn_t_registra_fecha_hora_borrar();

-- RR-07: el hito se registra con su primera categoría.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_registrar_hito(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR, p_nombre VARCHAR,
                                              p_latitud NUMERIC, p_longitud NUMERIC, p_elevacion NUMERIC,
                                              p_estado_operativo VARCHAR, p_libre_acceso BOOLEAN, p_categoria VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre, latitud, longitud,
                      elevacion, estado_operativo, libre_acceso)
    VALUES (p_estado, p_municipio, p_parroquia, p_nombre, p_latitud, p_longitud,
            p_elevacion, p_estado_operativo, p_libre_acceso);
    INSERT INTO clasificado_en (hito_estado, hito_municipio, hito_parroquia, hito_nombre, nombre_categoria)
    VALUES (p_estado, p_municipio, p_parroquia, p_nombre, p_categoria);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_registrar_hito falló: %', SQLERRM;
        RAISE;
END $$;

-- RR-08: el evento se registra con el primer hito donde se programa.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_registrar_evento(p_evento VARCHAR, p_fecha_inicio DATE, p_fecha_fin DATE,
                                                p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR, p_hito VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO evento (nombre, fecha_inicio, fecha_fin) VALUES (p_evento, p_fecha_inicio, p_fecha_fin);
    INSERT INTO programa (hito_estado, hito_municipio, hito_parroquia, hito_nombre, nombre_evento)
    VALUES (p_estado, p_municipio, p_parroquia, p_hito, p_evento);
END $$;

-- RR-09: registra el paso de un visitante por un hito con su fecha y hora.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_registrar_paso(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_estado VARCHAR, p_municipio VARCHAR,
                                              p_parroquia VARCHAR, p_hito VARCHAR, p_fecha_hora TIMESTAMP)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM registra
                    WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc
                      AND hito_estado = p_estado AND hito_municipio = p_municipio
                      AND hito_parroquia = p_parroquia AND hito_nombre = p_hito) THEN
        INSERT INTO registra (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_parroquia, p_hito);
    END IF;
    INSERT INTO registra_fecha_hora (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio,
                                     hito_parroquia, hito_nombre, fecha_hora)
    VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_parroquia, p_hito, p_fecha_hora);
END $$;

-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_modificar_paso(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_estado VARCHAR, p_municipio VARCHAR,
                                              p_parroquia VARCHAR, p_hito VARCHAR, p_fecha_vieja TIMESTAMP, p_fecha_nueva TIMESTAMP)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE registra_fecha_hora SET fecha_hora = p_fecha_nueva
     WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc
       AND hito_estado = p_estado AND hito_municipio = p_municipio
       AND hito_parroquia = p_parroquia AND hito_nombre = p_hito AND fecha_hora = p_fecha_vieja;
END $$;

-- RR-09: si el paso no tiene otras fechas, se borra el paso completo.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_eliminar_paso(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_estado VARCHAR, p_municipio VARCHAR,
                                             p_parroquia VARCHAR, p_hito VARCHAR, p_fecha_hora TIMESTAMP)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fechas INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_fechas FROM registra_fecha_hora
     WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc
       AND hito_estado = p_estado AND hito_municipio = p_municipio
       AND hito_parroquia = p_parroquia AND hito_nombre = p_hito AND fecha_hora <> p_fecha_hora;
    IF v_fechas = 0 THEN
        DELETE FROM registra
         WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc
           AND hito_estado = p_estado AND hito_municipio = p_municipio
           AND hito_parroquia = p_parroquia AND hito_nombre = p_hito;
    ELSE
        DELETE FROM registra_fecha_hora
         WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc
           AND hito_estado = p_estado AND hito_municipio = p_municipio
           AND hito_parroquia = p_parroquia AND hito_nombre = p_hito AND fecha_hora = p_fecha_hora;
    END IF;
END $$;

-- =============================================================================
-- 3. RED DE MOVILIDAD · Autor: Carlota
-- =============================================================================
-- RR-12: toda vía permite al menos una modalidad.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_permite_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM via
                WHERE nombre_estado = OLD.via_estado AND nombre_municipio = OLD.via_municipio AND nombre = OLD.via_nombre)
       AND NOT EXISTS (SELECT 1 FROM permite
                        WHERE via_estado = OLD.via_estado AND via_municipio = OLD.via_municipio
                          AND via_nombre = OLD.via_nombre AND nombre_modalidad <> OLD.nombre_modalidad) THEN
        RAISE EXCEPTION 'RR-12: la vía % debe permitir al menos una modalidad', OLD.via_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_permite_borrar BEFORE DELETE ON permite
    FOR EACH ROW EXECUTE FUNCTION fn_t_permite_borrar();

-- RR-13: toda parada es adyacente a al menos una vía.
-- RR-14: una parada activa conserva al menos una vía adyacente habilitada.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_adyacente_a_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM parada WHERE codigo_terminal = OLD.codigo_terminal) THEN
        IF NOT EXISTS (SELECT 1 FROM adyacente_a
                        WHERE codigo_terminal = OLD.codigo_terminal
                          AND NOT (via_estado = OLD.via_estado AND via_municipio = OLD.via_municipio
                                   AND via_nombre = OLD.via_nombre)) THEN
            RAISE EXCEPTION 'RR-13: la parada % debe ser adyacente a al menos una vía', OLD.codigo_terminal;
        END IF;
        IF EXISTS (SELECT 1 FROM parada WHERE codigo_terminal = OLD.codigo_terminal AND estado_operativo = 'activa')
           AND NOT EXISTS (SELECT 1 FROM adyacente_a a
                             JOIN via v ON v.nombre_estado = a.via_estado AND v.nombre_municipio = a.via_municipio
                                       AND v.nombre = a.via_nombre
                            WHERE a.codigo_terminal = OLD.codigo_terminal
                              AND v.estado_habilitacion = 'habilitada'
                              AND NOT (a.via_estado = OLD.via_estado AND a.via_municipio = OLD.via_municipio
                                       AND a.via_nombre = OLD.via_nombre)) THEN
            RAISE EXCEPTION 'RR-14: la parada activa % debe conservar una vía adyacente habilitada', OLD.codigo_terminal;
        END IF;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_adyacente_a_borrar BEFORE DELETE ON adyacente_a
    FOR EACH ROW EXECUTE FUNCTION fn_t_adyacente_a_borrar();

-- RR-15: una parada no es transbordo de una ruta si la vía que comparte con esa
-- ruta tiene cierre total. Se revisa al agregar la adyacencia.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_adyacente_a_insertar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM via v
                 JOIN transcurrido t ON t.via_estado = v.nombre_estado AND t.via_municipio = v.nombre_municipio
                                    AND t.via_nombre = v.nombre
                 JOIN incluye_parada ip ON ip.ruta_estado = t.ruta_estado AND ip.ruta_municipio = t.ruta_municipio
                                       AND ip.ruta_nombre = t.ruta_nombre
                WHERE v.nombre_estado = NEW.via_estado AND v.nombre_municipio = NEW.via_municipio
                  AND v.nombre = NEW.via_nombre AND ip.codigo_terminal = NEW.codigo_terminal
                  AND v.estado_habilitacion = 'cierre total por mantenimiento') THEN
        RAISE EXCEPTION 'RR-15: la parada % es transbordo de una ruta que recorre la vía cerrada %',
            NEW.codigo_terminal, NEW.via_nombre;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_adyacente_a_insertar BEFORE INSERT OR UPDATE ON adyacente_a
    FOR EACH ROW EXECUTE FUNCTION fn_t_adyacente_a_insertar();

-- RR-14: una parada solo puede quedar activa si tiene una vía adyacente habilitada.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_parada_modificar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.estado_operativo = 'activa'
       AND NOT EXISTS (SELECT 1 FROM adyacente_a a
                         JOIN via v ON v.nombre_estado = a.via_estado AND v.nombre_municipio = a.via_municipio
                                   AND v.nombre = a.via_nombre
                        WHERE a.codigo_terminal = OLD.codigo_terminal AND v.estado_habilitacion = 'habilitada') THEN
        RAISE EXCEPTION 'RR-14: la parada % no puede estar activa sin una vía adyacente habilitada', NEW.codigo_terminal;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_parada_modificar BEFORE UPDATE ON parada
    FOR EACH ROW EXECUTE FUNCTION fn_t_parada_modificar();

-- RR-14 y RR-15 al cerrar una vía: el cierre se permite y las paradas activas que
-- se quedan sin ninguna vía habilitada pasan a «en mantenimiento» (RR-14). Si la
-- parada y una ruta comparten la vía cerrada, vc06_paradas_ruta deja de ofrecerla
-- como transbordo (RR-15). Al reabrir la vía, la parada se reactiva a mano.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_via_cerrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.estado_habilitacion = 'cierre total por mantenimiento' AND OLD.estado_habilitacion = 'habilitada' THEN
        UPDATE parada SET estado_operativo = 'en mantenimiento'
         WHERE estado_operativo = 'activa'
           AND codigo_terminal IN (SELECT codigo_terminal FROM adyacente_a
                                    WHERE via_estado = NEW.nombre_estado AND via_municipio = NEW.nombre_municipio
                                      AND via_nombre = NEW.nombre)
           AND NOT EXISTS (SELECT 1 FROM adyacente_a a
                             JOIN via v ON v.nombre_estado = a.via_estado AND v.nombre_municipio = a.via_municipio
                                       AND v.nombre = a.via_nombre
                            WHERE a.codigo_terminal = parada.codigo_terminal AND v.estado_habilitacion = 'habilitada');
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_via_cerrar AFTER UPDATE ON via
    FOR EACH ROW EXECUTE FUNCTION fn_t_via_cerrar();

-- RR-12: la vía se registra con su primera modalidad.
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_registrar_via(p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR, p_tipo VARCHAR,
                                             p_terreno VARCHAR, p_habilitacion VARCHAR, p_modalidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO via (nombre_estado, nombre_municipio, nombre, tipo_via, condicion_terreno, estado_habilitacion)
    VALUES (p_estado, p_municipio, p_nombre, p_tipo, p_terreno, p_habilitacion);
    INSERT INTO permite (via_estado, via_municipio, via_nombre, nombre_modalidad)
    VALUES (p_estado, p_municipio, p_nombre, p_modalidad);
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_modificar_via(p_estado_viejo VARCHAR, p_municipio_viejo VARCHAR, p_nombre_viejo VARCHAR,
                                             p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR,
                                             p_tipo VARCHAR, p_terreno VARCHAR, p_habilitacion VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE via SET nombre_estado = p_estado, nombre_municipio = p_municipio, nombre = p_nombre,
                   tipo_via = p_tipo, condicion_terreno = p_terreno, estado_habilitacion = p_habilitacion
     WHERE nombre_estado = p_estado_viejo AND nombre_municipio = p_municipio_viejo AND nombre = p_nombre_viejo;
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_eliminar_via(p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM via WHERE nombre_estado = p_estado AND nombre_municipio = p_municipio AND nombre = p_nombre;
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_agregar_modalidad_via(p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR, p_modalidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO permite (via_estado, via_municipio, via_nombre, nombre_modalidad)
    VALUES (p_estado, p_municipio, p_nombre, p_modalidad);
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_quitar_modalidad_via(p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR, p_modalidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM permite WHERE via_estado = p_estado AND via_municipio = p_municipio
                          AND via_nombre = p_nombre AND nombre_modalidad = p_modalidad;
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_agregar_tridimensionalidad(p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR, p_valor VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO via_tridimensionalidad (via_estado, via_municipio, via_nombre, tridimensionalidad)
    VALUES (p_estado, p_municipio, p_nombre, p_valor);
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_quitar_tridimensionalidad(p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR, p_valor VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM via_tridimensionalidad WHERE via_estado = p_estado AND via_municipio = p_municipio
                                         AND via_nombre = p_nombre AND tridimensionalidad = p_valor;
END $$;

-- RR-13 y RR-14: la parada se registra con su primera vía adyacente; si queda
-- activa, esa vía debe estar habilitada.
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_registrar_parada(p_codigo VARCHAR, p_nombre VARCHAR, p_tarifa NUMERIC, p_discapacidad BOOLEAN,
                                                p_latitud NUMERIC, p_longitud NUMERIC, p_elevacion NUMERIC,
                                                p_apertura TIME, p_cierre TIME, p_estado_operativo VARCHAR,
                                                p_modalidad VARCHAR, p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_habilitacion via.estado_habilitacion%TYPE;
BEGIN
    IF p_via_nombre IS NULL THEN
        RAISE EXCEPTION 'RR-13: la parada % debe ser adyacente a al menos una vía', p_codigo;
    END IF;
    INSERT INTO parada (codigo_terminal, nombre, tarifa_basica, adecuacion_discapacidad, latitud, longitud, elevacion,
                        hora_apertura, hora_cierre, estado_operativo, nombre_modalidad)
    VALUES (p_codigo, p_nombre, p_tarifa, p_discapacidad, p_latitud, p_longitud, p_elevacion,
            p_apertura, p_cierre, p_estado_operativo, p_modalidad);
    INSERT INTO adyacente_a (codigo_terminal, via_estado, via_municipio, via_nombre)
    VALUES (p_codigo, p_via_estado, p_via_municipio, p_via_nombre);
    SELECT estado_habilitacion INTO v_habilitacion FROM via
     WHERE nombre_estado = p_via_estado AND nombre_municipio = p_via_municipio AND nombre = p_via_nombre;
    IF p_estado_operativo = 'activa' AND v_habilitacion <> 'habilitada' THEN
        RAISE EXCEPTION 'RR-14: la parada activa % necesita una vía adyacente habilitada', p_codigo;
    END IF;
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_agregar_via_parada(p_codigo VARCHAR, p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO adyacente_a (codigo_terminal, via_estado, via_municipio, via_nombre)
    VALUES (p_codigo, p_via_estado, p_via_municipio, p_via_nombre);
END $$;

-- =============================================================================
-- 4. RUTAS · Autor: Carlota
-- =============================================================================
-- RR-17: una ruta es fija o dinámica, no ambas, y no puede quedar sin tipo.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_fija_insertar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM dinamica WHERE ruta_estado = NEW.ruta_estado
                  AND ruta_municipio = NEW.ruta_municipio AND ruta_nombre = NEW.ruta_nombre) THEN
        RAISE EXCEPTION 'RR-17: la ruta % ya es dinámica; no puede ser también fija', NEW.ruta_nombre;
    END IF;
    IF TG_OP = 'UPDATE'   -- excepción: TG_OP porque la función atiende INSERT y UPDATE
       AND (OLD.ruta_estado <> NEW.ruta_estado OR OLD.ruta_municipio <> NEW.ruta_municipio OR OLD.ruta_nombre <> NEW.ruta_nombre)
       AND NOT fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre) THEN
        RAISE EXCEPTION 'RR-17: la ruta % no puede quedar sin tipo (fija o dinámica)', OLD.ruta_nombre;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_fija_insertar BEFORE INSERT OR UPDATE ON fija
    FOR EACH ROW EXECUTE FUNCTION fn_t_fija_insertar();

-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_dinamica_insertar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM fija WHERE ruta_estado = NEW.ruta_estado
                  AND ruta_municipio = NEW.ruta_municipio AND ruta_nombre = NEW.ruta_nombre) THEN
        RAISE EXCEPTION 'RR-17: la ruta % ya es fija; no puede ser también dinámica', NEW.ruta_nombre;
    END IF;
    IF TG_OP = 'UPDATE'   -- excepción: TG_OP porque la función atiende INSERT y UPDATE
       AND (OLD.ruta_estado <> NEW.ruta_estado OR OLD.ruta_municipio <> NEW.ruta_municipio OR OLD.ruta_nombre <> NEW.ruta_nombre)
       AND NOT fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre) THEN
        RAISE EXCEPTION 'RR-17: la ruta % no puede quedar sin tipo (fija o dinámica)', OLD.ruta_nombre;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_dinamica_insertar BEFORE INSERT OR UPDATE ON dinamica
    FOR EACH ROW EXECUTE FUNCTION fn_t_dinamica_insertar();

-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_subtipo_ruta_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM ruta WHERE nombre_estado = OLD.ruta_estado
                  AND nombre_municipio = OLD.ruta_municipio AND nombre = OLD.ruta_nombre) THEN
        RAISE EXCEPTION 'RR-17: la ruta % no puede quedar sin tipo (fija o dinámica)', OLD.ruta_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_fija_borrar BEFORE DELETE ON fija
    FOR EACH ROW EXECUTE FUNCTION fn_t_subtipo_ruta_borrar();
CREATE TRIGGER trg_dinamica_borrar BEFORE DELETE ON dinamica
    FOR EACH ROW EXECUTE FUNCTION fn_t_subtipo_ruta_borrar();

-- RR-21: hitos y paradas de una ruta forman la secuencia 1..n sin huecos; cada
-- elemento nuevo toma el orden siguiente. Devuelve cuántos elementos tiene la ruta.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_elementos_ruta(p_estado VARCHAR, p_municipio VARCHAR, p_ruta VARCHAR)
RETURNS INTEGER LANGUAGE plpgsql AS $$
DECLARE
    v_hitos   INTEGER;
    v_paradas INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_hitos FROM incluye_hito
     WHERE ruta_estado = p_estado AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta;
    SELECT COUNT(*) INTO v_paradas FROM incluye_parada
     WHERE ruta_estado = p_estado AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta;
    RETURN v_hitos + v_paradas;
END $$;

-- RR-21 y RR-23 al agregar o modificar un hito: el de orden 1 está en el estado
-- y municipio de la ruta. RR-23 no es un CHECK porque impediría cambiar el nombre
-- de un territorio.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_incluye_hito_insertar() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_total INTEGER;
BEGIN
    IF TG_OP = 'INSERT' THEN   -- excepción: TG_OP porque la función atiende INSERT y UPDATE
        v_total := fn_elementos_ruta(NEW.ruta_estado, NEW.ruta_municipio, NEW.ruta_nombre);
        IF NEW.orden <> v_total + 1 THEN
            RAISE EXCEPTION 'RR-21: el siguiente orden de la ruta % es %', NEW.ruta_nombre, v_total + 1;
        END IF;
    ELSE
        IF OLD.orden <> NEW.orden THEN
            RAISE EXCEPTION 'RR-21: no se puede cambiar el orden de un elemento de la ruta %', NEW.ruta_nombre;
        END IF;
        IF (OLD.ruta_estado <> NEW.ruta_estado OR OLD.ruta_municipio <> NEW.ruta_municipio OR OLD.ruta_nombre <> NEW.ruta_nombre)
           AND NOT fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre) THEN
            RAISE EXCEPTION 'RR-21: no se puede mover un hito de la ruta % a otra ruta', OLD.ruta_nombre;
        END IF;
        IF (OLD.hito_estado <> NEW.hito_estado OR OLD.hito_municipio <> NEW.hito_municipio
            OR OLD.hito_parroquia <> NEW.hito_parroquia OR OLD.hito_nombre <> NEW.hito_nombre)
           AND NOT fn_hito_renombrado(OLD.hito_estado, OLD.hito_municipio, OLD.hito_parroquia, OLD.hito_nombre)
           AND EXISTS (SELECT 1 FROM incluye i
                         JOIN experiencia e ON e.titulo = i.exp_titulo AND e.fecha_activacion = i.exp_fecha_activacion
                        WHERE e.ruta_estado = OLD.ruta_estado AND e.ruta_municipio = OLD.ruta_municipio
                          AND e.ruta_nombre = OLD.ruta_nombre
                          AND i.hito_estado = OLD.hito_estado AND i.hito_municipio = OLD.hito_municipio
                          AND i.hito_parroquia = OLD.hito_parroquia AND i.hito_nombre = OLD.hito_nombre) THEN
            RAISE EXCEPTION 'RR-33: una experiencia de la ruta % incluye el hito %', OLD.ruta_nombre, OLD.hito_nombre;
        END IF;
    END IF;
    IF NEW.orden = 1
       AND NOT (TG_OP = 'UPDATE' AND (fn_hito_renombrado(OLD.hito_estado, OLD.hito_municipio, OLD.hito_parroquia, OLD.hito_nombre)
                                      OR fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre)))
       AND (NEW.hito_estado <> NEW.ruta_estado OR NEW.hito_municipio <> NEW.ruta_municipio) THEN
        RAISE EXCEPTION 'RR-23: el primer hito de la ruta % debe estar en el municipio de la ruta', NEW.ruta_nombre;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_incluye_hito_insertar BEFORE INSERT OR UPDATE ON incluye_hito
    FOR EACH ROW EXECUTE FUNCTION fn_t_incluye_hito_insertar();

-- RR-21 y RR-15 al agregar o modificar una parada en la ruta.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_incluye_parada_insertar() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_total INTEGER;
BEGIN
    IF TG_OP = 'INSERT' THEN   -- excepción: TG_OP porque la función atiende INSERT y UPDATE
        v_total := fn_elementos_ruta(NEW.ruta_estado, NEW.ruta_municipio, NEW.ruta_nombre);
        IF NEW.orden <> v_total + 1 THEN
            RAISE EXCEPTION 'RR-21: el siguiente orden de la ruta % es %', NEW.ruta_nombre, v_total + 1;
        END IF;
    ELSE
        IF OLD.orden <> NEW.orden THEN
            RAISE EXCEPTION 'RR-21: no se puede cambiar el orden de un elemento de la ruta %', NEW.ruta_nombre;
        END IF;
        IF (OLD.ruta_estado <> NEW.ruta_estado OR OLD.ruta_municipio <> NEW.ruta_municipio OR OLD.ruta_nombre <> NEW.ruta_nombre)
           AND NOT fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre) THEN
            RAISE EXCEPTION 'RR-21: no se puede mover una parada de la ruta % a otra ruta', OLD.ruta_nombre;
        END IF;
    END IF;
    IF EXISTS (SELECT 1 FROM adyacente_a a
                 JOIN transcurrido t ON t.via_estado = a.via_estado AND t.via_municipio = a.via_municipio
                                    AND t.via_nombre = a.via_nombre
                 JOIN via v ON v.nombre_estado = a.via_estado AND v.nombre_municipio = a.via_municipio
                           AND v.nombre = a.via_nombre
                WHERE a.codigo_terminal = NEW.codigo_terminal AND t.ruta_estado = NEW.ruta_estado
                  AND t.ruta_municipio = NEW.ruta_municipio AND t.ruta_nombre = NEW.ruta_nombre
                  AND v.estado_habilitacion = 'cierre total por mantenimiento') THEN
        RAISE EXCEPTION 'RR-15: la parada % comparte con la ruta % una vía con cierre total',
            NEW.codigo_terminal, NEW.ruta_nombre;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_incluye_parada_insertar BEFORE INSERT OR UPDATE ON incluye_parada
    FOR EACH ROW EXECUTE FUNCTION fn_t_incluye_parada_insertar();

-- RR-18, RR-21, RR-22 y RR-33 al quitar un hito: solo se quita el último
-- elemento, la ruta conserva dos elementos y un hito, y no se quita un hito que
-- incluye una experiencia de esa ruta.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_incluye_hito_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_total INTEGER;
BEGIN
    IF EXISTS (SELECT 1 FROM ruta WHERE nombre_estado = OLD.ruta_estado
                  AND nombre_municipio = OLD.ruta_municipio AND nombre = OLD.ruta_nombre) THEN
        v_total := fn_elementos_ruta(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre);
        IF OLD.orden <> v_total THEN
            RAISE EXCEPTION 'RR-21: solo se puede quitar el último elemento de la ruta % (orden %)', OLD.ruta_nombre, v_total;
        END IF;
        IF v_total <= 2 THEN
            RAISE EXCEPTION 'RR-22: la ruta % debe conservar al menos dos elementos', OLD.ruta_nombre;
        END IF;
        IF NOT EXISTS (SELECT 1 FROM incluye_hito
                        WHERE ruta_estado = OLD.ruta_estado AND ruta_municipio = OLD.ruta_municipio
                          AND ruta_nombre = OLD.ruta_nombre AND orden <> OLD.orden) THEN
            RAISE EXCEPTION 'RR-18: la ruta % debe conservar al menos un hito', OLD.ruta_nombre;
        END IF;
        IF EXISTS (SELECT 1 FROM incluye i
                     JOIN experiencia e ON e.titulo = i.exp_titulo AND e.fecha_activacion = i.exp_fecha_activacion
                    WHERE e.ruta_estado = OLD.ruta_estado AND e.ruta_municipio = OLD.ruta_municipio
                      AND e.ruta_nombre = OLD.ruta_nombre
                      AND i.hito_estado = OLD.hito_estado AND i.hito_municipio = OLD.hito_municipio
                      AND i.hito_parroquia = OLD.hito_parroquia AND i.hito_nombre = OLD.hito_nombre) THEN
            RAISE EXCEPTION 'RR-33: una experiencia de la ruta % incluye el hito %', OLD.ruta_nombre, OLD.hito_nombre;
        END IF;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_incluye_hito_borrar BEFORE DELETE ON incluye_hito
    FOR EACH ROW EXECUTE FUNCTION fn_t_incluye_hito_borrar();

-- RR-21 y RR-22 al quitar una parada.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_incluye_parada_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_total INTEGER;
BEGIN
    IF EXISTS (SELECT 1 FROM ruta WHERE nombre_estado = OLD.ruta_estado
                  AND nombre_municipio = OLD.ruta_municipio AND nombre = OLD.ruta_nombre) THEN
        v_total := fn_elementos_ruta(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre);
        IF OLD.orden <> v_total THEN
            RAISE EXCEPTION 'RR-21: solo se puede quitar el último elemento de la ruta % (orden %)', OLD.ruta_nombre, v_total;
        END IF;
        IF v_total <= 2 THEN
            RAISE EXCEPTION 'RR-22: la ruta % debe conservar al menos dos elementos', OLD.ruta_nombre;
        END IF;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_incluye_parada_borrar BEFORE DELETE ON incluye_parada
    FOR EACH ROW EXECUTE FUNCTION fn_t_incluye_parada_borrar();

-- RR-15 al agregar una vía a la ruta: si la vía está cerrada, ninguna parada de
-- la ruta puede ser adyacente a ella.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_transcurrido_insertar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM via v
                 JOIN adyacente_a a ON a.via_estado = v.nombre_estado AND a.via_municipio = v.nombre_municipio
                                   AND a.via_nombre = v.nombre
                 JOIN incluye_parada ip ON ip.codigo_terminal = a.codigo_terminal
                WHERE v.nombre_estado = NEW.via_estado AND v.nombre_municipio = NEW.via_municipio
                  AND v.nombre = NEW.via_nombre AND v.estado_habilitacion = 'cierre total por mantenimiento'
                  AND ip.ruta_estado = NEW.ruta_estado AND ip.ruta_municipio = NEW.ruta_municipio
                  AND ip.ruta_nombre = NEW.ruta_nombre) THEN
        RAISE EXCEPTION 'RR-15: la vía % está cerrada y es adyacente a una parada de la ruta %', NEW.via_nombre, NEW.ruta_nombre;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_transcurrido_insertar BEFORE INSERT OR UPDATE ON transcurrido
    FOR EACH ROW EXECUTE FUNCTION fn_t_transcurrido_insertar();

-- RR-19: toda ruta transcurre por al menos una vía.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_transcurrido_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM ruta WHERE nombre_estado = OLD.ruta_estado
                  AND nombre_municipio = OLD.ruta_municipio AND nombre = OLD.ruta_nombre)
       AND NOT EXISTS (SELECT 1 FROM transcurrido
                        WHERE ruta_estado = OLD.ruta_estado AND ruta_municipio = OLD.ruta_municipio
                          AND ruta_nombre = OLD.ruta_nombre
                          AND NOT (via_estado = OLD.via_estado AND via_municipio = OLD.via_municipio
                                   AND via_nombre = OLD.via_nombre)) THEN
        RAISE EXCEPTION 'RR-19: la ruta % debe transcurrir por al menos una vía', OLD.ruta_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_transcurrido_borrar BEFORE DELETE ON transcurrido
    FOR EACH ROW EXECUTE FUNCTION fn_t_transcurrido_borrar();

-- RR-20: toda ruta dinámica tiene al menos una modalidad preferida.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_prefiere_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM dinamica WHERE ruta_estado = OLD.ruta_estado
                  AND ruta_municipio = OLD.ruta_municipio AND ruta_nombre = OLD.ruta_nombre)
       AND NOT EXISTS (SELECT 1 FROM prefiere
                        WHERE ruta_estado = OLD.ruta_estado AND ruta_municipio = OLD.ruta_municipio
                          AND ruta_nombre = OLD.ruta_nombre AND nombre_modalidad <> OLD.nombre_modalidad) THEN
        RAISE EXCEPTION 'RR-20: la ruta dinámica % debe conservar al menos una modalidad preferida', OLD.ruta_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_prefiere_borrar BEFORE DELETE ON prefiere
    FOR EACH ROW EXECUTE FUNCTION fn_t_prefiere_borrar();

-- RR-24: todo recorrido realizado tiene al menos una fecha y hora.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_realiza_fecha_hora_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM realiza
                WHERE tipo_doc_visitante = OLD.tipo_doc_visitante AND num_doc_visitante = OLD.num_doc_visitante
                  AND ruta_estado = OLD.ruta_estado AND ruta_municipio = OLD.ruta_municipio
                  AND ruta_nombre = OLD.ruta_nombre)
       AND NOT EXISTS (SELECT 1 FROM realiza_fecha_hora
                        WHERE tipo_doc_visitante = OLD.tipo_doc_visitante AND num_doc_visitante = OLD.num_doc_visitante
                          AND ruta_estado = OLD.ruta_estado AND ruta_municipio = OLD.ruta_municipio
                          AND ruta_nombre = OLD.ruta_nombre AND fecha_hora <> OLD.fecha_hora) THEN
        RAISE EXCEPTION 'RR-24: el recorrido de la ruta % debe conservar al menos una fecha y hora', OLD.ruta_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_realiza_fecha_hora_borrar BEFORE DELETE ON realiza_fecha_hora
    FOR EACH ROW EXECUTE FUNCTION fn_t_realiza_fecha_hora_borrar();

-- RR-50: toda ruta pertenece a al menos una categoría.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_categoriza_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM ruta WHERE nombre_estado = OLD.ruta_estado
                  AND nombre_municipio = OLD.ruta_municipio AND nombre = OLD.ruta_nombre)
       AND NOT EXISTS (SELECT 1 FROM categoriza
                        WHERE ruta_estado = OLD.ruta_estado AND ruta_municipio = OLD.ruta_municipio
                          AND ruta_nombre = OLD.ruta_nombre AND nombre_categoria <> OLD.nombre_categoria) THEN
        RAISE EXCEPTION 'RR-50: la ruta % debe conservar al menos una categoría', OLD.ruta_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_categoriza_borrar BEFORE DELETE ON categoriza
    FOR EACH ROW EXECUTE FUNCTION fn_t_categoriza_borrar();

-- Parte común de las rutas fija y dinámica: la ruta, sus dos primeros hitos
-- (RR-18, RR-22), su primera vía (RR-19) y su primera categoría (RR-50). El
-- origen de la ruta es el estado y municipio del primer hito (RR-23).
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_insertar_ruta(p_nombre VARCHAR, p_duracion SMALLINT, p_horario TIME, p_dificultad VARCHAR,
                                             p_h1_estado VARCHAR, p_h1_municipio VARCHAR, p_h1_parroquia VARCHAR, p_h1_nombre VARCHAR,
                                             p_h2_estado VARCHAR, p_h2_municipio VARCHAR, p_h2_parroquia VARCHAR, p_h2_nombre VARCHAR,
                                             p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR,
                                             p_categoria VARCHAR)
LANGUAGE plpgsql AS $$
BEGIN
    IF p_h1_nombre IS NULL OR p_h2_nombre IS NULL THEN
        RAISE EXCEPTION 'RR-22: la ruta debe tener al menos dos hitos';
    END IF;
    INSERT INTO ruta (nombre_estado, nombre_municipio, nombre, duracion_estimada, mejor_horario_inicio, nivel_dificultad)
    VALUES (p_h1_estado, p_h1_municipio, p_nombre, p_duracion, p_horario, p_dificultad);
    INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden)
    VALUES (p_h1_estado, p_h1_municipio, p_nombre, p_h1_estado, p_h1_municipio, p_h1_parroquia, p_h1_nombre, 1);
    INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden)
    VALUES (p_h1_estado, p_h1_municipio, p_nombre, p_h2_estado, p_h2_municipio, p_h2_parroquia, p_h2_nombre, 2);
    INSERT INTO transcurrido (ruta_estado, ruta_municipio, ruta_nombre, via_estado, via_municipio, via_nombre)
    VALUES (p_h1_estado, p_h1_municipio, p_nombre, p_via_estado, p_via_municipio, p_via_nombre);
    INSERT INTO categoriza (ruta_estado, ruta_municipio, ruta_nombre, nombre_categoria)
    VALUES (p_h1_estado, p_h1_municipio, p_nombre, p_categoria);
END $$;

-- RR-17 a RR-22 y RR-50: ruta fija (curada por una institución).
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_crear_ruta_fija(p_nombre VARCHAR, p_duracion SMALLINT, p_horario TIME, p_dificultad VARCHAR,
                                               p_h1_estado VARCHAR, p_h1_municipio VARCHAR, p_h1_parroquia VARCHAR, p_h1_nombre VARCHAR,
                                               p_h2_estado VARCHAR, p_h2_municipio VARCHAR, p_h2_parroquia VARCHAR, p_h2_nombre VARCHAR,
                                               p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR,
                                               p_categoria VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_insertar_ruta(p_nombre, p_duracion, p_horario, p_dificultad,
                          p_h1_estado, p_h1_municipio, p_h1_parroquia, p_h1_nombre,
                          p_h2_estado, p_h2_municipio, p_h2_parroquia, p_h2_nombre,
                          p_via_estado, p_via_municipio, p_via_nombre, p_categoria);
    INSERT INTO fija (ruta_estado, ruta_municipio, ruta_nombre) VALUES (p_h1_estado, p_h1_municipio, p_nombre);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_crear_ruta_fija falló: %', SQLERRM;
        RAISE;
END $$;

-- RR-17 a RR-22 y RR-50: ruta dinámica armada por un visitante, con su primera
-- modalidad preferida.
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_crear_ruta_dinamica(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                   p_nombre VARCHAR, p_duracion SMALLINT, p_horario TIME, p_dificultad VARCHAR,
                                                   p_h1_estado VARCHAR, p_h1_municipio VARCHAR, p_h1_parroquia VARCHAR, p_h1_nombre VARCHAR,
                                                   p_h2_estado VARCHAR, p_h2_municipio VARCHAR, p_h2_parroquia VARCHAR, p_h2_nombre VARCHAR,
                                                   p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR,
                                                   p_categoria VARCHAR, p_modalidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_insertar_ruta(p_nombre, p_duracion, p_horario, p_dificultad,
                          p_h1_estado, p_h1_municipio, p_h1_parroquia, p_h1_nombre,
                          p_h2_estado, p_h2_municipio, p_h2_parroquia, p_h2_nombre,
                          p_via_estado, p_via_municipio, p_via_nombre, p_categoria);
    INSERT INTO dinamica (ruta_estado, ruta_municipio, ruta_nombre, tipo_doc_autor, num_doc_autor)
    VALUES (p_h1_estado, p_h1_municipio, p_nombre, p_tipo_doc, p_num_doc);
    INSERT INTO prefiere (ruta_estado, ruta_municipio, ruta_nombre, nombre_modalidad)
    VALUES (p_h1_estado, p_h1_municipio, p_nombre, p_modalidad);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_crear_ruta_dinamica falló: %', SQLERRM;
        RAISE;
END $$;

-- Revisa que la ruta sea una ruta dinámica del visitante que la modifica.
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_exigir_autor_ruta(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                 p_estado VARCHAR, p_municipio VARCHAR, p_ruta VARCHAR)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dinamica
                    WHERE ruta_estado = p_estado AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta
                      AND tipo_doc_autor = p_tipo_doc AND num_doc_autor = p_num_doc) THEN
        RAISE EXCEPTION 'Solo el autor de la ruta dinámica % puede modificarla', p_ruta;
    END IF;
END $$;

-- RR-21: agrega un hito al final de la ruta dinámica.
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_agregar_hito_ruta(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                 p_estado VARCHAR, p_municipio VARCHAR, p_ruta VARCHAR,
                                                 p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                 p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_autor_ruta(p_tipo_doc, p_num_doc, p_estado, p_municipio, p_ruta);
    INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden)
    VALUES (p_estado, p_municipio, p_ruta, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre,
            fn_elementos_ruta(p_estado, p_municipio, p_ruta) + 1);
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_agregar_modalidad_ruta(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                      p_estado VARCHAR, p_municipio VARCHAR, p_ruta VARCHAR, p_modalidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_autor_ruta(p_tipo_doc, p_num_doc, p_estado, p_municipio, p_ruta);
    INSERT INTO prefiere (ruta_estado, ruta_municipio, ruta_nombre, nombre_modalidad)
    VALUES (p_estado, p_municipio, p_ruta, p_modalidad);
END $$;

-- RR-21 y RR-15: agrega una parada al final de una ruta (uso administrativo).
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_agregar_parada_ruta(p_estado VARCHAR, p_municipio VARCHAR, p_ruta VARCHAR, p_codigo VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden)
    VALUES (p_estado, p_municipio, p_ruta, p_codigo, fn_elementos_ruta(p_estado, p_municipio, p_ruta) + 1);
END $$;

-- RR-24: registra que un visitante realizó una ruta, con su fecha y hora.
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_registrar_recorrido(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_estado VARCHAR,
                                                   p_municipio VARCHAR, p_ruta VARCHAR, p_fecha_hora TIMESTAMP)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM realiza
                    WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc
                      AND ruta_estado = p_estado AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta) THEN
        INSERT INTO realiza (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre)
        VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_ruta);
    END IF;
    INSERT INTO realiza_fecha_hora (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre, fecha_hora)
    VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_ruta, p_fecha_hora);
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_modificar_recorrido(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_estado VARCHAR, p_municipio VARCHAR,
                                                   p_ruta VARCHAR, p_fecha_vieja TIMESTAMP, p_fecha_nueva TIMESTAMP)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE realiza_fecha_hora SET fecha_hora = p_fecha_nueva
     WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc AND ruta_estado = p_estado
       AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta AND fecha_hora = p_fecha_vieja;
END $$;

-- RR-24: si el recorrido no tiene otras fechas, se borra el recorrido completo.
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_eliminar_recorrido(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_estado VARCHAR,
                                                  p_municipio VARCHAR, p_ruta VARCHAR, p_fecha_hora TIMESTAMP)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fechas INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_fechas FROM realiza_fecha_hora
     WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc AND ruta_estado = p_estado
       AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta AND fecha_hora <> p_fecha_hora;
    IF v_fechas = 0 THEN
        DELETE FROM realiza
         WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc AND ruta_estado = p_estado
           AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta;
    ELSE
        DELETE FROM realiza_fecha_hora
         WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc AND ruta_estado = p_estado
           AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta AND fecha_hora = p_fecha_hora;
    END IF;
END $$;

-- =============================================================================
-- 5. ACTORES · Autor: Luis
-- =============================================================================
-- RR-27: todo guía domina al menos un idioma.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_domina_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM guia WHERE num_registro_turistico = OLD.guia_registro AND codigo_licencia = OLD.guia_licencia)
       AND NOT EXISTS (SELECT 1 FROM domina
                        WHERE guia_registro = OLD.guia_registro AND guia_licencia = OLD.guia_licencia
                          AND nombre_idioma <> OLD.nombre_idioma) THEN
        RAISE EXCEPTION 'RR-27: el guía % debe dominar al menos un idioma', OLD.guia_registro;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_domina_borrar BEFORE DELETE ON domina
    FOR EACH ROW EXECUTE FUNCTION fn_t_domina_borrar();

-- RR-28: cada generador pertenece a un solo visitante, guía o institución.
-- RR-29: cada validador pertenece a un solo comercio o guía.
-- (El UNIQUE de cada tabla impide repetirlo dentro de la misma tabla.)
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_visitante_generador() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM guia WHERE id_generador = NEW.id_generador)
       OR EXISTS (SELECT 1 FROM institucion WHERE id_generador = NEW.id_generador) THEN
        RAISE EXCEPTION 'RR-28: el generador % ya pertenece a otro actor', NEW.id_generador;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_visitante_generador BEFORE INSERT OR UPDATE ON visitante
    FOR EACH ROW EXECUTE FUNCTION fn_t_visitante_generador();

-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_institucion_generador() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM visitante WHERE id_generador = NEW.id_generador)
       OR EXISTS (SELECT 1 FROM guia WHERE id_generador = NEW.id_generador) THEN
        RAISE EXCEPTION 'RR-28: el generador % ya pertenece a otro actor', NEW.id_generador;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_institucion_generador BEFORE INSERT OR UPDATE ON institucion
    FOR EACH ROW EXECUTE FUNCTION fn_t_institucion_generador();

-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_guia_categorias() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM visitante WHERE id_generador = NEW.id_generador)
       OR EXISTS (SELECT 1 FROM institucion WHERE id_generador = NEW.id_generador) THEN
        RAISE EXCEPTION 'RR-28: el generador % ya pertenece a otro actor', NEW.id_generador;
    END IF;
    IF EXISTS (SELECT 1 FROM comercio WHERE id_validador = NEW.id_validador) THEN
        RAISE EXCEPTION 'RR-29: el validador % ya pertenece a un comercio', NEW.id_validador;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_guia_categorias BEFORE INSERT OR UPDATE ON guia
    FOR EACH ROW EXECUTE FUNCTION fn_t_guia_categorias();

-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_comercio_validador() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM guia WHERE id_validador = NEW.id_validador) THEN
        RAISE EXCEPTION 'RR-29: el validador % ya pertenece a un guía', NEW.id_validador;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_comercio_validador BEFORE INSERT OR UPDATE ON comercio
    FOR EACH ROW EXECUTE FUNCTION fn_t_comercio_validador();

-- Siguiente clave de las categorías GENERADOR y VALIDADOR (máximo + 1).
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_nuevo_generador() RETURNS INTEGER LANGUAGE plpgsql AS $$
DECLARE
    v_id generador.id_generador%TYPE;
BEGIN
    SELECT MAX(id_generador) INTO v_id FROM generador;
    IF v_id IS NULL THEN v_id := 0; END IF;
    INSERT INTO generador (id_generador) VALUES (v_id + 1);
    RETURN v_id + 1;
END $$;

-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_nuevo_validador() RETURNS INTEGER LANGUAGE plpgsql AS $$
DECLARE
    v_id validador.id_validador%TYPE;
BEGIN
    SELECT MAX(id_validador) INTO v_id FROM validador;
    IF v_id IS NULL THEN v_id := 0; END IF;
    INSERT INTO validador (id_validador) VALUES (v_id + 1);
    RETURN v_id + 1;
END $$;

-- RR-28: el visitante se registra con su generador de alertas.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_registrar_visitante(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                   p_primer_nombre VARCHAR, p_segundo_nombre VARCHAR,
                                                   p_primer_apellido VARCHAR, p_segundo_apellido VARCHAR,
                                                   p_pais VARCHAR, p_telefono VARCHAR, p_grupo_sanguineo VARCHAR,
                                                   p_contrasena VARCHAR, p_idioma VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO visitante (tipo_documento, numero_documento, primer_nombre, segundo_nombre, primer_apellido,
                           segundo_apellido, pais_origen, telefono_emergencia, grupo_sanguineo, contrasena,
                           idioma_nativo, id_generador)
    VALUES (p_tipo_doc, p_num_doc, p_primer_nombre, p_segundo_nombre, p_primer_apellido,
            p_segundo_apellido, p_pais, p_telefono, p_grupo_sanguineo, p_contrasena,
            p_idioma, fn_nuevo_generador());
END $$;

-- RR-27, RR-28 y RR-29: el guía se registra con su primer idioma, su generador y su validador.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_registrar_guia(p_registro VARCHAR, p_licencia VARCHAR, p_acreditacion VARCHAR,
                                              p_anios SMALLINT, p_tarifa NUMERIC, p_zona VARCHAR,
                                              p_contrasena VARCHAR, p_idioma VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO guia (num_registro_turistico, codigo_licencia, acreditacion, anios_trayectoria, tarifa_horaria,
                      zona_asignada, contrasena, id_generador, id_validador)
    VALUES (p_registro, p_licencia, p_acreditacion, p_anios, p_tarifa, p_zona, p_contrasena,
            fn_nuevo_generador(), fn_nuevo_validador());
    INSERT INTO domina (guia_registro, guia_licencia, nombre_idioma) VALUES (p_registro, p_licencia, p_idioma);
END $$;

-- RR-29: el comercio se registra con su validador.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_registrar_comercio(p_rif VARCHAR, p_razon_social VARCHAR, p_categoria VARCHAR,
                                                  p_latitud NUMERIC, p_longitud NUMERIC, p_apertura TIME, p_cierre TIME,
                                                  p_contrasena VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO comercio (rif, razon_social, categoria_comercial, latitud, longitud, hora_apertura, hora_cierre,
                          contrasena, id_validador)
    VALUES (p_rif, p_razon_social, p_categoria, p_latitud, p_longitud, p_apertura, p_cierre,
            p_contrasena, fn_nuevo_validador());
END $$;

-- RR-28: la institución se registra con su generador de alertas.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_registrar_institucion(p_rif VARCHAR, p_denominacion VARCHAR, p_nivel VARCHAR, p_contrasena VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO institucion (rif_institucional, denominacion_oficial, nivel_territorial, contrasena, id_generador)
    VALUES (p_rif, p_denominacion, p_nivel, p_contrasena, fn_nuevo_generador());
END $$;

-- Inicio de sesión: compara el hash de la contraseña. El rol de la institución
-- en la aplicación se llama «ente». El visitante se identifica con su tipo y su
-- número de documento ('pasaporte X123') y el guía con su registro turístico y
-- su licencia ('RNT-2301 LG-9001'): ninguno de esos datos es clave por sí solo.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_login(p_rol VARCHAR, p_identificador VARCHAR, p_contrasena VARCHAR)
RETURNS BOOLEAN LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF p_rol = 'visitante' THEN
        RETURN EXISTS (SELECT 1 FROM visitante
                        WHERE tipo_documento || ' ' || numero_documento = p_identificador AND contrasena = p_contrasena);
    ELSIF p_rol = 'guia' THEN
        RETURN EXISTS (SELECT 1 FROM guia
                        WHERE num_registro_turistico || ' ' || codigo_licencia = p_identificador AND contrasena = p_contrasena);
    ELSIF p_rol = 'comercio' THEN
        RETURN EXISTS (SELECT 1 FROM comercio WHERE rif = p_identificador AND contrasena = p_contrasena);
    ELSIF p_rol = 'ente' THEN
        RETURN EXISTS (SELECT 1 FROM institucion WHERE rif_institucional = p_identificador AND contrasena = p_contrasena);
    END IF;
    RETURN FALSE;
END $$;

-- Perfil de cada actor. Si la contraseña llega vacía (NULL) se conserva la actual.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_guardar_perfil_visitante(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                        p_primer_nombre VARCHAR, p_segundo_nombre VARCHAR,
                                                        p_primer_apellido VARCHAR, p_segundo_apellido VARCHAR,
                                                        p_pais VARCHAR, p_telefono VARCHAR, p_grupo_sanguineo VARCHAR,
                                                        p_idioma VARCHAR, p_contrasena VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE visitante
       SET primer_nombre = p_primer_nombre, segundo_nombre = p_segundo_nombre,
           primer_apellido = p_primer_apellido, segundo_apellido = p_segundo_apellido,
           pais_origen = p_pais, telefono_emergencia = p_telefono, grupo_sanguineo = p_grupo_sanguineo,
           idioma_nativo = p_idioma
     WHERE tipo_documento = p_tipo_doc AND numero_documento = p_num_doc;
    IF p_contrasena IS NOT NULL THEN
        UPDATE visitante SET contrasena = p_contrasena
         WHERE tipo_documento = p_tipo_doc AND numero_documento = p_num_doc;
    END IF;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_quitar_accesibilidades(p_tipo_doc VARCHAR, p_num_doc VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM visitante_accesibilidad WHERE tipo_documento = p_tipo_doc AND numero_documento = p_num_doc;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_agregar_accesibilidad(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_accesibilidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO visitante_accesibilidad (tipo_documento, numero_documento, accesibilidad)
    VALUES (p_tipo_doc, p_num_doc, p_accesibilidad);
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_guardar_perfil_guia(p_registro VARCHAR, p_licencia VARCHAR, p_acreditacion VARCHAR,
                                                   p_anios SMALLINT, p_tarifa NUMERIC, p_zona VARCHAR, p_contrasena VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE guia SET acreditacion = p_acreditacion, anios_trayectoria = p_anios,
                    tarifa_horaria = p_tarifa, zona_asignada = p_zona
     WHERE num_registro_turistico = p_registro AND codigo_licencia = p_licencia;
    IF p_contrasena IS NOT NULL THEN
        UPDATE guia SET contrasena = p_contrasena
         WHERE num_registro_turistico = p_registro AND codigo_licencia = p_licencia;
    END IF;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_quitar_especialidades(p_registro VARCHAR, p_licencia VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM guia_especialidad WHERE guia_registro = p_registro AND guia_licencia = p_licencia;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_agregar_especialidad(p_registro VARCHAR, p_licencia VARCHAR, p_especialidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO guia_especialidad (guia_registro, guia_licencia, especialidad) VALUES (p_registro, p_licencia, p_especialidad);
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_agregar_idioma_guia(p_registro VARCHAR, p_licencia VARCHAR, p_idioma VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO domina (guia_registro, guia_licencia, nombre_idioma) VALUES (p_registro, p_licencia, p_idioma);
END $$;

-- RR-27 lo revisa el trigger de domina.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_quitar_idioma_guia(p_registro VARCHAR, p_licencia VARCHAR, p_idioma VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM domina WHERE guia_registro = p_registro AND guia_licencia = p_licencia AND nombre_idioma = p_idioma;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_guardar_perfil_comercio(p_rif VARCHAR, p_razon_social VARCHAR, p_categoria VARCHAR,
                                                       p_aforo INTEGER, p_permiso VARCHAR, p_apertura TIME, p_cierre TIME,
                                                       p_cuenta VARCHAR, p_contrasena VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE comercio SET razon_social = p_razon_social, categoria_comercial = p_categoria, aforo = p_aforo,
                        permiso_sanitario = p_permiso, hora_apertura = p_apertura, hora_cierre = p_cierre,
                        cuenta_bancaria = p_cuenta
     WHERE rif = p_rif;
    IF p_contrasena IS NOT NULL THEN
        UPDATE comercio SET contrasena = p_contrasena WHERE rif = p_rif;
    END IF;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_guardar_perfil_institucion(p_rif VARCHAR, p_denominacion VARCHAR, p_nivel VARCHAR,
                                                          p_decreto VARCHAR, p_enlace_primer_nombre VARCHAR,
                                                          p_enlace_segundo_nombre VARCHAR, p_enlace_primer_apellido VARCHAR,
                                                          p_enlace_segundo_apellido VARCHAR, p_contrasena VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE institucion SET denominacion_oficial = p_denominacion, nivel_territorial = p_nivel,
                           decreto_adscripcion = p_decreto, enlace_primer_nombre = p_enlace_primer_nombre,
                           enlace_segundo_nombre = p_enlace_segundo_nombre,
                           enlace_primer_apellido = p_enlace_primer_apellido,
                           enlace_segundo_apellido = p_enlace_segundo_apellido
     WHERE rif_institucional = p_rif;
    IF p_contrasena IS NOT NULL THEN
        UPDATE institucion SET contrasena = p_contrasena WHERE rif_institucional = p_rif;
    END IF;
END $$;

-- Catálogos de valores (modalidad, idioma y categoría).
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_agregar_catalogo(p_catalogo VARCHAR, p_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF p_catalogo = 'modalidad' THEN INSERT INTO modalidad (nombre) VALUES (p_nombre);
    ELSIF p_catalogo = 'idioma' THEN INSERT INTO idioma (nombre) VALUES (p_nombre);
    ELSIF p_catalogo = 'categoria' THEN INSERT INTO categoria (nombre) VALUES (p_nombre);
    ELSE RAISE EXCEPTION 'Catálogo no válido: %', p_catalogo;
    END IF;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_renombrar_catalogo(p_catalogo VARCHAR, p_viejo VARCHAR, p_nuevo VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF p_catalogo = 'modalidad' THEN UPDATE modalidad SET nombre = p_nuevo WHERE nombre = p_viejo;
    ELSIF p_catalogo = 'idioma' THEN UPDATE idioma SET nombre = p_nuevo WHERE nombre = p_viejo;
    ELSIF p_catalogo = 'categoria' THEN UPDATE categoria SET nombre = p_nuevo WHERE nombre = p_viejo;
    ELSE RAISE EXCEPTION 'Catálogo no válido: %', p_catalogo;
    END IF;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_eliminar_catalogo(p_catalogo VARCHAR, p_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF p_catalogo = 'modalidad' THEN DELETE FROM modalidad WHERE nombre = p_nombre;
    ELSIF p_catalogo = 'idioma' THEN DELETE FROM idioma WHERE nombre = p_nombre;
    ELSIF p_catalogo = 'categoria' THEN DELETE FROM categoria WHERE nombre = p_nombre;
    ELSE RAISE EXCEPTION 'Catálogo no válido: %', p_catalogo;
    END IF;
END $$;

-- =============================================================================
-- 6. OFERTA Y ACCESO · Autor: Luis
-- =============================================================================
-- RR-32: toda experiencia incluye al menos un hito o integra al menos un servicio.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_experiencia_vacia(p_titulo VARCHAR, p_fecha DATE)
RETURNS BOOLEAN LANGUAGE plpgsql AS $$
BEGIN
    RETURN EXISTS (SELECT 1 FROM experiencia WHERE titulo = p_titulo AND fecha_activacion = p_fecha)
       AND NOT EXISTS (SELECT 1 FROM incluye WHERE exp_titulo = p_titulo AND exp_fecha_activacion = p_fecha)
       AND NOT EXISTS (SELECT 1 FROM integra WHERE exp_titulo = p_titulo AND exp_fecha_activacion = p_fecha);
END $$;

-- Los triggers corren después de borrar la fila de incluye o integra, así ven
-- si la experiencia quedó vacía.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_contenido_experiencia_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF fn_experiencia_vacia(OLD.exp_titulo, OLD.exp_fecha_activacion) THEN
        RAISE EXCEPTION 'RR-32: la experiencia % debe incluir al menos un hito o un servicio', OLD.exp_titulo;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_incluye_borrar AFTER DELETE ON incluye
    FOR EACH ROW EXECUTE FUNCTION fn_t_contenido_experiencia_borrar();
CREATE TRIGGER trg_integra_borrar AFTER DELETE ON integra
    FOR EACH ROW EXECUTE FUNCTION fn_t_contenido_experiencia_borrar();

-- RR-33: los hitos que incluye una experiencia forman parte de su ruta.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_incluye_insertar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'UPDATE'   -- excepción: TG_OP porque la función atiende INSERT y UPDATE
       AND fn_hito_renombrado(OLD.hito_estado, OLD.hito_municipio, OLD.hito_parroquia, OLD.hito_nombre) THEN
        RETURN NEW;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM experiencia e
                     JOIN incluye_hito ih ON ih.ruta_estado = e.ruta_estado AND ih.ruta_municipio = e.ruta_municipio
                                         AND ih.ruta_nombre = e.ruta_nombre
                    WHERE e.titulo = NEW.exp_titulo AND e.fecha_activacion = NEW.exp_fecha_activacion
                      AND ih.hito_estado = NEW.hito_estado AND ih.hito_municipio = NEW.hito_municipio
                      AND ih.hito_parroquia = NEW.hito_parroquia AND ih.hito_nombre = NEW.hito_nombre) THEN
        RAISE EXCEPTION 'RR-33: el hito % no forma parte de la ruta de la experiencia %', NEW.hito_nombre, NEW.exp_titulo;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_incluye_insertar BEFORE INSERT OR UPDATE ON incluye
    FOR EACH ROW EXECUTE FUNCTION fn_t_incluye_insertar();

-- RR-33 al cambiar la ruta de una experiencia: sus hitos incluidos deben seguir
-- formando parte de la nueva ruta.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_experiencia_ruta_modificar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre) THEN
        RETURN NEW;
    END IF;
    IF EXISTS (SELECT 1 FROM incluye i
                WHERE i.exp_titulo = NEW.titulo AND i.exp_fecha_activacion = NEW.fecha_activacion
                  AND NOT EXISTS (SELECT 1 FROM incluye_hito ih
                                   WHERE ih.ruta_estado = NEW.ruta_estado AND ih.ruta_municipio = NEW.ruta_municipio
                                     AND ih.ruta_nombre = NEW.ruta_nombre
                                     AND ih.hito_estado = i.hito_estado AND ih.hito_municipio = i.hito_municipio
                                     AND ih.hito_parroquia = i.hito_parroquia AND ih.hito_nombre = i.hito_nombre)) THEN
        RAISE EXCEPTION 'RR-33: los hitos de la experiencia % deben formar parte de la nueva ruta %', NEW.titulo, NEW.ruta_nombre;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_experiencia_ruta_modificar BEFORE UPDATE OF ruta_estado, ruta_municipio, ruta_nombre ON experiencia
    FOR EACH ROW EXECUTE FUNCTION fn_t_experiencia_ruta_modificar();

-- RR-35: la credencial se canjea una única vez; una canjeada no cambia de estado.
-- RR-36 y RR-37: la hora del canje está dentro del horario de visita del hito
-- (según el día; los hitos de libre acceso admiten canje a cualquier hora) o del
-- horario de atención del comercio.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_credencial_canje() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'UPDATE' AND OLD.estado = 'canjeado' AND NEW.estado <> 'canjeado' THEN   -- excepción: TG_OP porque la función atiende INSERT y UPDATE
        RAISE EXCEPTION 'RR-35: la credencial % ya fue canjeada y no puede cambiar de estado', OLD.codigo_verificacion;
    END IF;
    IF NEW.fecha_hora_canje IS NOT NULL AND NEW.hito_nombre IS NOT NULL
       AND NOT (TG_OP = 'UPDATE' AND fn_hito_renombrado(OLD.hito_estado, OLD.hito_municipio, OLD.hito_parroquia, OLD.hito_nombre))
       AND NOT EXISTS (SELECT 1 FROM hito
                        WHERE nombre_estado = NEW.hito_estado AND nombre_municipio = NEW.hito_municipio
                          AND nombre_parroquia = NEW.hito_parroquia AND nombre = NEW.hito_nombre
                          AND libre_acceso = TRUE)
       AND NOT EXISTS (SELECT 1 FROM horario_visita
                        WHERE hito_estado = NEW.hito_estado AND hito_municipio = NEW.hito_municipio
                          AND hito_parroquia = NEW.hito_parroquia AND hito_nombre = NEW.hito_nombre
                          AND dia_semana = fn_dia_semana(NEW.fecha_hora_canje)
                          AND CAST(NEW.fecha_hora_canje AS TIME) BETWEEN hora_apertura AND hora_cierre) THEN   -- excepción: CAST a TIME para comparar la hora
        RAISE EXCEPTION 'RR-36: el canje (%) está fuera del horario de visita del hito', NEW.fecha_hora_canje;
    END IF;
    IF NEW.fecha_hora_canje IS NOT NULL AND NEW.nombre_servicio IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM comercio
                        WHERE rif = NEW.rif_comercio
                          AND CAST(NEW.fecha_hora_canje AS TIME) BETWEEN hora_apertura AND hora_cierre) THEN   -- excepción: CAST a TIME para comparar la hora
        RAISE EXCEPTION 'RR-37: el canje (%) está fuera del horario de atención del comercio', NEW.fecha_hora_canje;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_credencial_canje BEFORE INSERT OR UPDATE ON credencial
    FOR EACH ROW EXECUTE FUNCTION fn_t_credencial_canje();

-- Servicios del comercio.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_registrar_servicio(p_rif VARCHAR, p_nombre VARCHAR, p_tipologia VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO servicio (rif_comercio, nombre, tipologia) VALUES (p_rif, p_nombre, p_tipologia);
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_modificar_servicio(p_rif VARCHAR, p_nombre_viejo VARCHAR, p_nombre VARCHAR, p_tipologia VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE servicio SET nombre = p_nombre, tipologia = p_tipologia WHERE rif_comercio = p_rif AND nombre = p_nombre_viejo;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_eliminar_servicio(p_rif VARCHAR, p_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM servicio WHERE rif_comercio = p_rif AND nombre = p_nombre;
END $$;

-- Revisa que quien modifica la experiencia sea su comercio o su guía.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_exigir_dueno_experiencia(p_rol VARCHAR, p_clave1 VARCHAR, p_clave2 VARCHAR,
                                                        p_titulo VARCHAR, p_fecha DATE)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM experiencia
                    WHERE titulo = p_titulo AND fecha_activacion = p_fecha
                      AND ((p_rol = 'comercio' AND rif_comercio = p_clave1)
                        OR (p_rol = 'guia' AND guia_registro = p_clave1 AND guia_licencia = p_clave2))) THEN
        RAISE EXCEPTION 'Solo el comercio o el guía de la experiencia % pueden modificarla', p_titulo;
    END IF;
END $$;

-- RR-32: la experiencia se crea con su primer hito o su primer servicio (uno de
-- los dos). Quien la publica queda como su comercio o su guía.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_crear_experiencia(p_rol VARCHAR, p_clave1 VARCHAR, p_clave2 VARCHAR,
                                                 p_titulo VARCHAR, p_fecha_activacion DATE, p_descripcion TEXT,
                                                 p_precio NUMERIC, p_cupo INTEGER, p_descuento NUMERIC,
                                                 p_fecha_vencimiento DATE, p_codigo_promocional VARCHAR,
                                                 p_rif_comercio VARCHAR, p_guia_registro VARCHAR, p_guia_licencia VARCHAR,
                                                 p_ruta_estado VARCHAR, p_ruta_municipio VARCHAR, p_ruta_nombre VARCHAR,
                                                 p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                 p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR,
                                                 p_servicio_rif VARCHAR, p_servicio_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_rif          experiencia.rif_comercio%TYPE;
    v_guia_reg     experiencia.guia_registro%TYPE;
    v_guia_lic     experiencia.guia_licencia%TYPE;
BEGIN
    v_rif := p_rif_comercio;
    v_guia_reg := p_guia_registro;
    v_guia_lic := p_guia_licencia;
    IF p_rol = 'comercio' THEN
        v_rif := p_clave1;
    ELSIF p_rol = 'guia' THEN
        v_guia_reg := p_clave1;
        v_guia_lic := p_clave2;
    END IF;
    IF (p_hito_nombre IS NULL AND p_servicio_nombre IS NULL)
       OR (p_hito_nombre IS NOT NULL AND p_servicio_nombre IS NOT NULL) THEN
        RAISE EXCEPTION 'RR-32: la experiencia se crea con un hito o con un servicio (uno de los dos)';
    END IF;
    INSERT INTO experiencia (titulo, fecha_activacion, descripcion, precio_total, cupo_maximo, porcentaje_descuento,
                             fecha_vencimiento, codigo_promocional, rif_comercio, guia_registro, guia_licencia,
                             ruta_estado, ruta_municipio, ruta_nombre)
    VALUES (p_titulo, p_fecha_activacion, p_descripcion, p_precio, p_cupo, p_descuento,
            p_fecha_vencimiento, p_codigo_promocional, v_rif, v_guia_reg, v_guia_lic,
            p_ruta_estado, p_ruta_municipio, p_ruta_nombre);
    IF p_hito_nombre IS NOT NULL THEN
        INSERT INTO incluye (exp_titulo, exp_fecha_activacion, hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        VALUES (p_titulo, p_fecha_activacion, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre);
    ELSE
        INSERT INTO integra (exp_titulo, exp_fecha_activacion, rif_comercio, nombre_servicio)
        VALUES (p_titulo, p_fecha_activacion, p_servicio_rif, p_servicio_nombre);
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_crear_experiencia falló: %', SQLERRM;
        RAISE;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_agregar_hito_experiencia(p_rol VARCHAR, p_clave1 VARCHAR, p_clave2 VARCHAR,
                                                        p_titulo VARCHAR, p_fecha DATE, p_hito_estado VARCHAR,
                                                        p_hito_municipio VARCHAR, p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_dueno_experiencia(p_rol, p_clave1, p_clave2, p_titulo, p_fecha);
    INSERT INTO incluye (exp_titulo, exp_fecha_activacion, hito_estado, hito_municipio, hito_parroquia, hito_nombre)
    VALUES (p_titulo, p_fecha, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre);
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_agregar_servicio_experiencia(p_rol VARCHAR, p_clave1 VARCHAR, p_clave2 VARCHAR,
                                                            p_titulo VARCHAR, p_fecha DATE, p_rif VARCHAR, p_servicio VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_dueno_experiencia(p_rol, p_clave1, p_clave2, p_titulo, p_fecha);
    INSERT INTO integra (exp_titulo, exp_fecha_activacion, rif_comercio, nombre_servicio)
    VALUES (p_titulo, p_fecha, p_rif, p_servicio);
END $$;

-- Emite una credencial con el código CRD-AAAA-nnnn (año de la visita y número
-- consecutivo de ese año). RR-34, RR-38 y RR-36/37 los revisan los CHECK y el trigger.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_emitir_credencial(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                 p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                 p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR,
                                                 p_rif VARCHAR, p_servicio VARCHAR, p_fecha_hora_visita TIMESTAMP,
                                                 p_beneficiarios SMALLINT, p_monto NUMERIC, p_id_validador INTEGER)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_anio    INTEGER;
    v_prefijo credencial.codigo_verificacion%TYPE;
    v_numero  INTEGER;
BEGIN
    v_anio := EXTRACT(YEAR FROM p_fecha_hora_visita);   -- excepción: EXTRACT para el año del código CRD-AAAA-nnnn
    v_prefijo := 'CRD-' || v_anio || '-';
    SELECT COUNT(*) + 1 INTO v_numero FROM credencial WHERE codigo_verificacion LIKE v_prefijo || '%';
    -- Si el número ya se usó (alguna credencial se borró), se prueba con el siguiente.
    WHILE EXISTS (SELECT 1 FROM credencial WHERE codigo_verificacion = v_prefijo || fn_cuatro_cifras(v_numero)) LOOP
        v_numero := v_numero + 1;
    END LOOP;
    INSERT INTO credencial (codigo_verificacion, fecha_hora_visita, monto_abonado, cantidad_beneficiarios, estado,
                            tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia,
                            hito_nombre, rif_comercio, nombre_servicio, id_validador)
    VALUES (v_prefijo || fn_cuatro_cifras(v_numero), p_fecha_hora_visita, p_monto, p_beneficiarios, 'emitido',
            p_tipo_doc, p_num_doc, p_hito_estado, p_hito_municipio, p_hito_parroquia,
            p_hito_nombre, p_rif, p_servicio, p_id_validador);
END $$;

-- Reserva de una experiencia: emite la credencial del primer hito (o del primer
-- servicio) de la experiencia, con monto = precio × (1 − descuento / 100) ×
-- beneficiarios. Valida el comercio de la experiencia o, si no valida, su guía.
-- El grupo no supera el cupo máximo y la visita cae dentro de la vigencia.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_emitir_credencial_experiencia(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                             p_titulo VARCHAR, p_fecha_activacion DATE,
                                                             p_fecha_visita DATE, p_beneficiarios SMALLINT)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_exp       experiencia%ROWTYPE;
    v_validador credencial.id_validador%TYPE;
    v_descuento experiencia.porcentaje_descuento%TYPE;
    v_monto     credencial.monto_abonado%TYPE;
    r           RECORD;
BEGIN
    SELECT * INTO v_exp FROM experiencia WHERE titulo = p_titulo AND fecha_activacion = p_fecha_activacion;
    IF v_exp.titulo IS NULL THEN
        RAISE EXCEPTION 'La experiencia % no existe', p_titulo;
    ELSIF p_beneficiarios > v_exp.cupo_maximo THEN
        RAISE EXCEPTION 'La experiencia % admite un máximo de % participantes por grupo', p_titulo, v_exp.cupo_maximo;
    ELSIF p_fecha_visita < v_exp.fecha_activacion OR p_fecha_visita > v_exp.fecha_vencimiento THEN
        RAISE EXCEPTION 'La visita (%) está fuera de la vigencia de la experiencia %', p_fecha_visita, p_titulo;
    END IF;
    SELECT id_validador INTO v_validador FROM comercio WHERE rif = v_exp.rif_comercio;
    IF v_validador IS NULL THEN
        SELECT id_validador INTO v_validador FROM guia
         WHERE num_registro_turistico = v_exp.guia_registro AND codigo_licencia = v_exp.guia_licencia;
    END IF;
    v_descuento := v_exp.porcentaje_descuento;
    IF v_descuento IS NULL THEN v_descuento := 0; END IF;
    v_monto := v_exp.precio_total * (1 - v_descuento / 100) * p_beneficiarios;
    FOR r IN (SELECT hito_estado, hito_municipio, hito_parroquia, hito_nombre FROM incluye
               WHERE exp_titulo = p_titulo AND exp_fecha_activacion = p_fecha_activacion
               ORDER BY hito_nombre) LOOP
        CALL sp_emitir_credencial(p_tipo_doc, p_num_doc, r.hito_estado, r.hito_municipio, r.hito_parroquia,
                                  r.hito_nombre, NULL, NULL, p_fecha_visita + TIME '10:00', p_beneficiarios,
                                  v_monto, v_validador);
        RETURN;
    END LOOP;
    FOR r IN (SELECT rif_comercio, nombre_servicio FROM integra
               WHERE exp_titulo = p_titulo AND exp_fecha_activacion = p_fecha_activacion
               ORDER BY nombre_servicio) LOOP
        CALL sp_emitir_credencial(p_tipo_doc, p_num_doc, NULL, NULL, NULL, NULL, r.rif_comercio, r.nombre_servicio,
                                  p_fecha_visita + TIME '10:00', p_beneficiarios, v_monto, v_validador);
        RETURN;
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_emitir_credencial_experiencia falló: %', SQLERRM;
        RAISE;
END $$;

-- Solo el titular cancela su credencial, y solo si está emitida.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_cancelar_credencial(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_codigo VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_estado credencial.estado%TYPE;
BEGIN
    SELECT estado INTO v_estado FROM credencial
     WHERE codigo_verificacion = p_codigo AND tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc;
    IF v_estado IS NULL THEN
        RAISE EXCEPTION 'La credencial % no existe o no es tuya', p_codigo;
    ELSIF v_estado <> 'emitido' THEN
        RAISE EXCEPTION 'Solo se cancela una credencial emitida (la credencial % está %)', p_codigo, v_estado;
    END IF;
    UPDATE credencial SET estado = 'cancelado' WHERE codigo_verificacion = p_codigo;
END $$;

-- C07: la credencial es canjeable si está emitida y la visita es hoy (RR-36:
-- el canje ocurre el día programado).
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_validar_credencial(p_codigo VARCHAR)
RETURNS BOOLEAN LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    RETURN EXISTS (SELECT 1 FROM credencial
                    WHERE codigo_verificacion = p_codigo AND estado = 'emitido'
                      AND CAST(fecha_hora_visita AS DATE) = CURRENT_DATE);   -- excepción: CAST y CURRENT_DATE para comparar con hoy
END $$;

-- Canje de la credencial por su validador (RR-35, RR-36 y RR-37).
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_canjear_credencial(p_id_validador INTEGER, p_codigo VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_cred credencial%ROWTYPE;
BEGIN
    SELECT * INTO v_cred FROM credencial WHERE codigo_verificacion = p_codigo;
    IF v_cred.codigo_verificacion IS NULL THEN
        RAISE EXCEPTION 'La credencial % no existe', p_codigo;
    ELSIF v_cred.id_validador <> p_id_validador THEN
        RAISE EXCEPTION 'La credencial % la valida otro aliado', p_codigo;
    ELSIF v_cred.estado <> 'emitido' THEN
        RAISE EXCEPTION 'La credencial % no se puede canjear: está %', p_codigo, v_cred.estado;
    ELSIF v_cred.fecha_hora_visita IS NULL
       OR CAST(v_cred.fecha_hora_visita AS DATE) <> CURRENT_DATE THEN   -- excepción: CAST y CURRENT_DATE para comparar con hoy
        RAISE EXCEPTION 'La credencial % solo se canjea el día de su visita (%)', p_codigo, v_cred.fecha_hora_visita;
    END IF;
    UPDATE credencial SET estado = 'canjeado', fecha_hora_canje = CURRENT_TIMESTAMP   -- excepción: CURRENT_TIMESTAMP como hora del canje
     WHERE codigo_verificacion = p_codigo;
END $$;

-- Marca como vencidas las credenciales emitidas cuya visita ya pasó (cursor
-- explícito con FOR UPDATE y WHERE CURRENT OF).
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_vencer_credenciales_expiradas(p_fecha_corte DATE, OUT p_vencidas INTEGER)
LANGUAGE plpgsql AS $$
DECLARE
    c_credenciales CURSOR FOR
        SELECT codigo_verificacion FROM credencial
         WHERE estado = 'emitido' AND CAST(fecha_hora_visita AS DATE) < p_fecha_corte   -- excepción: CAST a DATE para comparar días
           FOR UPDATE;
    v_codigo credencial.codigo_verificacion%TYPE;
BEGIN
    p_vencidas := 0;
    OPEN c_credenciales;
    LOOP
        FETCH c_credenciales INTO v_codigo;
        EXIT WHEN NOT FOUND;
        UPDATE credencial SET estado = 'vencido' WHERE CURRENT OF c_credenciales;
        p_vencidas := p_vencidas + 1;
    END LOOP;
    CLOSE c_credenciales;
    RAISE NOTICE 'Credenciales vencidas: %', p_vencidas;
END $$;

-- =============================================================================
-- 7. INCIDENCIAS · Autor: Mauricio
-- =============================================================================
-- RR-42: la incidencia de un visitante o guía está preliminar si y solo si
-- ninguna institución la verificó.
-- RR-44: una incidencia solo está activa hasta su fecha estimada de resolución
-- o, si tiene prórroga, hasta la fecha de la prórroga. Se revisa al activarla y
-- al cambiar sus fechas.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_t_incidencia_estado() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_limite   incidencia.fecha_estimada_resolucion%TYPE;
    v_anterior incidencia.fecha_estimada_resolucion%TYPE;
BEGIN
    IF (EXISTS (SELECT 1 FROM visitante WHERE id_generador = NEW.id_generador)
        OR EXISTS (SELECT 1 FROM guia WHERE id_generador = NEW.id_generador))
       AND ((NEW.estado = 'preliminar' AND NEW.rif_verifica IS NOT NULL)
         OR (NEW.estado <> 'preliminar' AND NEW.rif_verifica IS NULL)) THEN
        RAISE EXCEPTION 'RR-42: la incidencia de un visitante o guía es preliminar si y solo si no la verificó una institución';
    END IF;
    IF NEW.estado = 'activo' THEN
        v_limite := NEW.fecha_prorroga;
        IF v_limite IS NULL THEN
            v_limite := NEW.fecha_estimada_resolucion;
        END IF;
        v_anterior := OLD.fecha_prorroga;
        IF v_anterior IS NULL THEN
            v_anterior := OLD.fecha_estimada_resolucion;
        END IF;
        IF OLD.estado = 'activo' AND v_limite = v_anterior THEN
            RETURN NEW;
        END IF;
        IF v_limite IS NULL THEN
            RAISE EXCEPTION 'RR-44: la incidencia % no puede estar activa sin fecha estimada de resolución',
                NEW.numero_reporte;
        ELSIF v_limite < CURRENT_DATE THEN   -- excepción: CURRENT_DATE para comparar con hoy
            RAISE EXCEPTION 'RR-44: la incidencia % no puede estar activa: pasó su fecha de resolución sin prórroga vigente',
                NEW.numero_reporte;
        END IF;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_incidencia_estado BEFORE INSERT OR UPDATE ON incidencia
    FOR EACH ROW EXECUTE FUNCTION fn_t_incidencia_estado();

-- Reporta una incidencia por rol: cada rol solo tiene EXECUTE sobre su variante
-- (así un visitante o guía no puede invocar la variante de institución y saltarse
-- RR-42). Revisa antes las fechas (RR-41) y el tramo (RR-52) para dar la causa
-- exacta. sp_reportar_incidencia (SECURITY INVOKER) despacha según p_rol.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_reportar_incidencia_visitante(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                             p_fecha_deteccion TIMESTAMP, p_fecha_estimada DATE,
                                                             p_narrativa TEXT, p_severidad VARCHAR,
                                                             p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                             p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR,
                                                             p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR,
                                                             p_inicio_latitud NUMERIC, p_inicio_longitud NUMERIC,
                                                             p_fin_latitud NUMERIC, p_fin_longitud NUMERIC)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_generador incidencia.id_generador%TYPE;
    v_numero    incidencia.numero_reporte%TYPE;
BEGIN
    SELECT id_generador INTO v_generador FROM visitante
     WHERE tipo_documento = p_tipo_doc AND numero_documento = p_num_doc;
    IF v_generador IS NULL THEN
        RAISE EXCEPTION 'RR-28: quien reporta la incidencia debe ser un generador de alertas';
    END IF;
    IF p_fecha_estimada < CAST(p_fecha_deteccion AS DATE) THEN   -- excepción: CAST a DATE para comparar días
        RAISE EXCEPTION 'RR-41: La fecha estimada de resolución no puede ser anterior a la fecha de detección';
    END IF;
    IF p_inicio_latitud = p_fin_latitud AND p_inicio_longitud = p_fin_longitud THEN
        RAISE EXCEPTION 'RR-52: El inicio y el fin del tramo deben ser distintos';
    END IF;
    SELECT MAX(numero_reporte) INTO v_numero FROM incidencia;
    IF v_numero IS NULL THEN v_numero := 0; END IF;
    INSERT INTO incidencia (numero_reporte, fecha_hora_deteccion, fecha_estimada_resolucion, narrativa, estado,
                            severidad, id_generador, hito_estado, hito_municipio, hito_parroquia, hito_nombre,
                            via_estado, via_municipio, via_nombre, tramo_inicio_latitud, tramo_inicio_longitud,
                            tramo_fin_latitud, tramo_fin_longitud, rif_verifica)
    VALUES (v_numero + 1, p_fecha_deteccion, p_fecha_estimada, p_narrativa, 'preliminar',
            p_severidad, v_generador, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre,
            p_via_estado, p_via_municipio, p_via_nombre, p_inicio_latitud, p_inicio_longitud,
            p_fin_latitud, p_fin_longitud, NULL);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_reportar_incidencia_visitante falló: %', SQLERRM;
        RAISE;
END $$;

-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_reportar_incidencia_guia(p_registro VARCHAR, p_licencia VARCHAR,
                                                        p_fecha_deteccion TIMESTAMP, p_fecha_estimada DATE,
                                                        p_narrativa TEXT, p_severidad VARCHAR,
                                                        p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                        p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR,
                                                        p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR,
                                                        p_inicio_latitud NUMERIC, p_inicio_longitud NUMERIC,
                                                        p_fin_latitud NUMERIC, p_fin_longitud NUMERIC)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_generador incidencia.id_generador%TYPE;
    v_numero    incidencia.numero_reporte%TYPE;
BEGIN
    SELECT id_generador INTO v_generador FROM guia
     WHERE num_registro_turistico = p_registro AND codigo_licencia = p_licencia;
    IF v_generador IS NULL THEN
        RAISE EXCEPTION 'RR-28: quien reporta la incidencia debe ser un generador de alertas';
    END IF;
    IF p_fecha_estimada < CAST(p_fecha_deteccion AS DATE) THEN   -- excepción: CAST a DATE para comparar días
        RAISE EXCEPTION 'RR-41: La fecha estimada de resolución no puede ser anterior a la fecha de detección';
    END IF;
    IF p_inicio_latitud = p_fin_latitud AND p_inicio_longitud = p_fin_longitud THEN
        RAISE EXCEPTION 'RR-52: El inicio y el fin del tramo deben ser distintos';
    END IF;
    SELECT MAX(numero_reporte) INTO v_numero FROM incidencia;
    IF v_numero IS NULL THEN v_numero := 0; END IF;
    INSERT INTO incidencia (numero_reporte, fecha_hora_deteccion, fecha_estimada_resolucion, narrativa, estado,
                            severidad, id_generador, hito_estado, hito_municipio, hito_parroquia, hito_nombre,
                            via_estado, via_municipio, via_nombre, tramo_inicio_latitud, tramo_inicio_longitud,
                            tramo_fin_latitud, tramo_fin_longitud, rif_verifica)
    VALUES (v_numero + 1, p_fecha_deteccion, p_fecha_estimada, p_narrativa, 'preliminar',
            p_severidad, v_generador, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre,
            p_via_estado, p_via_municipio, p_via_nombre, p_inicio_latitud, p_inicio_longitud,
            p_fin_latitud, p_fin_longitud, NULL);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_reportar_incidencia_guia falló: %', SQLERRM;
        RAISE;
END $$;

-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_reportar_incidencia_ente(p_rif VARCHAR,
                                                        p_fecha_deteccion TIMESTAMP, p_fecha_estimada DATE,
                                                        p_narrativa TEXT, p_severidad VARCHAR,
                                                        p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                        p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR,
                                                        p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR,
                                                        p_inicio_latitud NUMERIC, p_inicio_longitud NUMERIC,
                                                        p_fin_latitud NUMERIC, p_fin_longitud NUMERIC)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_generador incidencia.id_generador%TYPE;
    v_numero    incidencia.numero_reporte%TYPE;
BEGIN
    SELECT id_generador INTO v_generador FROM institucion WHERE rif_institucional = p_rif;
    IF v_generador IS NULL THEN
        RAISE EXCEPTION 'RR-28: quien reporta la incidencia debe ser un generador de alertas';
    END IF;
    IF p_fecha_estimada < CAST(p_fecha_deteccion AS DATE) THEN   -- excepción: CAST a DATE para comparar días
        RAISE EXCEPTION 'RR-41: La fecha estimada de resolución no puede ser anterior a la fecha de detección';
    END IF;
    IF p_inicio_latitud = p_fin_latitud AND p_inicio_longitud = p_fin_longitud THEN
        RAISE EXCEPTION 'RR-52: El inicio y el fin del tramo deben ser distintos';
    END IF;
    SELECT MAX(numero_reporte) INTO v_numero FROM incidencia;
    IF v_numero IS NULL THEN v_numero := 0; END IF;
    INSERT INTO incidencia (numero_reporte, fecha_hora_deteccion, fecha_estimada_resolucion, narrativa, estado,
                            severidad, id_generador, hito_estado, hito_municipio, hito_parroquia, hito_nombre,
                            via_estado, via_municipio, via_nombre, tramo_inicio_latitud, tramo_inicio_longitud,
                            tramo_fin_latitud, tramo_fin_longitud, rif_verifica)
    VALUES (v_numero + 1, p_fecha_deteccion, p_fecha_estimada, p_narrativa, 'activo',
            p_severidad, v_generador, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre,
            p_via_estado, p_via_municipio, p_via_nombre, p_inicio_latitud, p_inicio_longitud,
            p_fin_latitud, p_fin_longitud, p_rif);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_reportar_incidencia_ente falló: %', SQLERRM;
        RAISE;
END $$;

-- Despachador SECURITY INVOKER: conserva la firma usada por la aplicación y las
-- pruebas, pero aplica los permisos del rol invocador sobre cada variante.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_reportar_incidencia(p_rol VARCHAR, p_clave1 VARCHAR, p_clave2 VARCHAR,
                                                   p_fecha_deteccion TIMESTAMP, p_fecha_estimada DATE,
                                                   p_narrativa TEXT, p_severidad VARCHAR,
                                                   p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                   p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR,
                                                   p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR,
                                                   p_inicio_latitud NUMERIC, p_inicio_longitud NUMERIC,
                                                   p_fin_latitud NUMERIC, p_fin_longitud NUMERIC)
LANGUAGE plpgsql SET search_path = public AS $$
BEGIN
    IF p_rol = 'visitante' THEN
        CALL sp_reportar_incidencia_visitante(p_clave1, p_clave2, p_fecha_deteccion, p_fecha_estimada, p_narrativa,
                                              p_severidad, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre,
                                              p_via_estado, p_via_municipio, p_via_nombre, p_inicio_latitud, p_inicio_longitud,
                                              p_fin_latitud, p_fin_longitud);
    ELSIF p_rol = 'guia' THEN
        CALL sp_reportar_incidencia_guia(p_clave1, p_clave2, p_fecha_deteccion, p_fecha_estimada, p_narrativa,
                                         p_severidad, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre,
                                         p_via_estado, p_via_municipio, p_via_nombre, p_inicio_latitud, p_inicio_longitud,
                                         p_fin_latitud, p_fin_longitud);
    ELSIF p_rol = 'ente' THEN
        CALL sp_reportar_incidencia_ente(p_clave1, p_fecha_deteccion, p_fecha_estimada, p_narrativa,
                                         p_severidad, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre,
                                         p_via_estado, p_via_municipio, p_via_nombre, p_inicio_latitud, p_inicio_longitud,
                                         p_fin_latitud, p_fin_longitud);
    ELSE
        RAISE EXCEPTION 'RR-28: quien reporta la incidencia debe ser un generador de alertas';
    END IF;
END $$;

-- Lee el estado de una incidencia y exige el estado esperado.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_exigir_estado_incidencia(p_numero INTEGER, p_esperado VARCHAR)
LANGUAGE plpgsql AS $$
DECLARE
    v_estado incidencia.estado%TYPE;
BEGIN
    SELECT estado INTO v_estado FROM incidencia WHERE numero_reporte = p_numero;
    IF v_estado IS NULL THEN
        RAISE EXCEPTION 'La incidencia % no existe', p_numero;
    ELSIF v_estado <> p_esperado THEN
        RAISE EXCEPTION 'La incidencia % está %; esta acción es solo para incidencias en estado %', p_numero, v_estado, p_esperado;
    END IF;
END $$;

-- La institución verifica una incidencia preliminar: pasa a activa (RR-42).
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_verificar_incidencia(p_rif VARCHAR, p_numero INTEGER, p_severidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_estado_incidencia(p_numero, 'preliminar');
    UPDATE incidencia SET estado = 'activo', rif_verifica = p_rif, severidad = p_severidad
     WHERE numero_reporte = p_numero;
END $$;

-- Descarta (borra) un reporte que todavía es preliminar.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_descartar_incidencia(p_numero INTEGER)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_estado_incidencia(p_numero, 'preliminar');
    DELETE FROM incidencia WHERE numero_reporte = p_numero;
END $$;

-- Prórroga de una incidencia activa (RR-41: posterior a la fecha estimada y con justificación).
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_prorrogar_incidencia(p_numero INTEGER, p_fecha_prorroga DATE,
                                                    p_justificacion TEXT, p_severidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_estado_incidencia(p_numero, 'activo');
    UPDATE incidencia SET fecha_prorroga = p_fecha_prorroga, justificacion = p_justificacion, severidad = p_severidad
     WHERE numero_reporte = p_numero;
END $$;

-- La autoridad responsable cierra una incidencia activa (RR-43).
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_resolver_incidencia(p_rif VARCHAR, p_numero INTEGER)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_estado_incidencia(p_numero, 'activo');
    UPDATE incidencia SET estado = 'resuelto', rif_cierra = p_rif WHERE numero_reporte = p_numero;
END $$;

-- =============================================================================
-- 8. EVALUACIONES · Autor: Luis
-- =============================================================================
-- RR-47: la evaluación de una ruta exige que el visitante la haya realizado
-- antes de emitirla; RR-48: la de un hito, que haya registrado su paso por él.
-- RR-49: verificacion_recorrido es derivado y lo calcula este trigger.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_evaluacion_respaldo() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_fecha evaluacion.fecha_emision%TYPE;
BEGIN
    v_fecha := NEW.fecha_emision;
    IF v_fecha IS NULL THEN
        v_fecha := CURRENT_DATE;   -- excepción: CURRENT_DATE si no se indica la fecha de emisión
    END IF;
    IF fn_hito_renombrado(OLD.hito_estado, OLD.hito_municipio, OLD.hito_parroquia, OLD.hito_nombre)
       OR fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre)
       OR fn_visitante_renombrado(OLD.tipo_doc_visitante, OLD.num_doc_visitante) THEN
        RETURN NEW;
    END IF;
    IF NEW.ruta_nombre IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM realiza_fecha_hora
                        WHERE tipo_doc_visitante = NEW.tipo_doc_visitante AND num_doc_visitante = NEW.num_doc_visitante
                          AND ruta_estado = NEW.ruta_estado AND ruta_municipio = NEW.ruta_municipio
                          AND ruta_nombre = NEW.ruta_nombre
                          AND CAST(fecha_hora AS DATE) <= v_fecha) THEN   -- excepción: CAST a DATE para comparar días
        RAISE EXCEPTION 'RR-47: el visitante no ha realizado la ruta % antes de evaluarla', NEW.ruta_nombre;
    END IF;
    IF NEW.hito_nombre IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM registra_fecha_hora
                        WHERE tipo_doc_visitante = NEW.tipo_doc_visitante AND num_doc_visitante = NEW.num_doc_visitante
                          AND hito_estado = NEW.hito_estado AND hito_municipio = NEW.hito_municipio
                          AND hito_parroquia = NEW.hito_parroquia AND hito_nombre = NEW.hito_nombre
                          AND CAST(fecha_hora AS DATE) <= v_fecha) THEN   -- excepción: CAST a DATE para comparar días
        RAISE EXCEPTION 'RR-48: el visitante no registró su paso por el hito % antes de evaluarlo', NEW.hito_nombre;
    END IF;
    NEW.verificacion_recorrido := TRUE;   -- RR-49
    RETURN NEW;
END $$;
CREATE TRIGGER trg_evaluacion_respaldo BEFORE INSERT OR UPDATE ON evaluacion
    FOR EACH ROW EXECUTE FUNCTION fn_t_evaluacion_respaldo();

-- RR-47 y RR-48 del otro lado: no se borra ni se cambia de fecha el recorrido (o
-- el paso) que respalda una evaluación ya emitida.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_realiza_fecha_hora_respaldo() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NOT fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre)
       AND NOT fn_visitante_renombrado(OLD.tipo_doc_visitante, OLD.num_doc_visitante)
       AND EXISTS (SELECT 1 FROM evaluacion e
                    WHERE e.tipo_doc_visitante = OLD.tipo_doc_visitante
                      AND e.num_doc_visitante = OLD.num_doc_visitante
                      AND e.ruta_estado = OLD.ruta_estado
                      AND e.ruta_municipio = OLD.ruta_municipio
                      AND e.ruta_nombre = OLD.ruta_nombre
                      AND NOT EXISTS (SELECT 1 FROM realiza_fecha_hora f
                                       WHERE f.tipo_doc_visitante = OLD.tipo_doc_visitante
                                         AND f.num_doc_visitante = OLD.num_doc_visitante
                                         AND f.ruta_estado = OLD.ruta_estado
                                         AND f.ruta_municipio = OLD.ruta_municipio
                                         AND f.ruta_nombre = OLD.ruta_nombre
                                         AND (e.fecha_emision IS NULL
                                              OR CAST(f.fecha_hora AS DATE) <= e.fecha_emision))) THEN   -- excepción: CAST a DATE para comparar días
        RAISE EXCEPTION 'RR-47: este recorrido respalda una evaluación de la ruta %', OLD.ruta_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_realiza_fecha_hora_respaldo AFTER DELETE OR UPDATE ON realiza_fecha_hora
    FOR EACH ROW EXECUTE FUNCTION fn_t_realiza_fecha_hora_respaldo();

-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_registra_fecha_hora_respaldo() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NOT fn_hito_renombrado(OLD.hito_estado, OLD.hito_municipio, OLD.hito_parroquia, OLD.hito_nombre)
       AND NOT fn_visitante_renombrado(OLD.tipo_doc_visitante, OLD.num_doc_visitante)
       AND EXISTS (SELECT 1 FROM evaluacion e
                    WHERE e.tipo_doc_visitante = OLD.tipo_doc_visitante
                      AND e.num_doc_visitante = OLD.num_doc_visitante
                      AND e.hito_estado = OLD.hito_estado
                      AND e.hito_municipio = OLD.hito_municipio
                      AND e.hito_parroquia = OLD.hito_parroquia
                      AND e.hito_nombre = OLD.hito_nombre
                      AND NOT EXISTS (SELECT 1 FROM registra_fecha_hora f
                                       WHERE f.tipo_doc_visitante = OLD.tipo_doc_visitante
                                         AND f.num_doc_visitante = OLD.num_doc_visitante
                                         AND f.hito_estado = OLD.hito_estado
                                         AND f.hito_municipio = OLD.hito_municipio
                                         AND f.hito_parroquia = OLD.hito_parroquia
                                         AND f.hito_nombre = OLD.hito_nombre
                                         AND (e.fecha_emision IS NULL
                                              OR CAST(f.fecha_hora AS DATE) <= e.fecha_emision))) THEN   -- excepción: CAST a DATE para comparar días
        RAISE EXCEPTION 'RR-48: este paso respalda una evaluación del hito %', OLD.hito_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_registra_fecha_hora_respaldo AFTER DELETE OR UPDATE ON registra_fecha_hora
    FOR EACH ROW EXECUTE FUNCTION fn_t_registra_fecha_hora_respaldo();

-- El visitante evalúa una ruta o un hito. Código RES-nnnn (consecutivo).
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_registrar_evaluacion(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                    p_calificacion SMALLINT, p_seguridad SMALLINT, p_opinion TEXT,
                                                    p_ruta_estado VARCHAR, p_ruta_municipio VARCHAR, p_ruta_nombre VARCHAR,
                                                    p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                    p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_numero INTEGER;
BEGIN
    IF p_calificacion IS NULL OR p_seguridad IS NULL THEN
        RAISE EXCEPTION 'RR-46: la evaluación necesita la calificación y el índice de seguridad, de 1 a 5';
    END IF;
    SELECT COUNT(*) + 1 INTO v_numero FROM evaluacion;
    -- Si el número ya se usó (alguna reseña se borró), se prueba con el siguiente.
    WHILE EXISTS (SELECT 1 FROM evaluacion WHERE codigo_resena = 'RES-' || fn_cuatro_cifras(v_numero)) LOOP
        v_numero := v_numero + 1;
    END LOOP;
    INSERT INTO evaluacion (codigo_resena, calificacion, indice_seguridad, fecha_emision, opinion,
                            tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre,
                            hito_estado, hito_municipio, hito_parroquia, hito_nombre)
    VALUES ('RES-' || fn_cuatro_cifras(v_numero), p_calificacion, p_seguridad, CURRENT_DATE, p_opinion,   -- excepción: CURRENT_DATE como fecha de emisión
            p_tipo_doc, p_num_doc, p_ruta_estado, p_ruta_municipio, p_ruta_nombre,
            p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_registrar_evaluacion falló: %', SQLERRM;
        RAISE;
END $$;

-- =============================================================================
-- 9. APOYO DE CONSULTAS Y REPORTES
--    Las funciones que leen tablas son SECURITY DEFINER: las llaman las vistas de
--    07 y 08, y quien consulta una vista no tiene permisos sobre las tablas.
-- =============================================================================

-- RF-VA-03: minutos de traslado para una distancia en km. Supuesto: velocidad
-- media de 30 km/h (2 minutos por km). Es el único lugar donde está ese valor.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_minutos_traslado(p_km NUMERIC)
RETURNS NUMERIC LANGUAGE plpgsql AS $$
DECLARE
    v_velocidad_kmh NUMERIC := 30;
BEGIN
    RETURN p_km * 60 / v_velocidad_kmh;
END $$;

-- RF-VA-06 y RF-REP-07: una parada está habilitada para transbordo si está activa
-- y tiene al menos una vía adyacente habilitada y sin incidencias vigentes (RR-14,
-- RR-15 y RR-44). v_parada_via se crea en 07_consultas.sql.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_parada_habilitada(p_codigo VARCHAR)
RETURNS BOOLEAN LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    RETURN EXISTS (SELECT 1 FROM parada p
                     JOIN v_parada_via v ON v.codigo_terminal = p.codigo_terminal
                    WHERE p.codigo_terminal = p_codigo AND p.estado_operativo = 'activa'
                      AND v.estado_habilitacion = 'habilitada' AND v.incidencias_vigentes = 0);
END $$;

-- Agrega un texto al final de una lista separada por punto y coma.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_agregar_a_lista(p_lista VARCHAR, p_texto VARCHAR)
RETURNS VARCHAR LANGUAGE plpgsql AS $$
BEGIN
    IF p_lista IS NULL THEN RETURN p_texto; END IF;
    RETURN p_lista || '; ' || p_texto;
END $$;

-- RF-REP-01 y RF-REP-02: categorías de un hito.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_categorias_hito(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR, p_hito VARCHAR)
RETURNS VARCHAR LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fila  RECORD;
    v_lista VARCHAR;
BEGIN
    FOR v_fila IN SELECT nombre_categoria AS texto FROM clasificado_en
                   WHERE hito_estado = p_estado AND hito_municipio = p_municipio
                     AND hito_parroquia = p_parroquia AND hito_nombre = p_hito
                   ORDER BY nombre_categoria LOOP
        v_lista := fn_agregar_a_lista(v_lista, v_fila.texto);
    END LOOP;
    RETURN v_lista;
END $$;

-- RF-REP-02: eventos del hito que no han terminado y que están afectados porque el
-- hito tiene una incidencia vigente o no está disponible.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_eventos_afectados(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR, p_hito VARCHAR)
RETURNS VARCHAR LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fila  RECORD;
    v_lista VARCHAR;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM hito
                    WHERE nombre_estado = p_estado AND nombre_municipio = p_municipio
                      AND nombre_parroquia = p_parroquia AND nombre = p_hito
                      AND estado_operativo <> 'disponible')
       AND NOT EXISTS (SELECT 1 FROM v_incidencia_vigente
                        WHERE hito_estado = p_estado AND hito_municipio = p_municipio
                          AND hito_parroquia = p_parroquia AND hito_nombre = p_hito) THEN
        RETURN NULL;
    END IF;
    FOR v_fila IN SELECT e.nombre AS texto
                    FROM programa p
                    JOIN evento e ON e.nombre = p.nombre_evento
                   WHERE p.hito_estado = p_estado AND p.hito_municipio = p_municipio
                     AND p.hito_parroquia = p_parroquia AND p.hito_nombre = p_hito
                     AND e.fecha_fin >= CURRENT_DATE   -- excepción: CURRENT_DATE para comparar con hoy
                   ORDER BY e.fecha_inicio, e.nombre LOOP
        v_lista := fn_agregar_a_lista(v_lista, v_fila.texto);
    END LOOP;
    RETURN v_lista;
END $$;

-- RF-REP-03: rutas que incluyen un hito.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_rutas_hito(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR, p_hito VARCHAR)
RETURNS VARCHAR LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fila  RECORD;
    v_lista VARCHAR;
BEGIN
    FOR v_fila IN SELECT ruta_nombre || ' (' || ruta_municipio || ', ' || ruta_estado || ')' AS texto
                    FROM incluye_hito
                   WHERE hito_estado = p_estado AND hito_municipio = p_municipio
                     AND hito_parroquia = p_parroquia AND hito_nombre = p_hito
                   ORDER BY ruta_nombre, ruta_estado, ruta_municipio LOOP
        v_lista := fn_agregar_a_lista(v_lista, v_fila.texto);
    END LOOP;
    RETURN v_lista;
END $$;

-- RF-REP-03: rutas de las experiencias que integran un servicio.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_rutas_servicio(p_rif VARCHAR, p_servicio VARCHAR)
RETURNS VARCHAR LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fila  RECORD;
    v_lista VARCHAR;
BEGIN
    FOR v_fila IN SELECT DISTINCT e.ruta_nombre || ' (' || e.ruta_municipio || ', ' || e.ruta_estado || ')' AS texto
                    FROM integra i
                    JOIN experiencia e ON e.titulo = i.exp_titulo AND e.fecha_activacion = i.exp_fecha_activacion
                   WHERE i.rif_comercio = p_rif AND i.nombre_servicio = p_servicio
                   ORDER BY texto LOOP
        v_lista := fn_agregar_a_lista(v_lista, v_fila.texto);
    END LOOP;
    RETURN v_lista;
END $$;

-- RF-REP-06: hitos incluidos en una experiencia.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_hitos_experiencia(p_titulo VARCHAR, p_activacion DATE)
RETURNS VARCHAR LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fila  RECORD;
    v_lista VARCHAR;
BEGIN
    FOR v_fila IN SELECT hito_nombre AS texto FROM incluye
                   WHERE exp_titulo = p_titulo AND exp_fecha_activacion = p_activacion
                   ORDER BY hito_nombre LOOP
        v_lista := fn_agregar_a_lista(v_lista, v_fila.texto);
    END LOOP;
    RETURN v_lista;
END $$;

-- RF-REP-06: servicios integrados en una experiencia.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_servicios_experiencia(p_titulo VARCHAR, p_activacion DATE)
RETURNS VARCHAR LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fila  RECORD;
    v_lista VARCHAR;
BEGIN
    FOR v_fila IN SELECT nombre_servicio AS texto FROM integra
                   WHERE exp_titulo = p_titulo AND exp_fecha_activacion = p_activacion
                   ORDER BY nombre_servicio LOOP
        v_lista := fn_agregar_a_lista(v_lista, v_fila.texto);
    END LOOP;
    RETURN v_lista;
END $$;

-- RF-REP-06: vigencia de una experiencia en la fecha de hoy.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_vigencia(p_activacion DATE, p_vencimiento DATE)
RETURNS VARCHAR LANGUAGE plpgsql AS $$
BEGIN
    IF p_activacion > CURRENT_DATE THEN RETURN 'por activar';   -- excepción: CURRENT_DATE para comparar con hoy
    ELSIF p_vencimiento < CURRENT_DATE THEN RETURN 'vencida';   -- excepción: CURRENT_DATE para comparar con hoy
    END IF;
    RETURN 'vigente';
END $$;

-- RF-REP-04: días que lleva abierta una incidencia, desde la detección hasta hoy.
-- Las resueltas devuelven NULL: el modelo no guarda la fecha de cierre.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_dias_abiertos(p_deteccion TIMESTAMP, p_estado VARCHAR)
RETURNS INTEGER LANGUAGE plpgsql AS $$
BEGIN
    IF p_estado = 'resuelto' THEN RETURN NULL; END IF;
    RETURN CURRENT_DATE - CAST(p_deteccion AS DATE);   -- excepción: CURRENT_DATE y CAST a DATE para restar días
END $$;

-- RF-REP-01: día de la semana con más visitas de un hito o de una ruta entre dos
-- fechas (NULL = sin límite). Si hay empate, los devuelve todos. vr01_afluencia se
-- crea en 08_reportes.sql.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_dia_mayor_afluencia(p_tipo VARCHAR, p_estado VARCHAR, p_municipio VARCHAR,
    p_parroquia VARCHAR, p_nombre VARCHAR, p_desde DATE, p_hasta DATE)
RETURNS VARCHAR LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fila  RECORD;
    v_mayor INTEGER := 0;
    v_lista VARCHAR;
BEGIN
    FOR v_fila IN SELECT dia_semana, COUNT(*) AS visitas
                    FROM vr01_afluencia
                   WHERE tipo = p_tipo AND estado = p_estado AND municipio = p_municipio AND nombre = p_nombre
                     AND (parroquia = p_parroquia OR p_parroquia IS NULL)
                     AND (fecha >= p_desde OR p_desde IS NULL) AND (fecha <= p_hasta OR p_hasta IS NULL)
                   GROUP BY dia_semana
                   ORDER BY visitas DESC, dia_semana LOOP
        IF v_fila.visitas >= v_mayor THEN
            v_mayor := v_fila.visitas;
            v_lista := fn_agregar_a_lista(v_lista, v_fila.dia_semana);
        END IF;
    END LOOP;
    RETURN v_lista;
END $$;
