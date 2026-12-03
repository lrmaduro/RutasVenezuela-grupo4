-- =============================================================================
--  RutasVenezuela · Integridad: triggers, procedimientos y funciones
--  Autor: Mauricio
--  Reglas: RR-01, RR-02, RR-07, RR-08, RR-09, RR-42, RR-44
--  Incluye la función genérica fn_exigir_minimo(), que también usan los triggers
--  de "al menos uno" de Carlota y Luis.
--  PostgreSQL 16 · lenguaje PL/pgSQL (equivalente de PL/SQL en este gestor)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Función genérica de cardinalidad mínima ("al menos uno")
-- Autor: Mauricio
-- Argumentos del trigger: regla, tabla padre, columnas del padre (csv),
--                         tabla hija, columnas de la hija (csv, mismo orden).
-- Se usa en triggers DEFERRABLE INITIALLY DEFERRED: la comprobación se hace al
-- confirmar la transacción (COMMIT), de modo que padre e hijos se pueden
-- insertar en cualquier orden dentro de la misma transacción.
--   · Lado padre (INSERT/UPDATE): el padre debe tener al menos una fila hija.
--   · Lado hija (DELETE/UPDATE): si el padre sigue existiendo, no puede quedar
--     sin hijas.
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_exigir_minimo() RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_rr     text   := TG_ARGV[0];
    v_padre  text   := TG_ARGV[1];
    v_cp     text[] := string_to_array(TG_ARGV[2], ',');
    v_hija   text   := TG_ARGV[3];
    v_ch     text[] := string_to_array(TG_ARGV[4], ',');
    v_fila   jsonb;
    v_cond_h text;
    v_cond_p text;
    v_existe boolean;
BEGIN
    IF TG_TABLE_NAME = v_padre THEN
        v_fila   := to_jsonb(NEW);
        v_cond_h := (SELECT string_agg(format('%I = %L', h, v_fila ->> p), ' AND ')
                       FROM unnest(v_ch, v_cp) AS t(h, p));
        EXECUTE format('SELECT EXISTS (SELECT 1 FROM %I WHERE %s)', v_hija, v_cond_h) INTO v_existe;
        IF NOT v_existe THEN
            RAISE EXCEPTION '%: cada fila de % debe tener al menos una fila en %', v_rr, v_padre, v_hija
                USING ERRCODE = 'check_violation';
        END IF;
    ELSE
        v_fila   := to_jsonb(OLD);
        v_cond_p := (SELECT string_agg(format('%I = %L', p, v_fila ->> h), ' AND ')
                       FROM unnest(v_ch, v_cp) AS t(h, p));
        EXECUTE format('SELECT EXISTS (SELECT 1 FROM %I WHERE %s)', v_padre, v_cond_p) INTO v_existe;
        IF v_existe THEN
            v_cond_h := (SELECT string_agg(format('%I = %L', h, v_fila ->> h), ' AND ')
                           FROM unnest(v_ch) AS t(h));
            EXECUTE format('SELECT EXISTS (SELECT 1 FROM %I WHERE %s)', v_hija, v_cond_h) INTO v_existe;
            IF NOT v_existe THEN
                RAISE EXCEPTION '%: cada fila de % debe conservar al menos una fila en %', v_rr, v_padre, v_hija
                    USING ERRCODE = 'check_violation';
            END IF;
        END IF;
    END IF;
    RETURN NULL;
END
$fn$;

-- -----------------------------------------------------------------------------
-- RR-01: todo estado tiene al menos un municipio.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr01_estado ON estado;
CREATE CONSTRAINT TRIGGER trg_rr01_estado AFTER INSERT OR UPDATE ON estado
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-01', 'estado', 'nombre', 'municipio', 'nombre_estado');
DROP TRIGGER IF EXISTS trg_rr01_municipio ON municipio;
CREATE CONSTRAINT TRIGGER trg_rr01_municipio AFTER DELETE OR UPDATE ON municipio
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-01', 'estado', 'nombre', 'municipio', 'nombre_estado');

