-- =============================================================================
--  RutasVenezuela · Integridad: triggers, procedimientos y funciones
--  Autor: Luis
--  Reglas: RR-27, RR-28, RR-29, RR-32, RR-33, RR-36, RR-37, RR-47, RR-48, RR-49
--  PostgreSQL 16 · lenguaje PL/pgSQL
-- =============================================================================

-- -----------------------------------------------------------------------------
-- RR-27: todo guía domina al menos un idioma.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION validar_rr27_guia_idioma()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_registro guia.num_registro_turistico%TYPE;
    v_licencia guia.codigo_licencia%TYPE;
    v_idiomas  INTEGER;
BEGIN
    IF TG_TABLE_NAME = 'guia' THEN
        v_registro := NEW.num_registro_turistico;
        v_licencia := NEW.codigo_licencia;
    ELSE
        v_registro := OLD.guia_registro;
        v_licencia := OLD.guia_licencia;
    END IF;

    -- Solo valida si el guía sigue existiendo al momento del COMMIT
    IF EXISTS (
        SELECT 1
          FROM guia
         WHERE num_registro_turistico = v_registro
           AND codigo_licencia = v_licencia
    ) THEN
        SELECT COUNT(*)
          INTO v_idiomas
          FROM domina
         WHERE guia_registro = v_registro
           AND guia_licencia = v_licencia;

        IF v_idiomas < 1 THEN
            RAISE EXCEPTION 'RR-27: el guía (% / %) debe dominar al menos un idioma',
                v_registro, v_licencia
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_rr27_guia ON guia;
CREATE CONSTRAINT TRIGGER trg_rr27_guia
    AFTER INSERT OR UPDATE ON guia
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr27_guia_idioma();

DROP TRIGGER IF EXISTS trg_rr27_domina ON domina;
CREATE CONSTRAINT TRIGGER trg_rr27_domina
    AFTER DELETE OR UPDATE ON domina
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr27_guia_idioma();

-- -----------------------------------------------------------------------------
-- RR-28: cada generador pertenece a exactamente un visitante, guía o institución.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION validar_rr28_generador()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_ids      INTEGER[] := ARRAY[]::INTEGER[];
    v_id_gen   INTEGER;
    v_duenos   INTEGER;
BEGIN
    IF TG_TABLE_NAME = 'generador' THEN
        v_ids := ARRAY[NEW.id_generador];
    ELSIF TG_OP = 'DELETE' THEN
        v_ids := ARRAY[OLD.id_generador];
    ELSIF TG_OP = 'INSERT' THEN
        v_ids := ARRAY[NEW.id_generador];
    ELSE
        -- UPDATE en visitante, guia o institucion: revisar tanto el nuevo como el anterior
        v_ids := ARRAY[NEW.id_generador];
        IF OLD.id_generador IS DISTINCT FROM NEW.id_generador THEN
            v_ids := array_append(v_ids, OLD.id_generador);
        END IF;
    END IF;

    FOREACH v_id_gen IN ARRAY v_ids LOOP
        IF v_id_gen IS NOT NULL AND EXISTS (
            SELECT 1 FROM generador WHERE id_generador = v_id_gen
        ) THEN
            SELECT
                (SELECT COUNT(*) FROM visitante   WHERE id_generador = v_id_gen) +
                (SELECT COUNT(*) FROM guia        WHERE id_generador = v_id_gen) +
                (SELECT COUNT(*) FROM institucion WHERE id_generador = v_id_gen)
            INTO v_duenos;

            IF v_duenos <> 1 THEN
                RAISE EXCEPTION 'RR-28: el generador % debe pertenecer a exactamente un visitante, guía o institución (dueños encontrados: %)',
                    v_id_gen, v_duenos
                    USING ERRCODE = 'check_violation';
            END IF;
        END IF;
    END LOOP;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_rr28_generador ON generador;
CREATE CONSTRAINT TRIGGER trg_rr28_generador
    AFTER INSERT OR UPDATE ON generador
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr28_generador();

DROP TRIGGER IF EXISTS trg_rr28_visitante ON visitante;
CREATE CONSTRAINT TRIGGER trg_rr28_visitante
    AFTER INSERT OR UPDATE OF id_generador OR DELETE ON visitante
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr28_generador();

DROP TRIGGER IF EXISTS trg_rr28_guia ON guia;
CREATE CONSTRAINT TRIGGER trg_rr28_guia
    AFTER INSERT OR UPDATE OF id_generador OR DELETE ON guia
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr28_generador();

