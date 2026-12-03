-- =============================================================================
--  RutasVenezuela · Seguridad lógica: roles, cuentas y privilegios
--  Autor: Mauricio
--  Cada rol corresponde a un actor del enunciado. Los privilegios se otorgan
--  por tabla; las columnas "contrasena" solo las lee el administrador.
--  Las contraseñas de las cuentas de ejemplo son de desarrollo: cambiarlas al
--  desplegar. Las contraseñas de los actores (columna contrasena) se guardan
--  como hash, nunca en claro.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Roles de grupo (sin acceso directo)
-- -----------------------------------------------------------------------------
DO $roles$
DECLARE
    r text;
BEGIN
    FOREACH r IN ARRAY ARRAY['rv_admin', 'rv_institucion', 'rv_comercio', 'rv_guia', 'rv_visitante', 'rv_reportes'] LOOP
        IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
            EXECUTE format('CREATE ROLE %I NOLOGIN', r);
        END IF;
    END LOOP;
END
$roles$;

-- -----------------------------------------------------------------------------
-- 2. Cuentas de ejemplo (una por rol), con la contraseña de desarrollo
-- -----------------------------------------------------------------------------
DO $cuentas$
DECLARE
    c record;
BEGIN
    FOR c IN SELECT * FROM (VALUES ('u_admin', 'rv_admin'), ('u_institucion', 'rv_institucion'),
                                   ('u_comercio', 'rv_comercio'), ('u_guia', 'rv_guia'),
                                   ('u_visitante', 'rv_visitante'), ('u_reportes', 'rv_reportes')) AS t(cuenta, rol) LOOP
        IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = c.cuenta) THEN
            EXECUTE format('CREATE ROLE %I LOGIN PASSWORD %L', c.cuenta, 'dev-cambiar-' || c.cuenta);
        END IF;
        EXECUTE format('GRANT %I TO %I', c.rol, c.cuenta);
    END LOOP;
END
$cuentas$;

-- -----------------------------------------------------------------------------
-- 3. Privilegios
-- -----------------------------------------------------------------------------
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM rv_institucion, rv_comercio, rv_guia, rv_visitante, rv_reportes;
GRANT USAGE ON SCHEMA public TO rv_admin, rv_institucion, rv_comercio, rv_guia, rv_visitante, rv_reportes;

-- Administrador: todo
GRANT ALL ON ALL TABLES IN SCHEMA public TO rv_admin;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO rv_admin;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO rv_admin;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA public TO rv_admin;

-- Lectura de todas las tablas para los actores, SIN la columna contrasena
DO $lectura$
DECLARE
    t record;
    cols text;
    r text;
BEGIN
    FOR t IN SELECT table_name FROM information_schema.tables
              WHERE table_schema = 'public' AND table_type IN ('BASE TABLE', 'VIEW') LOOP
        SELECT string_agg(quote_ident(column_name), ', ' ORDER BY ordinal_position) INTO cols
          FROM information_schema.columns
         WHERE table_schema = 'public' AND table_name = t.table_name AND column_name <> 'contrasena';
        FOREACH r IN ARRAY ARRAY['rv_institucion', 'rv_comercio', 'rv_guia', 'rv_visitante', 'rv_reportes'] LOOP
            EXECUTE format('GRANT SELECT (%s) ON public.%I TO %I', cols, t.table_name, r);
        END LOOP;
    END LOOP;
END
$lectura$;

-- Institución pública patrimonial: administra territorio, patrimonio, red de
-- movilidad e incidencias (verificar, prorrogar, cerrar).
GRANT INSERT, UPDATE ON estado, municipio, parroquia, hito, horario_visita, categoria, clasificado_en,
                        evento, programa, anclaje, anclaje_hipervinculo,
                        modalidad, via, via_tridimensionalidad, permite, parada, adyacente_a, cercana_a,
                        ruta, fija, incluye_hito, incluye_parada, transcurrido, categoriza
      TO rv_institucion;
GRANT UPDATE ON incidencia TO rv_institucion;
GRANT INSERT ON incidencia TO rv_institucion;
GRANT INSERT ON generador TO rv_institucion;
GRANT DELETE ON programa, clasificado_en, incluye_hito, incluye_parada, transcurrido, anclaje_hipervinculo TO rv_institucion;

-- Comercio aliado: sus servicios y experiencias, y el canje de credenciales.
GRANT INSERT, UPDATE ON servicio, experiencia, incluye, integra TO rv_comercio;
GRANT DELETE ON servicio, incluye, integra TO rv_comercio;
GRANT UPDATE (estado, fecha_hora_canje) ON credencial TO rv_comercio;

-- Guía baquiano: rutas a las que se adscribe y reporte de incidencias.
GRANT INSERT, DELETE ON adscrito_a TO rv_guia;
GRANT INSERT ON incidencia, generador TO rv_guia;
GRANT INSERT, UPDATE ON experiencia, incluye, integra TO rv_guia;

-- Visitante: su historial, evaluaciones, credenciales e incidencias.
GRANT INSERT ON realiza, realiza_fecha_hora, registra, registra_fecha_hora, evaluacion, credencial,
                incidencia, generador, visitante_accesibilidad TO rv_visitante;
GRANT UPDATE (cantidad_beneficiarios) ON credencial TO rv_visitante;
GRANT INSERT ON dinamica, prefiere, incluye_hito, incluye_parada, transcurrido, categoriza, ruta TO rv_visitante;

-- Secuencias (identidades) para quienes insertan
DO $seq$
DECLARE
    r text;
BEGIN
    FOREACH r IN ARRAY ARRAY['rv_institucion', 'rv_guia', 'rv_visitante'] LOOP
        EXECUTE format('GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO %I', r);
    END LOOP;
END
$seq$;

-- -----------------------------------------------------------------------------
-- 4. Ejecución de consultas, reportes y procedimientos (solo los que existen)
-- -----------------------------------------------------------------------------
DO $funciones$
DECLARE
    f record;
BEGIN
    FOR f IN SELECT p.oid::regprocedure AS firma, p.proname, p.prokind
               FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
              WHERE n.nspname = 'public'
                AND (p.proname LIKE 'fn\_c0%' OR p.proname LIKE 'fn\_rep0%' OR p.proname LIKE 'sp\_%'
                     OR p.proname IN ('fn_distancia_km', 'fn_hito_abierto')) LOOP
        IF f.proname LIKE 'sp\_%' THEN
            EXECUTE format('GRANT EXECUTE ON PROCEDURE %s TO rv_institucion, rv_comercio, rv_guia, rv_visitante', f.firma);
        ELSE
            EXECUTE format('GRANT EXECUTE ON FUNCTION %s TO rv_institucion, rv_comercio, rv_guia, rv_visitante, rv_reportes', f.firma);
        END IF;
    END LOOP;
END
$funciones$;