-- -----------------------------------------------------------------------------
-- RR-02: todo municipio tiene al menos una parroquia.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr02_municipio ON municipio;
CREATE CONSTRAINT TRIGGER trg_rr02_municipio AFTER INSERT OR UPDATE ON municipio
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-02', 'municipio', 'nombre_estado,nombre', 'parroquia', 'nombre_estado,nombre_municipio');
DROP TRIGGER IF EXISTS trg_rr02_parroquia ON parroquia;
CREATE CONSTRAINT TRIGGER trg_rr02_parroquia AFTER DELETE OR UPDATE ON parroquia
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-02', 'municipio', 'nombre_estado,nombre', 'parroquia', 'nombre_estado,nombre_municipio');

-- -----------------------------------------------------------------------------
-- RR-07: todo hito pertenece a al menos una categoría.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr07_hito ON hito;
CREATE CONSTRAINT TRIGGER trg_rr07_hito AFTER INSERT OR UPDATE ON hito
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-07', 'hito', 'nombre_estado,nombre_municipio,nombre_parroquia,nombre',
                                      'clasificado_en', 'hito_estado,hito_municipio,hito_parroquia,hito_nombre');
DROP TRIGGER IF EXISTS trg_rr07_clasificado_en ON clasificado_en;
CREATE CONSTRAINT TRIGGER trg_rr07_clasificado_en AFTER DELETE OR UPDATE ON clasificado_en
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-07', 'hito', 'nombre_estado,nombre_municipio,nombre_parroquia,nombre',
                                      'clasificado_en', 'hito_estado,hito_municipio,hito_parroquia,hito_nombre');

-- -----------------------------------------------------------------------------
-- RR-08: todo evento se programa en al menos un hito.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr08_evento ON evento;
CREATE CONSTRAINT TRIGGER trg_rr08_evento AFTER INSERT OR UPDATE ON evento
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-08', 'evento', 'nombre', 'programa', 'nombre_evento');
DROP TRIGGER IF EXISTS trg_rr08_programa ON programa;
CREATE CONSTRAINT TRIGGER trg_rr08_programa AFTER DELETE OR UPDATE ON programa
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-08', 'evento', 'nombre', 'programa', 'nombre_evento');

-- -----------------------------------------------------------------------------
-- RR-09: todo paso registrado en un hito tiene al menos una fecha y hora.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr09_registra ON registra;
CREATE CONSTRAINT TRIGGER trg_rr09_registra AFTER INSERT OR UPDATE ON registra
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-09', 'registra',
        'tipo_doc_visitante,num_doc_visitante,hito_estado,hito_municipio,hito_parroquia,hito_nombre',
        'registra_fecha_hora',
        'tipo_doc_visitante,num_doc_visitante,hito_estado,hito_municipio,hito_parroquia,hito_nombre');
DROP TRIGGER IF EXISTS trg_rr09_registra_fecha_hora ON registra_fecha_hora;
CREATE CONSTRAINT TRIGGER trg_rr09_registra_fecha_hora AFTER DELETE OR UPDATE ON registra_fecha_hora
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-09', 'registra',
        'tipo_doc_visitante,num_doc_visitante,hito_estado,hito_municipio,hito_parroquia,hito_nombre',
        'registra_fecha_hora',
        'tipo_doc_visitante,num_doc_visitante,hito_estado,hito_municipio,hito_parroquia,hito_nombre');

