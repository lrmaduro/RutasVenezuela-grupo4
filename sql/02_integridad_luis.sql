-- =============================================================================
--  PARTE DE LUIS (comentada)
--  Todo el contenido de este archivo está dentro de un bloque de comentario para
--  que el gestor no lo ejecute. Para activarlo: borrar la línea que abre el
--  comentario (barra-asterisco, justo debajo de este encabezado) y la línea que
--  lo cierra (asterisco-barra, al final del archivo).
-- =============================================================================
/*
-- =============================================================================
--  RutasVenezuela · Integridad: triggers, procedimientos y funciones
--  Autor: Luis
--  Reglas: RR-27, RR-28, RR-29, RR-32, RR-33, RR-36, RR-37, RR-47, RR-48, RR-49
--  Usa fn_exigir_minimo() definida en 02_integridad_mauricio.sql.
--  PostgreSQL 16 · lenguaje PL/pgSQL (equivalente de PL/SQL en este gestor)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- RR-27: todo guía domina al menos un idioma.
-- Autor: Luis
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr27_guia ON guia;
CREATE CONSTRAINT TRIGGER trg_rr27_guia AFTER INSERT OR UPDATE ON guia
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-27', 'guia', 'num_registro_turistico,codigo_licencia',
                                      'domina', 'guia_registro,guia_licencia');
DROP TRIGGER IF EXISTS trg_rr27_domina ON domina;
CREATE CONSTRAINT TRIGGER trg_rr27_domina AFTER DELETE OR UPDATE ON domina
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-27', 'guia', 'num_registro_turistico,codigo_licencia',
                                      'domina', 'guia_registro,guia_licencia');

-- -----------------------------------------------------------------------------
-- RR-28: cada generador pertenece a exactamente un visitante, guía o institución.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr28_generador() RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_id integer;
    v_n  integer;
BEGIN
    IF TG_TABLE_NAME = 'generador' THEN
        v_id := NEW.id_generador;
    ELSIF TG_OP = 'DELETE' THEN
        v_id := OLD.id_generador;
    ELSE
        v_id := NEW.id_generador;
        -- si el UPDATE cambió el generador, también se revisa el anterior
        IF TG_OP = 'UPDATE' AND OLD.id_generador IS DISTINCT FROM NEW.id_generador AND OLD.id_generador IS NOT NULL THEN
            IF EXISTS (SELECT 1 FROM generador WHERE id_generador = OLD.id_generador)
               AND (SELECT (SELECT count(*) FROM visitante WHERE id_generador = OLD.id_generador)
                         + (SELECT count(*) FROM guia WHERE id_generador = OLD.id_generador)
                         + (SELECT count(*) FROM institucion WHERE id_generador = OLD.id_generador)) <> 1 THEN
                RAISE EXCEPTION 'RR-28: el generador % debe pertenecer a exactamente un visitante, guía o institución', OLD.id_generador
                    USING ERRCODE = 'check_violation';
            END IF;
        END IF;
    END IF;
    IF v_id IS NOT NULL AND EXISTS (SELECT 1 FROM generador WHERE id_generador = v_id) THEN
        SELECT (SELECT count(*) FROM visitante WHERE id_generador = v_id)
             + (SELECT count(*) FROM guia WHERE id_generador = v_id)
             + (SELECT count(*) FROM institucion WHERE id_generador = v_id) INTO v_n;
        IF v_n <> 1 THEN
            RAISE EXCEPTION 'RR-28: el generador % debe pertenecer a exactamente un visitante, guía o institución', v_id
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NULL;
END
$fn$;
DROP TRIGGER IF EXISTS trg_rr28_generador ON generador;
CREATE CONSTRAINT TRIGGER trg_rr28_generador AFTER INSERT OR UPDATE ON generador
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr28_generador();
DROP TRIGGER IF EXISTS trg_rr28_visitante ON visitante;
CREATE CONSTRAINT TRIGGER trg_rr28_visitante AFTER INSERT OR UPDATE OF id_generador OR DELETE ON visitante
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr28_generador();
DROP TRIGGER IF EXISTS trg_rr28_guia ON guia;
CREATE CONSTRAINT TRIGGER trg_rr28_guia AFTER INSERT OR UPDATE OF id_generador OR DELETE ON guia
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr28_generador();
DROP TRIGGER IF EXISTS trg_rr28_institucion ON institucion;
CREATE CONSTRAINT TRIGGER trg_rr28_institucion AFTER INSERT OR UPDATE OF id_generador OR DELETE ON institucion
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr28_generador();

-- -----------------------------------------------------------------------------
-- RR-29: cada validador pertenece a exactamente un comercio o guía.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr29_validador() RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_id integer;
    v_n  integer;
BEGIN
    IF TG_TABLE_NAME = 'validador' THEN
        v_id := NEW.id_validador;
    ELSIF TG_OP = 'DELETE' THEN
        v_id := OLD.id_validador;
    ELSE
        v_id := NEW.id_validador;
        IF TG_OP = 'UPDATE' AND OLD.id_validador IS DISTINCT FROM NEW.id_validador AND OLD.id_validador IS NOT NULL THEN
            IF EXISTS (SELECT 1 FROM validador WHERE id_validador = OLD.id_validador)
               AND (SELECT (SELECT count(*) FROM comercio WHERE id_validador = OLD.id_validador)
                         + (SELECT count(*) FROM guia WHERE id_validador = OLD.id_validador)) <> 1 THEN
                RAISE EXCEPTION 'RR-29: el validador % debe pertenecer a exactamente un comercio o guía', OLD.id_validador
                    USING ERRCODE = 'check_violation';
            END IF;
        END IF;
    END IF;
    IF v_id IS NOT NULL AND EXISTS (SELECT 1 FROM validador WHERE id_validador = v_id) THEN
        SELECT (SELECT count(*) FROM comercio WHERE id_validador = v_id)
             + (SELECT count(*) FROM guia WHERE id_validador = v_id) INTO v_n;
        IF v_n <> 1 THEN
            RAISE EXCEPTION 'RR-29: el validador % debe pertenecer a exactamente un comercio o guía', v_id
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NULL;
END
$fn$;
DROP TRIGGER IF EXISTS trg_rr29_validador ON validador;
CREATE CONSTRAINT TRIGGER trg_rr29_validador AFTER INSERT OR UPDATE ON validador
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr29_validador();
DROP TRIGGER IF EXISTS trg_rr29_comercio ON comercio;
CREATE CONSTRAINT TRIGGER trg_rr29_comercio AFTER INSERT OR UPDATE OF id_validador OR DELETE ON comercio
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr29_validador();
DROP TRIGGER IF EXISTS trg_rr29_guia ON guia;
CREATE CONSTRAINT TRIGGER trg_rr29_guia AFTER INSERT OR UPDATE OF id_validador OR DELETE ON guia
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr29_validador();

-- -----------------------------------------------------------------------------
-- RR-32: toda experiencia incluye al menos un hito o integra al menos un servicio.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr32_experiencia_contenido() RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_t text; v_f date;
BEGIN
    IF TG_TABLE_NAME = 'experiencia' THEN
        v_t := NEW.titulo; v_f := NEW.fecha_activacion;
    ELSE
        v_t := OLD.exp_titulo; v_f := OLD.exp_fecha_activacion;
    END IF;
    IF EXISTS (SELECT 1 FROM experiencia WHERE (titulo, fecha_activacion) = (v_t, v_f))
       AND NOT EXISTS (SELECT 1 FROM incluye WHERE (exp_titulo, exp_fecha_activacion) = (v_t, v_f))
       AND NOT EXISTS (SELECT 1 FROM integra WHERE (exp_titulo, exp_fecha_activacion) = (v_t, v_f)) THEN
        RAISE EXCEPTION 'RR-32: la experiencia "%" debe incluir al menos un hito o un servicio', v_t
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NULL;
END
$fn$;
DROP TRIGGER IF EXISTS trg_rr32_experiencia ON experiencia;
CREATE CONSTRAINT TRIGGER trg_rr32_experiencia AFTER INSERT OR UPDATE ON experiencia
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr32_experiencia_contenido();
DROP TRIGGER IF EXISTS trg_rr32_incluye ON incluye;
CREATE CONSTRAINT TRIGGER trg_rr32_incluye AFTER DELETE OR UPDATE ON incluye
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr32_experiencia_contenido();
DROP TRIGGER IF EXISTS trg_rr32_integra ON integra;
CREATE CONSTRAINT TRIGGER trg_rr32_integra AFTER DELETE OR UPDATE ON integra
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr32_experiencia_contenido();

-- -----------------------------------------------------------------------------
-- RR-33: los hitos que incluye una experiencia forman parte de su ruta.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr33_hitos_de_la_ruta() RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_n integer;
    j   jsonb := CASE WHEN TG_OP = 'DELETE' THEN to_jsonb(OLD) ELSE to_jsonb(NEW) END;
BEGIN
    SELECT count(*) INTO v_n
      FROM incluye i
      JOIN experiencia e ON (e.titulo, e.fecha_activacion) = (i.exp_titulo, i.exp_fecha_activacion)
     WHERE NOT EXISTS (SELECT 1 FROM incluye_hito ih
                        WHERE (ih.ruta_estado, ih.ruta_municipio, ih.ruta_nombre) = (e.ruta_estado, e.ruta_municipio, e.ruta_nombre)
                          AND (ih.hito_estado, ih.hito_municipio, ih.hito_parroquia, ih.hito_nombre) =
                              (i.hito_estado, i.hito_municipio, i.hito_parroquia, i.hito_nombre))
       AND CASE TG_TABLE_NAME
             WHEN 'incluye'      THEN (i.exp_titulo, i.hito_estado, i.hito_municipio, i.hito_parroquia, i.hito_nombre) =
                                      (j->>'exp_titulo', j->>'hito_estado', j->>'hito_municipio', j->>'hito_parroquia', j->>'hito_nombre')
                                      AND i.exp_fecha_activacion = (j->>'exp_fecha_activacion')::date
             WHEN 'experiencia'  THEN (e.titulo, e.fecha_activacion) = (j->>'titulo', (j->>'fecha_activacion')::date)
             ELSE (e.ruta_estado, e.ruta_municipio, e.ruta_nombre, i.hito_estado, i.hito_municipio, i.hito_parroquia, i.hito_nombre) =
                  (j->>'ruta_estado', j->>'ruta_municipio', j->>'ruta_nombre', j->>'hito_estado', j->>'hito_municipio', j->>'hito_parroquia', j->>'hito_nombre')
           END;
    IF v_n > 0 THEN
        RAISE EXCEPTION 'RR-33: los hitos que incluye una experiencia deben formar parte de la ruta sobre la que transcurre'
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NULL;
END
$fn$;
DROP TRIGGER IF EXISTS trg_rr33_incluye ON incluye;
CREATE CONSTRAINT TRIGGER trg_rr33_incluye AFTER INSERT OR UPDATE ON incluye
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr33_hitos_de_la_ruta();
DROP TRIGGER IF EXISTS trg_rr33_experiencia ON experiencia;
CREATE CONSTRAINT TRIGGER trg_rr33_experiencia AFTER INSERT OR UPDATE OF ruta_estado, ruta_municipio, ruta_nombre ON experiencia
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr33_hitos_de_la_ruta();
DROP TRIGGER IF EXISTS trg_rr33_incluye_hito ON incluye_hito;
CREATE CONSTRAINT TRIGGER trg_rr33_incluye_hito AFTER DELETE OR UPDATE ON incluye_hito
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr33_hitos_de_la_ruta();

-- -----------------------------------------------------------------------------
-- RR-36 y RR-37: el canje de una credencial ocurre dentro del horario autorizado.
--   · Credencial de hito: dentro de una franja de horario_visita del día de la
--     semana del canje (RR-36).
--   · Credencial de servicio: dentro del horario de atención del comercio (RR-37).
--   La misma fecha de la visita la exige el CHECK ck_credencial_fecha_canje.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr36_rr37_canje_en_horario() RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_dia text;
BEGIN
    IF NEW.fecha_hora_canje IS NULL THEN
        RETURN NEW;
    END IF;
    IF NEW.hito_nombre IS NOT NULL THEN
        v_dia := (ARRAY['lunes','martes','miércoles','jueves','viernes','sábado','domingo'])[extract(isodow FROM NEW.fecha_hora_canje)::int];
        IF NOT EXISTS (SELECT 1 FROM horario_visita f
                        WHERE (f.hito_estado, f.hito_municipio, f.hito_parroquia, f.hito_nombre) =
                              (NEW.hito_estado, NEW.hito_municipio, NEW.hito_parroquia, NEW.hito_nombre)
                          AND f.dia_semana = v_dia
                          AND NEW.fecha_hora_canje::time BETWEEN f.hora_apertura AND f.hora_cierre) THEN
            RAISE EXCEPTION 'RR-36: el canje (%) está fuera del horario de visita del hito', NEW.fecha_hora_canje
                USING ERRCODE = 'check_violation';
        END IF;
    ELSE
        IF NOT EXISTS (SELECT 1 FROM comercio m
                        WHERE m.rif = NEW.rif_comercio
                          AND NEW.fecha_hora_canje::time BETWEEN m.hora_apertura AND m.hora_cierre) THEN
            RAISE EXCEPTION 'RR-37: el canje (%) está fuera del horario de atención del comercio', NEW.fecha_hora_canje
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NEW;
END
$fn$;
DROP TRIGGER IF EXISTS trg_rr36_rr37_credencial ON credencial;
CREATE TRIGGER trg_rr36_rr37_credencial BEFORE INSERT OR UPDATE ON credencial
    FOR EACH ROW EXECUTE FUNCTION fn_rr36_rr37_canje_en_horario();

-- -----------------------------------------------------------------------------
-- RR-47, RR-48 y RR-49: un visitante solo evalúa una ruta que realizó (RR-47) o
-- un hito por el que registró su paso (RR-48) en o antes de la fecha de emisión;
-- verificacion_recorrido es verdadera si y solo si existe ese respaldo (RR-49),
-- por lo que el trigger la calcula.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr47_rr48_rr49_evaluacion() RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_fecha date := COALESCE(NEW.fecha_emision, CURRENT_DATE);
    v_respaldo boolean;
BEGIN
    IF NEW.ruta_nombre IS NOT NULL THEN
        SELECT EXISTS (SELECT 1 FROM realiza_fecha_hora f
                        WHERE (f.tipo_doc_visitante, f.num_doc_visitante) = (NEW.tipo_doc_visitante, NEW.num_doc_visitante)
                          AND (f.ruta_estado, f.ruta_municipio, f.ruta_nombre) = (NEW.ruta_estado, NEW.ruta_municipio, NEW.ruta_nombre)
                          AND f.fecha_hora::date <= v_fecha) INTO v_respaldo;
        IF NOT v_respaldo THEN
            RAISE EXCEPTION 'RR-47: el visitante no ha realizado la ruta antes de la fecha de emisión de la evaluación'
                USING ERRCODE = 'check_violation';
        END IF;
    ELSE
        SELECT EXISTS (SELECT 1 FROM registra_fecha_hora f
                        WHERE (f.tipo_doc_visitante, f.num_doc_visitante) = (NEW.tipo_doc_visitante, NEW.num_doc_visitante)
                          AND (f.hito_estado, f.hito_municipio, f.hito_parroquia, f.hito_nombre) =
                              (NEW.hito_estado, NEW.hito_municipio, NEW.hito_parroquia, NEW.hito_nombre)
                          AND f.fecha_hora::date <= v_fecha) INTO v_respaldo;
        IF NOT v_respaldo THEN
            RAISE EXCEPTION 'RR-48: el visitante no registró su paso por el hito antes de la fecha de emisión de la evaluación'
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    NEW.verificacion_recorrido := v_respaldo;   -- RR-49 (derivado)
    RETURN NEW;
END
$fn$;
DROP TRIGGER IF EXISTS trg_rr47_rr48_rr49_evaluacion ON evaluacion;
CREATE TRIGGER trg_rr47_rr48_rr49_evaluacion BEFORE INSERT OR UPDATE ON evaluacion
    FOR EACH ROW EXECUTE FUNCTION fn_rr47_rr48_rr49_evaluacion();

-- -----------------------------------------------------------------------------
-- Procedimiento: canjear una credencial (una sola vez, en su fecha y horario).
-- Los triggers RR-36/RR-37 y los CHECK RR-35 validan el horario y la fecha.
-- Autor: Luis · RR-35, RR-36, RR-37
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_canjear_credencial(p_codigo varchar, p_momento timestamp DEFAULT now())
LANGUAGE plpgsql AS $sp$
DECLARE
    v_estado varchar;
BEGIN
    SELECT estado INTO v_estado FROM credencial WHERE codigo_verificacion = p_codigo FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'La credencial % no existe', p_codigo;
    END IF;
    IF v_estado <> 'emitido' THEN
        RAISE EXCEPTION 'La credencial % no se puede canjear: su estado es %', p_codigo, v_estado;
    END IF;
    UPDATE credencial SET estado = 'canjeado', fecha_hora_canje = p_momento WHERE codigo_verificacion = p_codigo;
END
$sp$;

-- -----------------------------------------------------------------------------
-- Procedimiento: un visitante evalúa una ruta o un hito (el trigger RR-47/48/49
-- comprueba el recorrido previo y calcula la marca de verificación).
-- Autor: Luis · RR-45, RR-46, RR-47, RR-48
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_registrar_evaluacion(p_codigo varchar, p_tipo_doc varchar, p_num_doc varchar,
                                                    p_calificacion smallint, p_seguridad smallint, p_opinion text,
                                                    p_ruta_estado varchar DEFAULT NULL, p_ruta_municipio varchar DEFAULT NULL, p_ruta varchar DEFAULT NULL,
                                                    p_hito_estado varchar DEFAULT NULL, p_hito_municipio varchar DEFAULT NULL,
                                                    p_hito_parroquia varchar DEFAULT NULL, p_hito varchar DEFAULT NULL)
LANGUAGE plpgsql AS $sp$
BEGIN
    INSERT INTO evaluacion (codigo_resena, calificacion, indice_seguridad, fecha_emision, opinion, verificacion_recorrido,
                            tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre,
                            hito_estado, hito_municipio, hito_parroquia, hito_nombre)
    VALUES (p_codigo, p_calificacion, p_seguridad, CURRENT_DATE, p_opinion, false,
            p_tipo_doc, p_num_doc, p_ruta_estado, p_ruta_municipio, p_ruta,
            p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito);
END
$sp$;
*/