DROP TRIGGER IF EXISTS trg_rr28_institucion ON institucion;
CREATE CONSTRAINT TRIGGER trg_rr28_institucion
    AFTER INSERT OR UPDATE OF id_generador OR DELETE ON institucion
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr28_generador();

-- -----------------------------------------------------------------------------
-- RR-29: cada validador pertenece a exactamente un comercio o guía.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION validar_rr29_validador()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_ids    INTEGER[] := ARRAY[]::INTEGER[];
    v_id_val INTEGER;
    v_duenos INTEGER;
BEGIN
    IF TG_TABLE_NAME = 'validador' THEN
        v_ids := ARRAY[NEW.id_validador];
    ELSIF TG_OP = 'DELETE' THEN
        v_ids := ARRAY[OLD.id_validador];
    ELSIF TG_OP = 'INSERT' THEN
        v_ids := ARRAY[NEW.id_validador];
    ELSE
        v_ids := ARRAY[NEW.id_validador];
        IF OLD.id_validador IS DISTINCT FROM NEW.id_validador THEN
            v_ids := array_append(v_ids, OLD.id_validador);
        END IF;
    END IF;

    FOREACH v_id_val IN ARRAY v_ids LOOP
        IF v_id_val IS NOT NULL AND EXISTS (
            SELECT 1 FROM validador WHERE id_validador = v_id_val
        ) THEN
            SELECT
                (SELECT COUNT(*) FROM comercio WHERE id_validador = v_id_val) +
                (SELECT COUNT(*) FROM guia     WHERE id_validador = v_id_val)
            INTO v_duenos;

            IF v_duenos <> 1 THEN
                RAISE EXCEPTION 'RR-29: el validador % debe pertenecer a exactamente un comercio o guía (dueños encontrados: %)',
                    v_id_val, v_duenos
                    USING ERRCODE = 'check_violation';
            END IF;
        END IF;
    END LOOP;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_rr29_validador ON validador;
CREATE CONSTRAINT TRIGGER trg_rr29_validador
    AFTER INSERT OR UPDATE ON validador
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr29_validador();

DROP TRIGGER IF EXISTS trg_rr29_comercio ON comercio;
CREATE CONSTRAINT TRIGGER trg_rr29_comercio
    AFTER INSERT OR UPDATE OF id_validador OR DELETE ON comercio
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr29_validador();

DROP TRIGGER IF EXISTS trg_rr29_guia ON guia;
CREATE CONSTRAINT TRIGGER trg_rr29_guia
    AFTER INSERT OR UPDATE OF id_validador OR DELETE ON guia
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr29_validador();

-- -----------------------------------------------------------------------------
-- RR-32: toda experiencia incluye al menos un hito o integra al menos un servicio.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION validar_rr32_experiencia_contenido()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_titulo experiencia.titulo%TYPE;
    v_fecha  experiencia.fecha_activacion%TYPE;
    v_total  INTEGER;
BEGIN
    IF TG_TABLE_NAME = 'experiencia' THEN
        v_titulo := NEW.titulo;
        v_fecha  := NEW.fecha_activacion;
    ELSE
        v_titulo := OLD.exp_titulo;
        v_fecha  := OLD.exp_fecha_activacion;
    END IF;

    IF EXISTS (
        SELECT 1
          FROM experiencia
         WHERE titulo = v_titulo
           AND fecha_activacion = v_fecha
    ) THEN
        SELECT
            (SELECT COUNT(*) FROM incluye WHERE exp_titulo = v_titulo AND exp_fecha_activacion = v_fecha) +
            (SELECT COUNT(*) FROM integra WHERE exp_titulo = v_titulo AND exp_fecha_activacion = v_fecha)
        INTO v_total;

        IF v_total < 1 THEN
            RAISE EXCEPTION 'RR-32: la experiencia "%" (%) debe incluir al menos un hito o integrar al menos un servicio',
                v_titulo, v_fecha
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_rr32_experiencia ON experiencia;
CREATE CONSTRAINT TRIGGER trg_rr32_experiencia
    AFTER INSERT OR UPDATE ON experiencia
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr32_experiencia_contenido();

DROP TRIGGER IF EXISTS trg_rr32_incluye ON incluye;
CREATE CONSTRAINT TRIGGER trg_rr32_incluye
    AFTER DELETE OR UPDATE ON incluye
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr32_experiencia_contenido();

DROP TRIGGER IF EXISTS trg_rr32_integra ON integra;
CREATE CONSTRAINT TRIGGER trg_rr32_integra
    AFTER DELETE OR UPDATE ON integra
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr32_experiencia_contenido();

