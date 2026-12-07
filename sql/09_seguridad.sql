-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  09_seguridad.sql · Seguridad lógica (DCL): roles, cuentas y privilegios.
--  Autor: Mauricio
--
--  · Un rol por actor (administrador, institución, comercio, guía, visitante),
--    uno de solo lectura para los reportes y uno para la aplicación web.
--  · Los datos se leen por vistas (sin contraseñas) y se escriben por
--    procedimientos; solo el administrador y la institución escriben en tablas.
--  · La aplicación se conecta con u_app: lee vistas y ejecuta procedimientos, sin
--    ningún permiso sobre las tablas. Los procedimientos trabajan con los
--    permisos de su dueño (SECURITY DEFINER).
--  · Privilegios de sistema (conectarse, crear objetos) en la sección 3 y
--    privilegios sobre objetos en las siguientes. A PUBLIC (cualquier cuenta) no
--    le queda ninguno de los que PostgreSQL da por defecto sobre el esquema, la
--    conexión a la base y la ejecución de rutinas.
--  · Las contraseñas de este archivo son de desarrollo: se cambian con
--    ALTER USER <cuenta> WITH PASSWORD '...' y no se usan en producción.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Limpieza para poder ejecutar el script varias veces
-- -----------------------------------------------------------------------------
-- Un rol con privilegios otorgados no se puede borrar: primero se le quitan.
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT rolname FROM pg_roles
               WHERE rolname IN ('rol_administrador', 'rol_institucion', 'rol_comercio', 'rol_guia',
                                 'rol_visitante', 'rol_reportes', 'rol_app')) LOOP
        EXECUTE format('REVOKE ALL ON ALL TABLES IN SCHEMA public FROM %I', r.rolname);     -- excepción: SQL dinámico, el rol puede no existir todavía
        EXECUTE format('REVOKE ALL ON ALL ROUTINES IN SCHEMA public FROM %I', r.rolname);   -- excepción: SQL dinámico, el rol puede no existir todavía
        EXECUTE format('REVOKE ALL ON SCHEMA public FROM %I', r.rolname);                   -- excepción: SQL dinámico, el rol puede no existir todavía
        EXECUTE format('REVOKE ALL ON DATABASE %I FROM %I', current_database(), r.rolname); -- excepción: SQL dinámico, el nombre de la base no es fijo
    END LOOP;
END $$;

DROP USER IF EXISTS u_administrador;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP USER IF EXISTS u_institucion;     -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP USER IF EXISTS u_comercio;        -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP USER IF EXISTS u_guia;            -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP USER IF EXISTS u_visitante;       -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP USER IF EXISTS u_reportes;        -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP USER IF EXISTS u_app;             -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP ROLE IF EXISTS rol_administrador; -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP ROLE IF EXISTS rol_institucion;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP ROLE IF EXISTS rol_comercio;      -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP ROLE IF EXISTS rol_guia;          -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP ROLE IF EXISTS rol_visitante;     -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP ROLE IF EXISTS rol_reportes;      -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP ROLE IF EXISTS rol_app;           -- excepción: IF EXISTS para poder ejecutar el script varias veces

-- -----------------------------------------------------------------------------
-- 2. Roles y cuentas
-- -----------------------------------------------------------------------------
CREATE ROLE rol_administrador;
CREATE ROLE rol_institucion;
CREATE ROLE rol_comercio;
CREATE ROLE rol_guia;
CREATE ROLE rol_visitante;
CREATE ROLE rol_reportes;
CREATE ROLE rol_app;

CREATE USER u_administrador WITH PASSWORD 'cambiar-en-env';
CREATE USER u_institucion   WITH PASSWORD 'cambiar-en-env';
CREATE USER u_comercio      WITH PASSWORD 'cambiar-en-env';
CREATE USER u_guia          WITH PASSWORD 'cambiar-en-env';
CREATE USER u_visitante     WITH PASSWORD 'cambiar-en-env';
CREATE USER u_reportes      WITH PASSWORD 'cambiar-en-env';
CREATE USER u_app           WITH PASSWORD 'cambiar-en-env';

GRANT rol_administrador TO u_administrador;
GRANT rol_institucion   TO u_institucion;
GRANT rol_comercio      TO u_comercio;
GRANT rol_guia          TO u_guia;
GRANT rol_visitante     TO u_visitante;
GRANT rol_reportes      TO u_reportes;
GRANT rol_app           TO u_app;

