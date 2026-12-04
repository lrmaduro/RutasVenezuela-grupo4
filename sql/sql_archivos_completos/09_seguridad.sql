-- =============================================================================
--  RutasVenezuela · Seguridad lógica: vistas restringidas, roles, usuarios y
--  privilegios mínimos explícitos (DCL para PostgreSQL 16)
--  Autor: Mauricio
--
--  Lineamientos aplicados:
--    · Vistas públicas restringidas que ocultan atributos sensibles
--      (contrasena, numero_documento, telefono_emergencia, grupo_sanguineo,
--       cuenta_bancaria).
--    · Principio de mínimo privilegio mediante REVOKE / GRANT explícitos.
--    · Roles de grupo (NOLOGIN) por actor del sistema y cuentas de ejemplo.
--    · Las contraseñas de las cuentas de ejemplo son solo de desarrollo:
--      reemplazar mediante ALTER USER en despliegue productivo.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Vistas públicas restringidas (protección de datos sensibles)
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_visitante_publico AS
SELECT v.tipo_documento,
       v.primer_nombre,
       v.segundo_nombre,
       v.primer_apellido,
       v.segundo_apellido,
       v.pais_origen,
       v.idioma_nativo
  FROM visitante v;

CREATE OR REPLACE VIEW vw_comercio_publico AS
SELECT m.rif,
       m.razon_social,
       m.categoria_comercial,
       m.aforo,
       m.permiso_sanitario,
       m.latitud,
       m.longitud,
       m.elevacion,
       m.hora_apertura,
       m.hora_cierre
  FROM comercio m;

CREATE OR REPLACE VIEW vw_guia_publico AS
SELECT g.num_registro_turistico,
       g.codigo_licencia,
       g.acreditacion,
       g.anios_trayectoria,
       g.tarifa_horaria,
       g.zona_asignada
  FROM guia g;

CREATE OR REPLACE VIEW vw_institucion_publico AS
SELECT i.rif_institucional,
       i.denominacion_oficial,
       i.nivel_territorial,
       i.enlace_primer_nombre,
       i.enlace_segundo_nombre,
       i.enlace_primer_apellido,
       i.enlace_segundo_apellido,
       i.decreto_adscripcion
  FROM institucion i;

-- -----------------------------------------------------------------------------
-- 2. Limpieza previa para re-ejecución limpia de roles y usuarios
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
DO $limpieza_roles$
DECLARE
    v_rol text;
BEGIN
    FOREACH v_rol IN ARRAY ARRAY[
        'u_admin', 'u_institucion', 'u_comercio', 'u_guia', 'u_visitante', 'u_reportes',
        'rol_administrador', 'rol_institucion', 'rol_comercio', 'rol_guia', 'rol_visitante', 'rol_reportes',
        'rv_admin', 'rv_institucion', 'rv_comercio', 'rv_guia', 'rv_visitante', 'rv_reportes'
    ] LOOP
        IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = v_rol) THEN
            EXECUTE format('REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public FROM %I', v_rol);
            EXECUTE format('REVOKE ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public FROM %I', v_rol);
            EXECUTE format('REVOKE ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public FROM %I', v_rol);
            EXECUTE format('REVOKE ALL PRIVILEGES ON ALL PROCEDURES IN SCHEMA public FROM %I', v_rol);
            EXECUTE format('REVOKE ALL PRIVILEGES ON SCHEMA public FROM %I', v_rol);
        END IF;
    END LOOP;
END
$limpieza_roles$;

DROP ROLE IF EXISTS u_admin;
DROP ROLE IF EXISTS u_institucion;
DROP ROLE IF EXISTS u_comercio;
DROP ROLE IF EXISTS u_guia;
DROP ROLE IF EXISTS u_visitante;
DROP ROLE IF EXISTS u_reportes;