-- -----------------------------------------------------------------------------
-- RR-33: los hitos que incluye una experiencia forman parte de su ruta.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION validar_rr33_hitos_de_ruta()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_inconsistencias INTEGER := 0;
BEGIN
    IF TG_TABLE_NAME = 'incluye' THEN
        -- Verificar que el hito recién asociado pertenezca a la ruta de su experiencia
        SELECT COUNT(*)
          INTO v_inconsistencias
          FROM incluye i
          JOIN experiencia e
            ON e.titulo = i.exp_titulo
           AND e.fecha_activacion = i.exp_fecha_activacion
         WHERE i.exp_titulo = NEW.exp_titulo
           AND i.exp_fecha_activacion = NEW.exp_fecha_activacion
           AND i.hito_estado = NEW.hito_estado
           AND i.hito_municipio = NEW.hito_municipio
           AND i.hito_parroquia = NEW.hito_parroquia
           AND i.hito_nombre = NEW.hito_nombre
           AND NOT EXISTS (
               SELECT 1
                 FROM incluye_hito ih
                WHERE ih.ruta_estado = e.ruta_estado
                  AND ih.ruta_municipio = e.ruta_municipio
                  AND ih.ruta_nombre = e.ruta_nombre
                  AND ih.hito_estado = i.hito_estado
                  AND ih.hito_municipio = i.hito_municipio
                  AND ih.hito_parroquia = i.hito_parroquia
                  AND ih.hito_nombre = i.hito_nombre
           );

    ELSIF TG_TABLE_NAME = 'experiencia' THEN
        -- Si cambió la ruta de la experiencia, todos sus hitos incluidos deben seguir perteneciendo a ella
        SELECT COUNT(*)
          INTO v_inconsistencias
          FROM incluye i
         WHERE i.exp_titulo = NEW.titulo
           AND i.exp_fecha_activacion = NEW.fecha_activacion
           AND NOT EXISTS (
               SELECT 1
                 FROM incluye_hito ih
                WHERE ih.ruta_estado = NEW.ruta_estado
                  AND ih.ruta_municipio = NEW.ruta_municipio
                  AND ih.ruta_nombre = NEW.ruta_nombre
                  AND ih.hito_estado = i.hito_estado
                  AND ih.hito_municipio = i.hito_municipio
                  AND ih.hito_parroquia = i.hito_parroquia
                  AND ih.hito_nombre = i.hito_nombre
           );

    ELSIF TG_TABLE_NAME = 'incluye_hito' THEN
        -- Si se quitó o modificó un hito de una ruta, ninguna experiencia sobre esa ruta puede seguir incluyéndolo
        SELECT COUNT(*)
          INTO v_inconsistencias
          FROM experiencia e
          JOIN incluye i
            ON i.exp_titulo = e.titulo
           AND i.exp_fecha_activacion = e.fecha_activacion
         WHERE e.ruta_estado = OLD.ruta_estado
           AND e.ruta_municipio = OLD.ruta_municipio
           AND e.ruta_nombre = OLD.ruta_nombre
           AND i.hito_estado = OLD.hito_estado
           AND i.hito_municipio = OLD.hito_municipio
           AND i.hito_parroquia = OLD.hito_parroquia
           AND i.hito_nombre = OLD.hito_nombre
           AND NOT EXISTS (
               SELECT 1
                 FROM incluye_hito ih
                WHERE ih.ruta_estado = e.ruta_estado
                  AND ih.ruta_municipio = e.ruta_municipio
                  AND ih.ruta_nombre = e.ruta_nombre
                  AND ih.hito_estado = i.hito_estado
                  AND ih.hito_municipio = i.hito_municipio
                  AND ih.hito_parroquia = i.hito_parroquia
                  AND ih.hito_nombre = i.hito_nombre
           );
    END IF;

    IF v_inconsistencias > 0 THEN
        RAISE EXCEPTION 'RR-33: todo hito incluido en una experiencia debe formar parte de la ruta sobre la que transcurre'
            USING ERRCODE = 'check_violation';
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_rr33_incluye ON incluye;
CREATE CONSTRAINT TRIGGER trg_rr33_incluye
    AFTER INSERT OR UPDATE ON incluye
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr33_hitos_de_ruta();

DROP TRIGGER IF EXISTS trg_rr33_experiencia ON experiencia;
CREATE CONSTRAINT TRIGGER trg_rr33_experiencia
    AFTER INSERT OR UPDATE OF ruta_estado, ruta_municipio, ruta_nombre ON experiencia
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr33_hitos_de_ruta();