-- -----------------------------------------------------------------------------
-- RR-42: una incidencia generada por un visitante o un guía está en estado
--        'preliminar' si y solo si aún no la verificó una institución.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr42_incidencia_preliminar() RETURNS trigger
LANGUAGE plpgsql AS $fn$
BEGIN
    IF EXISTS (SELECT 1 FROM visitante WHERE id_generador = NEW.id_generador)
       OR EXISTS (SELECT 1 FROM guia WHERE id_generador = NEW.id_generador) THEN
        IF (NEW.estado = 'preliminar') <> (NEW.rif_verifica IS NULL) THEN
            RAISE EXCEPTION 'RR-42: la incidencia de un visitante o guía es preliminar si y solo si no tiene institución que la verifique'
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NEW;
END
$fn$;
DROP TRIGGER IF EXISTS trg_rr42_incidencia ON incidencia;
CREATE TRIGGER trg_rr42_incidencia BEFORE INSERT OR UPDATE ON incidencia
    FOR EACH ROW EXECUTE FUNCTION fn_rr42_incidencia_preliminar();

-- -----------------------------------------------------------------------------
-- RR-44: una incidencia solo está activa mientras no se haya superado su fecha
--        estimada de resolución o, si tiene prórroga, la fecha de la prórroga.
--        Se valida al insertar o al cambiar el estado o las fechas.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr44_incidencia_vigente() RETURNS trigger
LANGUAGE plpgsql AS $fn$
BEGIN
    IF NEW.estado = 'activo'
       AND (TG_OP = 'INSERT'
            OR OLD.estado IS DISTINCT FROM NEW.estado
            OR OLD.fecha_estimada_resolucion IS DISTINCT FROM NEW.fecha_estimada_resolucion
            OR OLD.fecha_prorroga IS DISTINCT FROM NEW.fecha_prorroga) THEN
        IF NOT (CURRENT_DATE <= NEW.fecha_estimada_resolucion
                OR (NEW.fecha_prorroga IS NOT NULL AND CURRENT_DATE <= NEW.fecha_prorroga)) THEN
            RAISE EXCEPTION 'RR-44: la incidencia no puede estar activa: superó su fecha estimada de resolución sin prórroga vigente'
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NEW;
END
$fn$;
DROP TRIGGER IF EXISTS trg_rr44_incidencia ON incidencia;
CREATE TRIGGER trg_rr44_incidencia BEFORE INSERT OR UPDATE ON incidencia
    FOR EACH ROW EXECUTE FUNCTION fn_rr44_incidencia_vigente();

-- Incidencias activas que ya superaron su plazo (para que una institución las
-- resuelva o justifique una prórroga). El modelo no define a qué estado pasan.
-- Autor: Mauricio · RR-44
CREATE OR REPLACE VIEW v_incidencia_vencida AS
SELECT i.numero_reporte, i.fecha_hora_deteccion, i.fecha_estimada_resolucion, i.fecha_prorroga,
       i.severidad, COALESCE(i.hito_nombre, i.via_nombre) AS objeto_afectado,
       CURRENT_DATE - COALESCE(i.fecha_prorroga, i.fecha_estimada_resolucion) AS dias_de_retraso
  FROM incidencia i
 WHERE i.estado = 'activo'
   AND CURRENT_DATE > COALESCE(i.fecha_prorroga, i.fecha_estimada_resolucion);

-- -----------------------------------------------------------------------------
-- Función: ¿el hito está abierto en una fecha y hora dada?
-- Autor: Mauricio · RR-03, RR-04
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_hito_abierto(p_estado varchar, p_municipio varchar, p_parroquia varchar,
                                           p_nombre varchar, p_momento timestamp DEFAULT now())
RETURNS boolean
LANGUAGE sql STABLE AS $fn$
    SELECT h.estado_operativo = 'disponible'
           AND (COALESCE(h.libre_acceso, false)
                OR EXISTS (SELECT 1
                             FROM horario_visita f
                            WHERE (f.hito_estado, f.hito_municipio, f.hito_parroquia, f.hito_nombre) =
                                  (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre)
                              AND f.dia_semana = (ARRAY['lunes','martes','miércoles','jueves','viernes','sábado','domingo'])
                                                  [extract(isodow FROM p_momento)::int]
                              AND p_momento::time BETWEEN f.hora_apertura AND f.hora_cierre))
      FROM hito h
     WHERE (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre) =
           (p_estado, p_municipio, p_parroquia, p_nombre);