-- -----------------------------------------------------------------------------
-- 3. Privilegios de sistema
--      Oracle                                PostgreSQL
--      CREATE SESSION                        CONNECT sobre la base de datos
--      CREATE TABLE / VIEW / PROCEDURE       CREATE sobre el esquema
--      (no existe)                           USAGE sobre el esquema: ver sus objetos
--    Todos los roles se conectan y usan el esquema; solo el administrador crea.
-- -----------------------------------------------------------------------------
REVOKE ALL ON SCHEMA public FROM PUBLIC;   -- excepción: PUBLIC, PostgreSQL le da el uso del esquema por defecto
GRANT USAGE ON SCHEMA public               -- excepción: USAGE, sin él un rol no ve los objetos del esquema
   TO rol_administrador, rol_institucion, rol_comercio, rol_guia, rol_visitante, rol_reportes, rol_app;
GRANT CREATE ON SCHEMA public TO rol_administrador;

DO $$
BEGIN
    EXECUTE format('REVOKE CONNECT ON DATABASE %I FROM PUBLIC', current_database());   -- excepción: SQL dinámico, el nombre de la base no es fijo
    EXECUTE format('GRANT CONNECT ON DATABASE %I TO rol_administrador, rol_institucion, rol_comercio, rol_guia, rol_visitante, rol_reportes, rol_app', current_database());   -- excepción: SQL dinámico, el nombre de la base no es fijo
END $$;

-- PostgreSQL deja que cualquier cuenta ejecute las rutinas. Se le quita a PUBLIC,
-- en las que ya existen y en las que se creen después, para que solo valgan los
-- GRANT EXECUTE de este archivo. La segunda orden no lleva IN SCHEMA: con él no
-- tiene efecto, porque el permiso por defecto es de toda la base.
REVOKE EXECUTE ON ALL ROUTINES IN SCHEMA public FROM PUBLIC;             -- excepción: PUBLIC, EXECUTE abierto por defecto
ALTER DEFAULT PRIVILEGES REVOKE EXECUTE ON ROUTINES FROM PUBLIC;         -- excepción: PUBLIC, EXECUTE abierto por defecto

-- -----------------------------------------------------------------------------
-- 4. Administrador: todas las tablas y rutinas
-- -----------------------------------------------------------------------------
GRANT SELECT, INSERT, UPDATE, DELETE
   ON estado, municipio, parroquia, categoria, hito, horario_visita, clasificado_en, evento, programa,
      anclaje, anclaje_hipervinculo, modalidad, via, via_tridimensionalidad, permite, parada, adyacente_a,
      cercana_a, ruta, fija, dinamica, prefiere, categoriza, incluye_hito, incluye_parada, transcurrido,
      adscrito_a, realiza, realiza_fecha_hora, registra, registra_fecha_hora, idioma, generador, validador,
      visitante, visitante_accesibilidad, guia, guia_especialidad, domina, comercio, institucion, servicio,
      experiencia, incluye, integra, credencial, incidencia, evaluacion
   TO rol_administrador;

-- Al escribir en las tablas, sus triggers llaman a las funciones de apoyo. Incluye
-- sp_vencer_credenciales_expiradas, que solo ejecuta el administrador.
GRANT EXECUTE ON ALL ROUTINES IN SCHEMA public TO rol_administrador;   -- excepción: ON ALL, para no enumerar todas las rutinas

-- -----------------------------------------------------------------------------
-- 5. Lectura: vistas públicas para todos los actores y la aplicación
-- -----------------------------------------------------------------------------
GRANT SELECT
   ON va_territorio, va_categoria, va_modalidad, va_idioma, va_hito_evento, va_hito_parada,
      va_parada, va_via, va_via_modalidad, va_via_tridimensionalidad, va_ruta, va_ruta_hito, va_ruta_parada,
      va_ruta_via, va_ruta_modalidad, va_ruta_guia, va_guia, va_guia_idioma, va_guia_especialidad, va_comercio,
      va_servicio, va_experiencia, va_experiencia_hito, va_experiencia_servicio, va_incidencia, va_evaluacion,
      vc01_ficha_hito, vc01_horario_hito, vc02_rutas_categoria, vc03_servicios_recorrido, vc04_promedio_ruta,
      vc04_valoraciones_ruta, vc05_anclajes, vc06_paradas_ruta, vc07_experiencias_vigentes
   TO rol_administrador, rol_institucion, rol_comercio, rol_guia, rol_visitante, rol_app;