DROP ROLE IF EXISTS rol_administrador;
DROP ROLE IF EXISTS rol_institucion;
DROP ROLE IF EXISTS rol_comercio;
DROP ROLE IF EXISTS rol_guia;
DROP ROLE IF EXISTS rol_visitante;
DROP ROLE IF EXISTS rol_reportes;

DROP ROLE IF EXISTS rv_admin;
DROP ROLE IF EXISTS rv_institucion;
DROP ROLE IF EXISTS rv_comercio;
DROP ROLE IF EXISTS rv_guia;
DROP ROLE IF EXISTS rv_visitante;
DROP ROLE IF EXISTS rv_reportes;

-- -----------------------------------------------------------------------------
-- 3. Revocación por defecto sobre PUBLIC (principio de mínimo privilegio)
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
REVOKE ALL ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL PROCEDURES IN SCHEMA public FROM PUBLIC;

-- -----------------------------------------------------------------------------
-- 4. Roles de grupo (NOLOGIN)
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
CREATE ROLE rol_administrador NOLOGIN;
CREATE ROLE rol_institucion   NOLOGIN;
CREATE ROLE rol_comercio      NOLOGIN;
CREATE ROLE rol_guia          NOLOGIN;
CREATE ROLE rol_visitante     NOLOGIN;
CREATE ROLE rol_reportes      NOLOGIN;

-- -----------------------------------------------------------------------------
-- 5. Cuentas de usuario y asignación a roles (DCL explícito)
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
CREATE USER u_admin       WITH PASSWORD 'dev-cambiar-u_admin';
CREATE USER u_institucion WITH PASSWORD 'dev-cambiar-u_institucion';
CREATE USER u_comercio    WITH PASSWORD 'dev-cambiar-u_comercio';
CREATE USER u_guia        WITH PASSWORD 'dev-cambiar-u_guia';
CREATE USER u_visitante   WITH PASSWORD 'dev-cambiar-u_visitante';
CREATE USER u_reportes    WITH PASSWORD 'dev-cambiar-u_reportes';

GRANT rol_administrador TO u_admin;
GRANT rol_institucion   TO u_institucion;
GRANT rol_comercio      TO u_comercio;
GRANT rol_guia          TO u_guia;
GRANT rol_visitante     TO u_visitante;
GRANT rol_reportes      TO u_reportes;

-- -----------------------------------------------------------------------------
-- 6. Privilegios del administrador (control total sobre el esquema public)
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
GRANT ALL PRIVILEGES ON SCHEMA public TO rol_administrador;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO rol_administrador;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO rol_administrador;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO rol_administrador;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA public TO rol_administrador;

-- -----------------------------------------------------------------------------
-- 7. Privilegios de acceso al esquema para los roles operativos y de reportes
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
GRANT USAGE ON SCHEMA public
   TO rol_institucion, rol_comercio, rol_guia, rol_visitante, rol_reportes;

-- -----------------------------------------------------------------------------
-- 8. Privilegios para rol_reportes (solo lectura sobre vistas y funciones REP)
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
GRANT SELECT
   ON v_rep02_conservacion_hitos,
      v_rep05_desempeno_rutas,
      v_rep06_experiencias,
      v_rep07_disponibilidad_paradas,
      vw_incidencias_vigentes,
      v_incidencia_vencida
   TO rol_reportes;

GRANT EXECUTE ON FUNCTION fn_rep01_afluencia   TO rol_reportes;
GRANT EXECUTE ON FUNCTION fn_rep03_demanda_servicios TO rol_reportes;
GRANT EXECUTE ON FUNCTION fn_rep04_incidencias TO rol_reportes;