$fn$;

-- -----------------------------------------------------------------------------
-- Procedimiento: registrar el paso de un visitante por un hito.
-- Crea el vínculo (registra) si no existe y agrega la fecha y hora (RR-09).
-- Autor: Mauricio · RR-09
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_registrar_paso(p_tipo_doc varchar, p_num_doc varchar,
                                              p_estado varchar, p_municipio varchar, p_parroquia varchar,
                                              p_hito varchar, p_momento timestamp DEFAULT now())
LANGUAGE plpgsql AS $sp$
DECLARE
    v_operativo varchar;
BEGIN
    SELECT estado_operativo INTO v_operativo
      FROM hito
     WHERE (nombre_estado, nombre_municipio, nombre_parroquia, nombre) = (p_estado, p_municipio, p_parroquia, p_hito);
    IF NOT FOUND THEN
        RAISE EXCEPTION 'El hito % no existe en %, %, %', p_hito, p_estado, p_municipio, p_parroquia;
    END IF;
    IF v_operativo = 'cerrado permanentemente' THEN
        RAISE EXCEPTION 'No se puede registrar el paso: el hito % está cerrado permanentemente', p_hito;
    END IF;
    INSERT INTO registra (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre)
    VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_parroquia, p_hito)
    ON CONFLICT DO NOTHING;
    INSERT INTO registra_fecha_hora (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre, fecha_hora)
    VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_parroquia, p_hito, p_momento);
END
$sp$;

-- -----------------------------------------------------------------------------
-- Procedimiento: una institución verifica una incidencia preliminar y ratifica
-- su severidad (pasa a 'activo').
-- Autor: Mauricio · RR-42
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_verificar_incidencia(p_numero integer, p_rif_institucion varchar, p_severidad varchar)
LANGUAGE plpgsql AS $sp$
BEGIN
    UPDATE incidencia
       SET estado = 'activo', rif_verifica = p_rif_institucion, severidad = p_severidad
     WHERE numero_reporte = p_numero AND estado = 'preliminar';
    IF NOT FOUND THEN
        RAISE EXCEPTION 'La incidencia % no existe o no está en estado preliminar', p_numero;
    END IF;
END
$sp$;

-- -----------------------------------------------------------------------------
-- Procedimiento: la autoridad responsable cierra una incidencia activa.
-- Autor: Mauricio · RR-43
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_resolver_incidencia(p_numero integer, p_rif_institucion varchar)
LANGUAGE plpgsql AS $sp$
BEGIN
    UPDATE incidencia
       SET estado = 'resuelto', rif_cierra = p_rif_institucion
     WHERE numero_reporte = p_numero AND estado = 'activo';
    IF NOT FOUND THEN
        RAISE EXCEPTION 'La incidencia % no existe o no está activa', p_numero;
    END IF;
END
$sp$;

-- -----------------------------------------------------------------------------
-- Función: distancia entre dos coordenadas (fórmula de Haversine), en km.
-- El proyecto no usa extensiones espaciales: solo latitud/longitud decimales.
-- Autor: Mauricio (la usan las consultas de Mauricio, Carlota y Luis)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_distancia_km(p_lat1 numeric, p_lon1 numeric, p_lat2 numeric, p_lon2 numeric)
RETURNS double precision
LANGUAGE sql IMMUTABLE AS $fn$
    SELECT 2 * 6371.0088 * asin(sqrt(
               power(sin(radians((p_lat2 - p_lat1)::double precision) / 2), 2)
             + cos(radians(p_lat1::double precision)) * cos(radians(p_lat2::double precision))
               * power(sin(radians((p_lon2 - p_lon1)::double precision) / 2), 2)));
$fn$;