-- vc03, va_hito_parada y las consultas desde una posición calculan distancias y
-- tiempos con estas funciones, y PostgreSQL las ejecuta con los permisos de quien
-- consulta.
GRANT EXECUTE ON FUNCTION fn_distancia_km, fn_minutos_traslado
   TO rol_institucion, rol_comercio, rol_guia, rol_visitante, rol_app;

-- Reportes: la institución, el rol de reportes y la aplicación.
GRANT SELECT
   ON vr01_afluencia, vr02_conservacion_hitos, vr03_demanda_servicios, vr04_incidencias,
      vr05_desempeno_rutas, vr06_experiencias, vr07_disponibilidad_paradas
   TO rol_administrador, rol_institucion, rol_reportes, rol_app;

-- Funciones que usan las vistas y las consultas «Uso» de los reportes. La cuenta de
-- reportes lee además las paradas de cada ruta, que son un parámetro de vr07.
GRANT EXECUTE
   ON FUNCTION fn_dia_semana, fn_dia_mayor_afluencia, fn_categorias_hito, fn_eventos_afectados, fn_rutas_hito,
      fn_rutas_servicio, fn_dias_abiertos, fn_vigencia, fn_hitos_experiencia, fn_servicios_experiencia,
      fn_parada_habilitada
   TO rol_institucion, rol_reportes, rol_app;
GRANT SELECT ON va_ruta_parada TO rol_reportes;

-- Validación de credenciales: quienes las canjean y la aplicación.
GRANT SELECT ON vc07_credencial TO rol_administrador, rol_comercio, rol_guia, rol_app;
GRANT EXECUTE ON FUNCTION fn_validar_credencial TO rol_comercio, rol_guia, rol_app;

-- Vistas con datos propios de cada cuenta: solo la aplicación, que las filtra
-- con la sesión iniciada.
GRANT SELECT
   ON va_sesion, va_perfil_visitante, va_perfil_accesibilidad, va_perfil_comercio, va_perfil_institucion,
      va_mis_rutas, va_historial, va_credencial
   TO rol_app;

-- -----------------------------------------------------------------------------
-- 6. Institución: administra el patrimonio y la red de movilidad
-- -----------------------------------------------------------------------------
GRANT SELECT
   ON estado, municipio, parroquia, categoria, hito, horario_visita, clasificado_en, evento, programa,
      anclaje, anclaje_hipervinculo, modalidad, via, permite, parada, adyacente_a, cercana_a,
      transcurrido, incluye_parada
   TO rol_institucion;

GRANT INSERT, UPDATE, DELETE
   ON horario_visita, clasificado_en, programa, anclaje, anclaje_hipervinculo, cercana_a
   TO rol_institucion;

GRANT UPDATE ON hito, evento, parada TO rol_institucion;

GRANT EXECUTE ON PROCEDURE
      sp_registrar_estado, sp_registrar_municipio, sp_agregar_parroquia, sp_renombrar_territorio,
      sp_eliminar_territorio, sp_registrar_hito, sp_registrar_evento, sp_registrar_via, sp_modificar_via,
      sp_eliminar_via, sp_agregar_modalidad_via, sp_quitar_modalidad_via, sp_agregar_tridimensionalidad,
      sp_quitar_tridimensionalidad, sp_registrar_parada, sp_agregar_via_parada, sp_crear_ruta_fija,
      sp_agregar_parada_ruta, sp_agregar_catalogo, sp_renombrar_catalogo, sp_eliminar_catalogo,
      sp_guardar_perfil_institucion, sp_reportar_incidencia, sp_reportar_incidencia_ente, sp_verificar_incidencia,
      sp_descartar_incidencia, sp_prorrogar_incidencia, sp_resolver_incidencia
   TO rol_institucion;

-- -----------------------------------------------------------------------------
-- 7. Comercio: sus servicios, sus experiencias y el canje de credenciales
-- -----------------------------------------------------------------------------
GRANT EXECUTE ON PROCEDURE
      sp_registrar_servicio, sp_modificar_servicio, sp_eliminar_servicio, sp_crear_experiencia,
      sp_agregar_hito_experiencia, sp_agregar_servicio_experiencia, sp_canjear_credencial,
      sp_guardar_perfil_comercio
   TO rol_comercio;