-- -----------------------------------------------------------------------------
-- 9. Privilegios de lectura del catálogo público y vistas restringidas
--    (ningún actor operativo lee tablas base con contraseñas o datos privados)
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
GRANT SELECT
   ON estado, municipio, parroquia,
      hito, horario_visita, categoria, clasificado_en, evento, programa,
      anclaje, anclaje_hipervinculo,
      modalidad, via, via_tridimensionalidad, permite, parada, adyacente_a, cercana_a,
      ruta, fija, dinamica, prefiere, categoriza, incluye_hito, incluye_parada, transcurrido, adscrito_a,
      idioma, guia_especialidad, domina,
      experiencia, incluye, servicio, integra, evaluacion,
      vw_visitante_publico, vw_comercio_publico, vw_guia_publico, vw_institucion_publico,
      vw_incidencias_vigentes, v_incidencia_vencida,
      v_rep02_conservacion_hitos, v_rep05_desempeno_rutas, v_rep06_experiencias, v_rep07_disponibilidad_paradas
   TO rol_institucion, rol_comercio, rol_guia, rol_visitante;

-- -----------------------------------------------------------------------------
-- 10. Privilegios específicos de rol_institucion
--     Administra territorio, patrimonio, red de movilidad, rutas e incidencias
--     (verificar, prorrogar, resolver) y vence credenciales expiradas.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
GRANT SELECT ON generador, incidencia, credencial, realiza, realiza_fecha_hora, registra, registra_fecha_hora
   TO rol_institucion;

GRANT INSERT, UPDATE
   ON estado, municipio, parroquia,
      hito, horario_visita, categoria, clasificado_en, evento, programa,
      anclaje, anclaje_hipervinculo,
      modalidad, via, via_tridimensionalidad, permite, parada, adyacente_a, cercana_a,
      ruta, fija, incluye_hito, incluye_parada, transcurrido, categoriza
   TO rol_institucion;

GRANT DELETE
   ON programa, clasificado_en, incluye_hito, incluye_parada, transcurrido, anclaje_hipervinculo
   TO rol_institucion;

GRANT INSERT ON generador, incidencia TO rol_institucion;
GRANT UPDATE (estado, severidad, fecha_estimada_resolucion, fecha_prorroga, narrativa, rif_verifica, rif_cierra)
   ON incidencia TO rol_institucion;
GRANT UPDATE (estado) ON credencial TO rol_institucion;

GRANT USAGE ON SEQUENCE generador_id_generador_seq TO rol_institucion;

GRANT EXECUTE ON FUNCTION
    fn_hito_abierto, fn_distancia_km, fn_parada_habilitada_transbordo,
    fn_c01_ficha_hito, fn_c02_rutas_por_categoria, fn_c03_servicios_en_recorrido,
    fn_c04_valoraciones_ruta, fn_c05_ra_cercanos, fn_c06_paradas_de_ruta,
    fn_c07_validar_credencial, fn_c07_experiencias_vigentes,
    fn_rep01_afluencia, fn_rep03_demanda_servicios, fn_rep04_incidencias
   TO rol_institucion;

GRANT EXECUTE ON PROCEDURE
    sp_verificar_incidencia, sp_resolver_incidencia, sp_vencer_credenciales_expiradas
   TO rol_institucion;

-- -----------------------------------------------------------------------------
-- 11. Privilegios específicos de rol_comercio
--     Administra sus servicios y experiencias y canjea credenciales.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
GRANT SELECT (codigo_verificacion, estado, fecha_hora_visita, fecha_hora_canje, cantidad_beneficiarios,
              monto_abonado, rif_comercio, nombre_servicio, hito_estado, hito_municipio, hito_parroquia, hito_nombre)
   ON credencial TO rol_comercio;

GRANT INSERT, UPDATE ON servicio, experiencia, incluye, integra TO rol_comercio;
GRANT DELETE ON servicio, incluye, integra TO rol_comercio;
GRANT UPDATE (estado, fecha_hora_canje) ON credencial TO rol_comercio;