DROP TRIGGER IF EXISTS trg_rr33_incluye_hito ON incluye_hito;
CREATE CONSTRAINT TRIGGER trg_rr33_incluye_hito
    AFTER DELETE OR UPDATE ON incluye_hito
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr33_hitos_de_ruta();

-- -----------------------------------------------------------------------------
-- RR-36 y RR-37: el canje de una credencial ocurre dentro del horario autorizado.
--   · Credencial de hito: dentro de una franja de horario_visita del día de la
--     semana del canje (RR-36).
--   · Credencial de servicio: dentro del horario de atención del comercio (RR-37).
--   La misma fecha de la visita la exige el CHECK ck_credencial_fecha_canje.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION validar_rr36_rr37_horario_canje()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_dia_semana VARCHAR(15);
    v_hora_canje TIME;
    v_en_horario BOOLEAN;
BEGIN
    -- Si la credencial aún no ha sido canjeada, no aplica validación de horario
    IF NEW.fecha_hora_canje IS NULL THEN
        RETURN NEW;
    END IF;

    v_hora_canje := NEW.fecha_hora_canje::TIME;

    IF NEW.hito_nombre IS NOT NULL THEN
        v_dia_semana := CASE EXTRACT(ISODOW FROM NEW.fecha_hora_canje)::INTEGER
            WHEN 1 THEN 'lunes'
            WHEN 2 THEN 'martes'
            WHEN 3 THEN 'miércoles'
            WHEN 4 THEN 'jueves'
            WHEN 5 THEN 'viernes'
            WHEN 6 THEN 'sábado'
            WHEN 7 THEN 'domingo'
        END;

        SELECT EXISTS (
            SELECT 1
              FROM horario_visita hv
             WHERE hv.hito_estado = NEW.hito_estado
               AND hv.hito_municipio = NEW.hito_municipio
               AND hv.hito_parroquia = NEW.hito_parroquia
               AND hv.hito_nombre = NEW.hito_nombre
               AND hv.dia_semana = v_dia_semana
               AND v_hora_canje BETWEEN hv.hora_apertura AND hv.hora_cierre
        ) INTO v_en_horario;

        IF NOT v_en_horario THEN
            RAISE EXCEPTION 'RR-36: el canje (%) está fuera del horario de visita del hito "%" el día %',
                NEW.fecha_hora_canje, NEW.hito_nombre, v_dia_semana
                USING ERRCODE = 'check_violation';
        END IF;
    ELSE
        SELECT EXISTS (
            SELECT 1
              FROM comercio c
             WHERE c.rif = NEW.rif_comercio
               AND v_hora_canje BETWEEN c.hora_apertura AND c.hora_cierre
        ) INTO v_en_horario;

        IF NOT v_en_horario THEN
            RAISE EXCEPTION 'RR-37: el canje (%) está fuera del horario de atención del comercio %',
                NEW.fecha_hora_canje, NEW.rif_comercio
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_rr36_rr37_credencial ON credencial;
CREATE TRIGGER trg_rr36_rr37_credencial
    BEFORE INSERT OR UPDATE ON credencial
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr36_rr37_horario_canje();

-- -----------------------------------------------------------------------------
-- RR-47, RR-48 y RR-49: un visitante solo evalúa una ruta que realizó (RR-47) o
-- un hito por el que registró su paso (RR-48) en o antes de la fecha de emisión;
-- verificacion_recorrido es verdadera si y solo si existe ese respaldo (RR-49),
-- por lo que el trigger la calcula.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION validar_rr47_rr48_rr49_evaluacion()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_fecha_eval     DATE := COALESCE(NEW.fecha_emision, CURRENT_DATE);
    v_tiene_respaldo BOOLEAN := FALSE;