-- -----------------------------------------------------------------------------
-- 8. Guía: sus experiencias, el canje de credenciales y los reportes de incidencias
-- -----------------------------------------------------------------------------
GRANT EXECUTE ON PROCEDURE
      sp_crear_experiencia, sp_agregar_hito_experiencia, sp_agregar_servicio_experiencia, sp_canjear_credencial,
      sp_reportar_incidencia, sp_reportar_incidencia_guia, sp_guardar_perfil_guia, sp_quitar_especialidades,
      sp_agregar_especialidad, sp_agregar_idioma_guia, sp_quitar_idioma_guia
   TO rol_guia;

-- -----------------------------------------------------------------------------
-- 9. Visitante: sus rutas, historial, credenciales, evaluaciones e incidencias
-- -----------------------------------------------------------------------------
GRANT EXECUTE ON PROCEDURE
      sp_crear_ruta_dinamica, sp_agregar_hito_ruta, sp_agregar_modalidad_ruta, sp_registrar_paso,
      sp_modificar_paso, sp_eliminar_paso, sp_registrar_recorrido, sp_modificar_recorrido, sp_eliminar_recorrido,
      sp_emitir_credencial, sp_emitir_credencial_experiencia, sp_cancelar_credencial, sp_registrar_evaluacion,
      sp_reportar_incidencia, sp_reportar_incidencia_visitante, sp_guardar_perfil_visitante,
      sp_quitar_accesibilidades, sp_agregar_accesibilidad
   TO rol_visitante;

-- -----------------------------------------------------------------------------
-- 10. Aplicación web: ejecuta los procedimientos que usan sus pantallas
-- -----------------------------------------------------------------------------
GRANT EXECUTE ON FUNCTION fn_login TO rol_app;

GRANT EXECUTE ON PROCEDURE
      sp_registrar_estado, sp_registrar_municipio, sp_agregar_parroquia, sp_renombrar_territorio,
      sp_eliminar_territorio, sp_registrar_via, sp_modificar_via, sp_eliminar_via, sp_agregar_modalidad_via,
      sp_quitar_modalidad_via, sp_agregar_tridimensionalidad, sp_quitar_tridimensionalidad,
      sp_agregar_catalogo, sp_renombrar_catalogo, sp_eliminar_catalogo,
      sp_registrar_hito, sp_registrar_evento, sp_registrar_parada, sp_agregar_via_parada,
      sp_crear_ruta_fija, sp_agregar_parada_ruta,
      sp_crear_ruta_dinamica, sp_agregar_hito_ruta, sp_agregar_modalidad_ruta,
      sp_registrar_paso, sp_modificar_paso, sp_eliminar_paso,
      sp_registrar_recorrido, sp_modificar_recorrido, sp_eliminar_recorrido,
      sp_registrar_visitante, sp_guardar_perfil_visitante, sp_quitar_accesibilidades, sp_agregar_accesibilidad,
      sp_guardar_perfil_guia, sp_quitar_especialidades, sp_agregar_especialidad, sp_agregar_idioma_guia,
      sp_quitar_idioma_guia, sp_guardar_perfil_comercio, sp_guardar_perfil_institucion,
      sp_registrar_servicio, sp_modificar_servicio, sp_eliminar_servicio,
      sp_crear_experiencia, sp_agregar_hito_experiencia, sp_agregar_servicio_experiencia,
      sp_emitir_credencial, sp_emitir_credencial_experiencia, sp_cancelar_credencial, sp_canjear_credencial,
      sp_reportar_incidencia, sp_reportar_incidencia_visitante, sp_reportar_incidencia_guia,
      sp_reportar_incidencia_ente, sp_verificar_incidencia, sp_descartar_incidencia, sp_prorrogar_incidencia,
      sp_resolver_incidencia, sp_registrar_evaluacion
   TO rol_app;

-- -----------------------------------------------------------------------------
-- 11. Revocación explícita: ningún rol distinto del administrador toca las
--     tablas que guardan contraseñas.
-- -----------------------------------------------------------------------------
REVOKE ALL ON visitante, guia, comercio, institucion
  FROM rol_institucion, rol_comercio, rol_guia, rol_visitante, rol_reportes, rol_app;