GRANT EXECUTE ON FUNCTION
    fn_hito_abierto, fn_distancia_km, fn_parada_habilitada_transbordo,
    fn_c01_ficha_hito, fn_c02_rutas_por_categoria, fn_c03_servicios_en_recorrido,
    fn_c04_valoraciones_ruta, fn_c05_ra_cercanos, fn_c06_paradas_de_ruta,
    fn_c07_validar_credencial, fn_c07_experiencias_vigentes
   TO rol_comercio;

GRANT EXECUTE ON PROCEDURE sp_canjear_credencial TO rol_comercio;

-- -----------------------------------------------------------------------------
-- 12. Privilegios específicos de rol_guia
--     Se adscribe a rutas, participa en experiencias y reporta incidencias.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
GRANT SELECT ON generador, incidencia TO rol_guia;

GRANT INSERT, DELETE ON adscrito_a TO rol_guia;
GRANT INSERT ON generador, incidencia TO rol_guia;
GRANT INSERT, UPDATE ON experiencia, incluye, integra TO rol_guia;

GRANT USAGE ON SEQUENCE generador_id_generador_seq TO rol_guia;

GRANT EXECUTE ON FUNCTION
    fn_hito_abierto, fn_distancia_km, fn_parada_habilitada_transbordo,
    fn_c01_ficha_hito, fn_c02_rutas_por_categoria, fn_c03_servicios_en_recorrido,
    fn_c04_valoraciones_ruta, fn_c05_ra_cercanos, fn_c06_paradas_de_ruta,
    fn_c07_validar_credencial, fn_c07_experiencias_vigentes
   TO rol_guia;

GRANT EXECUTE ON PROCEDURE sp_canjear_credencial TO rol_guia;

-- -----------------------------------------------------------------------------
-- 13. Privilegios específicos de rol_visitante
--     Registra recorridos, pasos, evaluaciones, credenciales e incidencias.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
GRANT SELECT ON generador, incidencia, realiza, realiza_fecha_hora, registra, registra_fecha_hora,
                 visitante_accesibilidad, credencial
   TO rol_visitante;

GRANT INSERT
   ON realiza, realiza_fecha_hora, registra, registra_fecha_hora,
      evaluacion, credencial, incidencia, generador, visitante_accesibilidad,
      ruta, dinamica, prefiere, incluye_hito, incluye_parada, transcurrido, categoriza
   TO rol_visitante;

GRANT UPDATE (cantidad_beneficiarios) ON credencial TO rol_visitante;

GRANT USAGE ON SEQUENCE generador_id_generador_seq TO rol_visitante;

GRANT EXECUTE ON FUNCTION
    fn_hito_abierto, fn_distancia_km, fn_parada_habilitada_transbordo,
    fn_c01_ficha_hito, fn_c02_rutas_por_categoria, fn_c03_servicios_en_recorrido,
    fn_c04_valoraciones_ruta, fn_c05_ra_cercanos, fn_c06_paradas_de_ruta,
    fn_c07_validar_credencial, fn_c07_experiencias_vigentes
   TO rol_visitante;

GRANT EXECUTE ON PROCEDURE
    sp_registrar_paso, sp_registrar_recorrido, sp_registrar_evaluacion
   TO rol_visitante;

-- -----------------------------------------------------------------------------
-- 14. Revocaciones explícitas de resguardo (defensa en profundidad)
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
REVOKE ALL ON visitante, guia, comercio, institucion, validador
  FROM rol_institucion, rol_comercio, rol_guia, rol_visitante, rol_reportes;

REVOKE UPDATE, DELETE ON evaluacion
  FROM rol_institucion, rol_comercio, rol_guia, rol_visitante, rol_reportes;

REVOKE EXECUTE ON PROCEDURE sp_verificar_incidencia, sp_resolver_incidencia, sp_vencer_credenciales_expiradas
  FROM rol_comercio, rol_guia, rol_visitante, rol_reportes;

REVOKE EXECUTE ON PROCEDURE sp_canjear_credencial
  FROM rol_visitante, rol_reportes;