BEGIN
    IF NEW.ruta_nombre IS NOT NULL THEN
        SELECT EXISTS (
            SELECT 1
              FROM realiza_fecha_hora rf
             WHERE rf.tipo_doc_visitante = NEW.tipo_doc_visitante
               AND rf.num_doc_visitante = NEW.num_doc_visitante
               AND rf.ruta_estado = NEW.ruta_estado
               AND rf.ruta_municipio = NEW.ruta_municipio
               AND rf.ruta_nombre = NEW.ruta_nombre
               AND rf.fecha_hora::DATE <= v_fecha_eval
        ) INTO v_tiene_respaldo;

        IF NOT v_tiene_respaldo THEN
            RAISE EXCEPTION 'RR-47: el visitante (% %) no tiene un recorrido previo de la ruta "%" antes de %',
                NEW.tipo_doc_visitante, NEW.num_doc_visitante, NEW.ruta_nombre, v_fecha_eval
                USING ERRCODE = 'check_violation';
        END IF;
    ELSE
        SELECT EXISTS (
            SELECT 1
              FROM registra_fecha_hora rg
             WHERE rg.tipo_doc_visitante = NEW.tipo_doc_visitante
               AND rg.num_doc_visitante = NEW.num_doc_visitante
               AND rg.hito_estado = NEW.hito_estado
               AND rg.hito_municipio = NEW.hito_municipio
               AND rg.hito_parroquia = NEW.hito_parroquia
               AND rg.hito_nombre = NEW.hito_nombre
               AND rg.fecha_hora::DATE <= v_fecha_eval
        ) INTO v_tiene_respaldo;

        IF NOT v_tiene_respaldo THEN
            RAISE EXCEPTION 'RR-48: el visitante (% %) no registró su paso por el hito "%" antes de %',
                NEW.tipo_doc_visitante, NEW.num_doc_visitante, NEW.hito_nombre, v_fecha_eval
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    -- RR-49: atributo derivado del respaldo verificado
    NEW.verificacion_recorrido := v_tiene_respaldo;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_rr47_rr48_rr49_evaluacion ON evaluacion;
CREATE TRIGGER trg_rr47_rr48_rr49_evaluacion
    BEFORE INSERT OR UPDATE ON evaluacion
    FOR EACH ROW
    EXECUTE FUNCTION validar_rr47_rr48_rr49_evaluacion();

-- -----------------------------------------------------------------------------
-- Procedimiento: canjear una credencial (una sola vez, en su fecha y horario).
-- Los triggers RR-36/RR-37 y los CHECK RR-35 validan el horario y la fecha.
-- Autor: Luis · RR-35, RR-36, RR-37
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_canjear_credencial(
    p_codigo  VARCHAR,
    p_momento TIMESTAMP DEFAULT now()
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_estado_actual credencial.estado%TYPE;
BEGIN
    SELECT estado
      INTO v_estado_actual
      FROM credencial
     WHERE codigo_verificacion = p_codigo
       FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La credencial "%" no existe', p_codigo;
    END IF;

    IF v_estado_actual <> 'emitido' THEN
        RAISE EXCEPTION 'La credencial "%" no se puede canjear porque está en estado "%"',
            p_codigo, v_estado_actual;
    END IF;

    UPDATE credencial
       SET estado = 'canjeado',
           fecha_hora_canje = p_momento
     WHERE codigo_verificacion = p_codigo;
END;
$$;

-- -----------------------------------------------------------------------------
-- Procedimiento: un visitante evalúa una ruta o un hito (el trigger RR-47/48/49
-- comprueba el recorrido previo y calcula la marca de verificación).
-- Autor: Luis · RR-45, RR-46, RR-47, RR-48
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_registrar_evaluacion(
    p_codigo         VARCHAR,
    p_tipo_doc       VARCHAR,
    p_num_doc        VARCHAR,
    p_calificacion   SMALLINT,
    p_seguridad      SMALLINT,
    p_opinion        TEXT,
    p_ruta_estado    VARCHAR DEFAULT NULL,
    p_ruta_municipio VARCHAR DEFAULT NULL,
    p_ruta           VARCHAR DEFAULT NULL,
    p_hito_estado    VARCHAR DEFAULT NULL,
    p_hito_municipio VARCHAR DEFAULT NULL,
    p_hito_parroquia VARCHAR DEFAULT NULL,
    p_hito           VARCHAR DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO evaluacion (
        codigo_resena,
        calificacion,
        indice_seguridad,
        fecha_emision,
        opinion,
        verificacion_recorrido,
        tipo_doc_visitante,
        num_doc_visitante,
        ruta_estado,
        ruta_municipio,
        ruta_nombre,
        hito_estado,
        hito_municipio,
        hito_parroquia,
        hito_nombre
    )
    VALUES (
        p_codigo,
        p_calificacion,
        p_seguridad,
        CURRENT_DATE,
        p_opinion,
        FALSE,
        p_tipo_doc,
        p_num_doc,
        p_ruta_estado,
        p_ruta_municipio,
        p_ruta,
        p_hito_estado,
        p_hito_municipio,
        p_hito_parroquia,
        p_hito
    );
END;
$$;
