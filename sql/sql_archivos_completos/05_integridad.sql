-- =============================================================================
--  RutasVenezuela · Integridad, Triggers, Vistas, Funciones, Procedimientos y
--  Cursores en PL/pgSQL (PostgreSQL 16)
--
--  Cumple los lineamientos de codificación del curso:
--    · Bloques estructurados PL/pgSQL (DECLARE / BEGIN / EXCEPTION / END)
--    · Una variable declarada por línea, con nombres mnemónicos
--    · Uso de %TYPE y %ROWTYPE acoplados al esquema
--    · Manejo explícito de excepciones (NO_DATA_FOUND, unique_violation, etc.)
--    · Cursor explícito con OPEN, FETCH, EXIT WHEN NOT FOUND, WHERE CURRENT OF y CLOSE
--
--  Autores y reglas:
--    Mauricio : RR-01, RR-02, RR-07, RR-08, RR-09, RR-42, RR-44
--    Carlota  : RR-12, RR-13, RR-14, RR-15, RR-17, RR-18, RR-19, RR-20, RR-21,
--               RR-22, RR-24, RR-50
--    Luis     : RR-27, RR-28, RR-29, RR-32, RR-33, RR-36, RR-37, RR-47, RR-48,
--               RR-49
-- =============================================================================

-- =============================================================================
-- SECCIÓN 1 · MÓDULOS DE MAURICIO (Territorio, Patrimonio y RA, Incidencias)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Función genérica de cardinalidad mínima ("al menos uno") para triggers diferidos
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_exigir_minimo()
RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_regla          text   := TG_ARGV[0];
    v_tabla_padre    text   := TG_ARGV[1];
    v_cols_padre     text[] := string_to_array(TG_ARGV[2], ',');
    v_tabla_hija     text   := TG_ARGV[3];
    v_cols_hija      text[] := string_to_array(TG_ARGV[4], ',');
    v_fila_json      jsonb;
    v_condicion_hija text;
    v_condicion_pad  text;
    v_existe         boolean;
BEGIN
    IF TG_TABLE_NAME = v_tabla_padre THEN
        v_fila_json := to_jsonb(NEW);
        v_condicion_hija := (
            SELECT string_agg(format('%I = %L', col_hija, v_fila_json ->> col_padre), ' AND ')
              FROM unnest(v_cols_hija, v_cols_padre) AS cols(col_hija, col_padre)
        );
        EXECUTE format('SELECT EXISTS (SELECT 1 FROM %I WHERE %s)', v_tabla_hija, v_condicion_hija)
           INTO v_existe;
        IF NOT v_existe THEN
            RAISE EXCEPTION '%: cada fila de % debe tener al menos una fila en %',
                v_regla, v_tabla_padre, v_tabla_hija
                USING ERRCODE = 'check_violation';
        END IF;
    ELSE
        v_fila_json := to_jsonb(OLD);
        v_condicion_pad := (
            SELECT string_agg(format('%I = %L', col_padre, v_fila_json ->> col_hija), ' AND ')
              FROM unnest(v_cols_hija, v_cols_padre) AS cols(col_hija, col_padre)
        );
        EXECUTE format('SELECT EXISTS (SELECT 1 FROM %I WHERE %s)', v_tabla_padre, v_condicion_pad)
           INTO v_existe;
        IF v_existe THEN
            v_condicion_hija := (
                SELECT string_agg(format('%I = %L', col_hija, v_fila_json ->> col_hija), ' AND ')
                  FROM unnest(v_cols_hija) AS cols(col_hija)
            );
            EXECUTE format('SELECT EXISTS (SELECT 1 FROM %I WHERE %s)', v_tabla_hija, v_condicion_hija)
               INTO v_existe;
            IF NOT v_existe THEN
                RAISE EXCEPTION '%: cada fila de % debe conservar al menos una fila en %',
                    v_regla, v_tabla_padre, v_tabla_hija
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
CREATE CONSTRAINT TRIGGER trg_rr01_estado
    AFTER INSERT OR UPDATE ON estado
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-01', 'estado', 'nombre', 'municipio', 'nombre_estado');

DROP TRIGGER IF EXISTS trg_rr01_municipio ON municipio;
CREATE CONSTRAINT TRIGGER trg_rr01_municipio
    AFTER DELETE OR UPDATE ON municipio
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-01', 'estado', 'nombre', 'municipio', 'nombre_estado');

-- -----------------------------------------------------------------------------
-- RR-02: todo municipio tiene al menos una parroquia.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr02_municipio ON municipio;
CREATE CONSTRAINT TRIGGER trg_rr02_municipio
    AFTER INSERT OR UPDATE ON municipio
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-02', 'municipio', 'nombre_estado,nombre', 'parroquia', 'nombre_estado,nombre_municipio');

DROP TRIGGER IF EXISTS trg_rr02_parroquia ON parroquia;
CREATE CONSTRAINT TRIGGER trg_rr02_parroquia
    AFTER DELETE OR UPDATE ON parroquia
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-02', 'municipio', 'nombre_estado,nombre', 'parroquia', 'nombre_estado,nombre_municipio');

-- -----------------------------------------------------------------------------
-- RR-07: todo hito pertenece a al menos una categoría.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr07_hito ON hito;
CREATE CONSTRAINT TRIGGER trg_rr07_hito
    AFTER INSERT OR UPDATE ON hito
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-07', 'hito', 'nombre_estado,nombre_municipio,nombre_parroquia,nombre',
                                      'clasificado_en', 'hito_estado,hito_municipio,hito_parroquia,hito_nombre');

DROP TRIGGER IF EXISTS trg_rr07_clasificado_en ON clasificado_en;
CREATE CONSTRAINT TRIGGER trg_rr07_clasificado_en
    AFTER DELETE OR UPDATE ON clasificado_en
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-07', 'hito', 'nombre_estado,nombre_municipio,nombre_parroquia,nombre',
                                      'clasificado_en', 'hito_estado,hito_municipio,hito_parroquia,hito_nombre');

-- -----------------------------------------------------------------------------
-- RR-08: todo evento se programa en al menos un hito.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr08_evento ON evento;
CREATE CONSTRAINT TRIGGER trg_rr08_evento
    AFTER INSERT OR UPDATE ON evento
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-08', 'evento', 'nombre', 'programa', 'nombre_evento');

DROP TRIGGER IF EXISTS trg_rr08_programa ON programa;
CREATE CONSTRAINT TRIGGER trg_rr08_programa
    AFTER DELETE OR UPDATE ON programa
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-08', 'evento', 'nombre', 'programa', 'nombre_evento');

-- -----------------------------------------------------------------------------
-- RR-09: todo paso registrado en un hito tiene al menos una fecha y hora.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr09_registra ON registra;
CREATE CONSTRAINT TRIGGER trg_rr09_registra
    AFTER INSERT OR UPDATE ON registra
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-09', 'registra',
        'tipo_doc_visitante,num_doc_visitante,hito_estado,hito_municipio,hito_parroquia,hito_nombre',
        'registra_fecha_hora',
        'tipo_doc_visitante,num_doc_visitante,hito_estado,hito_municipio,hito_parroquia,hito_nombre');

DROP TRIGGER IF EXISTS trg_rr09_registra_fecha_hora ON registra_fecha_hora;
CREATE CONSTRAINT TRIGGER trg_rr09_registra_fecha_hora
    AFTER DELETE OR UPDATE ON registra_fecha_hora
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-09', 'registra',
        'tipo_doc_visitante,num_doc_visitante,hito_estado,hito_municipio,hito_parroquia,hito_nombre',
        'registra_fecha_hora',
        'tipo_doc_visitante,num_doc_visitante,hito_estado,hito_municipio,hito_parroquia,hito_nombre');

-- -----------------------------------------------------------------------------
-- RR-42: una incidencia generada por un visitante o un guía está en estado
--        'preliminar' si y solo si aún no la verificó una institución.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr42_incidencia_preliminar()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $fn$
DECLARE
    v_es_visitante_o_guia boolean;
BEGIN
    SELECT EXISTS (SELECT 1 FROM visitante WHERE id_generador = NEW.id_generador)
        OR EXISTS (SELECT 1 FROM guia WHERE id_generador = NEW.id_generador)
      INTO v_es_visitante_o_guia;

    IF v_es_visitante_o_guia THEN
        IF (NEW.estado = 'preliminar') <> (NEW.rif_verifica IS NULL) THEN
            RAISE EXCEPTION 'RR-42: la incidencia de un visitante o guía es preliminar si y solo si no tiene institución que la verifique'
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NEW;
END
$fn$;

DROP TRIGGER IF EXISTS trg_rr42_incidencia ON incidencia;
CREATE TRIGGER trg_rr42_incidencia
    BEFORE INSERT OR UPDATE ON incidencia
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr42_incidencia_preliminar();

-- -----------------------------------------------------------------------------
-- RR-44: una incidencia solo está activa mientras no se haya superado su fecha
--        estimada de resolución o, si tiene prórroga, la fecha de la prórroga.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr44_incidencia_vigente()
RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_fecha_limite incidencia.fecha_estimada_resolucion%TYPE;
BEGIN
    IF NEW.estado = 'activo'
       AND (TG_OP = 'INSERT'
            OR OLD.estado IS DISTINCT FROM NEW.estado
            OR OLD.fecha_estimada_resolucion IS DISTINCT FROM NEW.fecha_estimada_resolucion
            OR OLD.fecha_prorroga IS DISTINCT FROM NEW.fecha_prorroga) THEN
        v_fecha_limite := COALESCE(NEW.fecha_prorroga, NEW.fecha_estimada_resolucion);
        IF v_fecha_limite IS NULL OR CURRENT_DATE > v_fecha_limite THEN
            RAISE EXCEPTION 'RR-44: la incidencia no puede estar activa: superó su fecha estimada de resolución sin prórroga vigente'
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NEW;
END
$fn$;

DROP TRIGGER IF EXISTS trg_rr44_incidencia ON incidencia;
CREATE TRIGGER trg_rr44_incidencia
    BEFORE INSERT OR UPDATE ON incidencia
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr44_incidencia_vigente();

-- Vista RR-44: incidencias activas vigentes al día de hoy (CURRENT_DATE).
-- Autor: Mauricio · RR-44
CREATE OR REPLACE VIEW vw_incidencias_vigentes AS
SELECT i.numero_reporte,
       i.fecha_hora_deteccion,
       i.fecha_estimada_resolucion,
       i.fecha_prorroga,
       i.narrativa,
       i.estado,
       i.severidad,
       i.hito_estado,
       i.hito_municipio,
       i.hito_parroquia,
       i.hito_nombre,
       i.via_estado,
       i.via_municipio,
       i.via_nombre
  FROM incidencia i
 WHERE i.estado = 'activo'
   AND CURRENT_DATE <= COALESCE(i.fecha_prorroga, i.fecha_estimada_resolucion);

-- Vista RR-44: incidencias activas que ya superaron su plazo de resolución.
-- Autor: Mauricio · RR-44
CREATE OR REPLACE VIEW v_incidencia_vencida AS
SELECT i.numero_reporte,
       i.fecha_hora_deteccion,
       i.fecha_estimada_resolucion,
       i.fecha_prorroga,
       i.severidad,
       COALESCE(i.hito_nombre, i.via_nombre) AS objeto_afectado,
       CURRENT_DATE - COALESCE(i.fecha_prorroga, i.fecha_estimada_resolucion) AS dias_de_retraso
  FROM incidencia i
 WHERE i.estado = 'activo'
   AND CURRENT_DATE > COALESCE(i.fecha_prorroga, i.fecha_estimada_resolucion);

-- -----------------------------------------------------------------------------
-- Función almacenada: ¿el hito está abierto en una fecha y hora dada?
-- Autor: Mauricio · RR-03, RR-04
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_hito_abierto(
    p_estado    hito.nombre_estado%TYPE,
    p_municipio hito.nombre_municipio%TYPE,
    p_parroquia hito.nombre_parroquia%TYPE,
    p_nombre    hito.nombre%TYPE,
    p_momento   timestamp DEFAULT now()
)
RETURNS boolean
LANGUAGE plpgsql STABLE AS $fn$
DECLARE
    v_estado_operativo hito.estado_operativo%TYPE;
    v_libre_acceso     hito.libre_acceso%TYPE;
    v_dia_semana       horario_visita.dia_semana%TYPE;
    v_abierto          boolean;
BEGIN
    SELECT h.estado_operativo, h.libre_acceso
      INTO STRICT v_estado_operativo, v_libre_acceso
      FROM hito h
     WHERE (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre) =
           (p_estado, p_municipio, p_parroquia, p_nombre);

    IF v_estado_operativo <> 'disponible' THEN
        RETURN false;
    END IF;

    IF COALESCE(v_libre_acceso, false) THEN
        RETURN true;
    END IF;

    v_dia_semana := (ARRAY['lunes','martes','miércoles','jueves','viernes','sábado','domingo'])
                    [extract(isodow FROM p_momento)::int];

    SELECT EXISTS (
               SELECT 1
                 FROM horario_visita f
                WHERE (f.hito_estado, f.hito_municipio, f.hito_parroquia, f.hito_nombre) =
                      (p_estado, p_municipio, p_parroquia, p_nombre)
                  AND f.dia_semana = v_dia_semana
                  AND p_momento::time BETWEEN f.hora_apertura AND f.hora_cierre
           )
      INTO v_abierto;

    RETURN v_abierto;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END
$fn$;

-- -----------------------------------------------------------------------------
-- Función almacenada: distancia entre dos coordenadas (fórmula de Haversine), en km.
-- Autor: Mauricio
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_distancia_km(
    p_lat1 hito.latitud%TYPE,
    p_lon1 hito.longitud%TYPE,
    p_lat2 hito.latitud%TYPE,
    p_lon2 hito.longitud%TYPE
)
RETURNS double precision
LANGUAGE plpgsql IMMUTABLE AS $fn$
DECLARE
    v_radio_tierra_km constant double precision := 6371.0088;
    v_dlat            double precision;
    v_dlon            double precision;
    v_a               double precision;
BEGIN
    IF p_lat1 IS NULL OR p_lon1 IS NULL OR p_lat2 IS NULL OR p_lon2 IS NULL THEN
        RETURN NULL;
    END IF;

    v_dlat := radians((p_lat2 - p_lat1)::double precision) / 2;
    v_dlon := radians((p_lon2 - p_lon1)::double precision) / 2;
    v_a := power(sin(v_dlat), 2)
         + cos(radians(p_lat1::double precision))
         * cos(radians(p_lat2::double precision))
         * power(sin(v_dlon), 2);

    RETURN 2 * v_radio_tierra_km * asin(sqrt(v_a));
END
$fn$;

-- -----------------------------------------------------------------------------
-- Procedimiento almacenado: registrar el paso de un visitante por un hito.
-- Autor: Mauricio · RR-09
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_registrar_paso(
    p_tipo_doc  visitante.tipo_documento%TYPE,
    p_num_doc   visitante.numero_documento%TYPE,
    p_estado    hito.nombre_estado%TYPE,
    p_municipio hito.nombre_municipio%TYPE,
    p_parroquia hito.nombre_parroquia%TYPE,
    p_hito      hito.nombre%TYPE,
    p_momento   registra_fecha_hora.fecha_hora%TYPE DEFAULT now()
)
LANGUAGE plpgsql AS $sp$
DECLARE
    v_estado_operativo hito.estado_operativo%TYPE;
BEGIN
    SELECT estado_operativo
      INTO STRICT v_estado_operativo
      FROM hito
     WHERE (nombre_estado, nombre_municipio, nombre_parroquia, nombre) =
           (p_estado, p_municipio, p_parroquia, p_hito);

    IF v_estado_operativo = 'cerrado permanentemente' THEN
        RAISE EXCEPTION 'No se puede registrar el paso: el hito % está cerrado permanentemente', p_hito;
    END IF;

    INSERT INTO registra (
        tipo_doc_visitante, num_doc_visitante,
        hito_estado, hito_municipio, hito_parroquia, hito_nombre
    )
    VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_parroquia, p_hito)
    ON CONFLICT DO NOTHING;

    INSERT INTO registra_fecha_hora (
        tipo_doc_visitante, num_doc_visitante,
        hito_estado, hito_municipio, hito_parroquia, hito_nombre, fecha_hora
    )
    VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_parroquia, p_hito, p_momento);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE EXCEPTION 'El hito % no existe en %, %, %', p_hito, p_estado, p_municipio, p_parroquia;
    WHEN unique_violation THEN
        RAISE EXCEPTION 'El paso del visitante % % por el hito % en % ya fue registrado',
            p_tipo_doc, p_num_doc, p_hito, p_momento;
    WHEN foreign_key_violation THEN
        RAISE EXCEPTION 'El visitante (% %) o el hito indicado no existe', p_tipo_doc, p_num_doc;
END
$sp$;

-- -----------------------------------------------------------------------------
-- Procedimiento almacenado: institución verifica incidencia preliminar (pasa a 'activo').
-- Autor: Mauricio · RR-42
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_verificar_incidencia(
    p_numero          incidencia.numero_reporte%TYPE,
    p_rif_institucion institucion.rif_institucional%TYPE,
    p_severidad       incidencia.severidad%TYPE
)
LANGUAGE plpgsql AS $sp$
DECLARE
    v_estado_actual incidencia.estado%TYPE;
BEGIN
    SELECT estado
      INTO STRICT v_estado_actual
      FROM incidencia
     WHERE numero_reporte = p_numero
       FOR UPDATE;

    IF v_estado_actual <> 'preliminar' THEN
        RAISE EXCEPTION 'La incidencia % no está en estado preliminar (estado actual: %)',
            p_numero, v_estado_actual;
    END IF;

    UPDATE incidencia
       SET estado = 'activo',
           rif_verifica = p_rif_institucion,
           severidad = p_severidad
     WHERE numero_reporte = p_numero;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE EXCEPTION 'La incidencia % no existe o no está en estado preliminar', p_numero;
    WHEN check_violation THEN
        RAISE;
    WHEN foreign_key_violation THEN
        RAISE EXCEPTION 'La institución verificadora % no existe', p_rif_institucion;
END
$sp$;

-- -----------------------------------------------------------------------------
-- Procedimiento almacenado: autoridad responsable cierra una incidencia activa.
-- Autor: Mauricio · RR-43
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_resolver_incidencia(
    p_numero          incidencia.numero_reporte%TYPE,
    p_rif_institucion institucion.rif_institucional%TYPE
)
LANGUAGE plpgsql AS $sp$
DECLARE
    v_estado_actual incidencia.estado%TYPE;
BEGIN
    SELECT estado
      INTO STRICT v_estado_actual
      FROM incidencia
     WHERE numero_reporte = p_numero
       FOR UPDATE;

    IF v_estado_actual <> 'activo' THEN
        RAISE EXCEPTION 'La incidencia % no está activa (estado actual: %)',
            p_numero, v_estado_actual;
    END IF;

    UPDATE incidencia
       SET estado = 'resuelto',
           rif_cierra = p_rif_institucion
     WHERE numero_reporte = p_numero;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE EXCEPTION 'La incidencia % no existe o no está activa', p_numero;
    WHEN check_violation THEN
        RAISE;
    WHEN foreign_key_violation THEN
        RAISE EXCEPTION 'La institución de cierre % no existe', p_rif_institucion;
END
$sp$;


-- =============================================================================
-- SECCIÓN 2 · MÓDULOS DE CARLOTA (Red de Movilidad y Rutas)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- RR-12: toda vía permite al menos una modalidad de recorrido.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr12_via ON via;
CREATE CONSTRAINT TRIGGER trg_rr12_via
    AFTER INSERT OR UPDATE ON via
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-12', 'via', 'nombre_estado,nombre_municipio,nombre',
                                      'permite', 'via_estado,via_municipio,via_nombre');

DROP TRIGGER IF EXISTS trg_rr12_permite ON permite;
CREATE CONSTRAINT TRIGGER trg_rr12_permite
    AFTER DELETE OR UPDATE ON permite
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-12', 'via', 'nombre_estado,nombre_municipio,nombre',
                                      'permite', 'via_estado,via_municipio,via_nombre');

-- -----------------------------------------------------------------------------
-- RR-13: toda parada es adyacente a al menos una vía.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr13_parada ON parada;
CREATE CONSTRAINT TRIGGER trg_rr13_parada
    AFTER INSERT OR UPDATE ON parada
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-13', 'parada', 'codigo_terminal', 'adyacente_a', 'codigo_terminal');

DROP TRIGGER IF EXISTS trg_rr13_adyacente_a ON adyacente_a;
CREATE CONSTRAINT TRIGGER trg_rr13_adyacente_a
    AFTER DELETE OR UPDATE ON adyacente_a
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-13', 'parada', 'codigo_terminal', 'adyacente_a', 'codigo_terminal');

-- -----------------------------------------------------------------------------
-- RR-14: una parada activa tiene al menos una vía adyacente habilitada.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr14_parada_activa()
RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_paradas_invalidas text;
BEGIN
    IF TG_TABLE_NAME = 'parada' THEN
        SELECT string_agg(p.codigo_terminal, ', ')
          INTO v_paradas_invalidas
          FROM parada p
         WHERE p.codigo_terminal = NEW.codigo_terminal
           AND p.estado_operativo = 'activa'
           AND NOT EXISTS (
               SELECT 1
                 FROM adyacente_a a
                 JOIN via v
                   ON (v.nombre_estado, v.nombre_municipio, v.nombre) =
                      (a.via_estado, a.via_municipio, a.via_nombre)
                WHERE a.codigo_terminal = p.codigo_terminal
                  AND v.estado_habilitacion = 'habilitada'
           );
    ELSIF TG_TABLE_NAME = 'adyacente_a' THEN
        SELECT string_agg(p.codigo_terminal, ', ')
          INTO v_paradas_invalidas
          FROM parada p
         WHERE p.codigo_terminal = OLD.codigo_terminal
           AND p.estado_operativo = 'activa'
           AND NOT EXISTS (
               SELECT 1
                 FROM adyacente_a a
                 JOIN via v
                   ON (v.nombre_estado, v.nombre_municipio, v.nombre) =
                      (a.via_estado, a.via_municipio, a.via_nombre)
                WHERE a.codigo_terminal = p.codigo_terminal
                  AND v.estado_habilitacion = 'habilitada'
           );
    ELSE
        SELECT string_agg(p.codigo_terminal, ', ')
          INTO v_paradas_invalidas
          FROM parada p
         WHERE p.estado_operativo = 'activa'
           AND EXISTS (
               SELECT 1
                 FROM adyacente_a x
                WHERE x.codigo_terminal = p.codigo_terminal
                  AND (x.via_estado, x.via_municipio, x.via_nombre) =
                      (NEW.nombre_estado, NEW.nombre_municipio, NEW.nombre)
           )
           AND NOT EXISTS (
               SELECT 1
                 FROM adyacente_a a
                 JOIN via v
                   ON (v.nombre_estado, v.nombre_municipio, v.nombre) =
                      (a.via_estado, a.via_municipio, a.via_nombre)
                WHERE a.codigo_terminal = p.codigo_terminal
                  AND v.estado_habilitacion = 'habilitada'
           );
    END IF;

    IF v_paradas_invalidas IS NOT NULL THEN
        RAISE EXCEPTION 'RR-14: la parada activa % no tiene ninguna vía adyacente habilitada', v_paradas_invalidas
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NULL;
END
$fn$;

DROP TRIGGER IF EXISTS trg_rr14_parada ON parada;
CREATE CONSTRAINT TRIGGER trg_rr14_parada
    AFTER INSERT OR UPDATE ON parada
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr14_parada_activa();

DROP TRIGGER IF EXISTS trg_rr14_adyacente_a ON adyacente_a;
CREATE CONSTRAINT TRIGGER trg_rr14_adyacente_a
    AFTER DELETE OR UPDATE ON adyacente_a
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr14_parada_activa();

DROP TRIGGER IF EXISTS trg_rr14_via ON via;
CREATE CONSTRAINT TRIGGER trg_rr14_via
    AFTER UPDATE OF estado_habilitacion ON via
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr14_parada_activa();

-- -----------------------------------------------------------------------------
-- RR-15: una parada no es transbordo de una ruta si la vía que comparte con esa
--        ruta (adyacente a la parada y recorrida por la ruta) tiene cierre total.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr15_transbordo()
RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_conflictos integer;
    v_reg_nuevo  jsonb := to_jsonb(NEW);
BEGIN
    SELECT count(*)
      INTO v_conflictos
      FROM incluye_parada ip
      JOIN adyacente_a a
        ON a.codigo_terminal = ip.codigo_terminal
      JOIN transcurrido t
        ON (t.ruta_estado, t.ruta_municipio, t.ruta_nombre) =
           (ip.ruta_estado, ip.ruta_municipio, ip.ruta_nombre)
       AND (t.via_estado, t.via_municipio, t.via_nombre) =
           (a.via_estado, a.via_municipio, a.via_nombre)
      JOIN via v
        ON (v.nombre_estado, v.nombre_municipio, v.nombre) =
           (a.via_estado, a.via_municipio, a.via_nombre)
     WHERE v.estado_habilitacion = 'cierre total por mantenimiento'
       AND CASE TG_TABLE_NAME
             WHEN 'incluye_parada' THEN
                 (ip.ruta_estado, ip.ruta_municipio, ip.ruta_nombre, ip.codigo_terminal) =
                 (v_reg_nuevo ->> 'ruta_estado', v_reg_nuevo ->> 'ruta_municipio',
                  v_reg_nuevo ->> 'ruta_nombre', v_reg_nuevo ->> 'codigo_terminal')
             WHEN 'adyacente_a' THEN
                 (a.codigo_terminal, a.via_estado, a.via_municipio, a.via_nombre) =
                 (v_reg_nuevo ->> 'codigo_terminal', v_reg_nuevo ->> 'via_estado',
                  v_reg_nuevo ->> 'via_municipio', v_reg_nuevo ->> 'via_nombre')
             WHEN 'transcurrido' THEN
                 (t.ruta_estado, t.ruta_municipio, t.ruta_nombre, t.via_estado, t.via_municipio, t.via_nombre) =
                 (v_reg_nuevo ->> 'ruta_estado', v_reg_nuevo ->> 'ruta_municipio',
                  v_reg_nuevo ->> 'ruta_nombre', v_reg_nuevo ->> 'via_estado',
                  v_reg_nuevo ->> 'via_municipio', v_reg_nuevo ->> 'via_nombre')
             ELSE
                 (v.nombre_estado, v.nombre_municipio, v.nombre) =
                 (v_reg_nuevo ->> 'nombre_estado', v_reg_nuevo ->> 'nombre_municipio',
                  v_reg_nuevo ->> 'nombre')
           END;

    IF v_conflictos > 0 THEN
        RAISE EXCEPTION 'RR-15: una parada no puede ser transbordo de una ruta cuya vía compartida tiene cierre total por mantenimiento'
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NULL;
END
$fn$;

DROP TRIGGER IF EXISTS trg_rr15_incluye_parada ON incluye_parada;
CREATE CONSTRAINT TRIGGER trg_rr15_incluye_parada
    AFTER INSERT OR UPDATE ON incluye_parada
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr15_transbordo();

DROP TRIGGER IF EXISTS trg_rr15_adyacente_a ON adyacente_a;
CREATE CONSTRAINT TRIGGER trg_rr15_adyacente_a
    AFTER INSERT OR UPDATE ON adyacente_a
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr15_transbordo();

DROP TRIGGER IF EXISTS trg_rr15_transcurrido ON transcurrido;
CREATE CONSTRAINT TRIGGER trg_rr15_transcurrido
    AFTER INSERT OR UPDATE ON transcurrido
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr15_transbordo();

DROP TRIGGER IF EXISTS trg_rr15_via ON via;
CREATE CONSTRAINT TRIGGER trg_rr15_via
    AFTER UPDATE OF estado_habilitacion ON via
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr15_transbordo();

-- -----------------------------------------------------------------------------
-- RR-17: toda ruta es fija o dinámica, y no ambas (especialización total y
--        disjunta). Verifica tanto OLD como NEW si se actualiza la PK en subtipos.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr17_ruta_fija_o_dinamica()
RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_ruta_estado    ruta.nombre_estado%TYPE;
    v_ruta_municipio ruta.nombre_municipio%TYPE;
    v_ruta_nombre    ruta.nombre%TYPE;
    v_total_subtipos integer;
BEGIN
    IF TG_TABLE_NAME = 'ruta' THEN
        v_ruta_estado    := NEW.nombre_estado;
        v_ruta_municipio := NEW.nombre_municipio;
        v_ruta_nombre    := NEW.nombre;
    ELSE
        IF TG_OP IN ('DELETE', 'UPDATE') THEN
            v_ruta_estado    := OLD.ruta_estado;
            v_ruta_municipio := OLD.ruta_municipio;
            v_ruta_nombre    := OLD.ruta_nombre;
            IF EXISTS (SELECT 1 FROM ruta WHERE (nombre_estado, nombre_municipio, nombre) = (v_ruta_estado, v_ruta_municipio, v_ruta_nombre)) THEN
                SELECT (SELECT count(*) FROM fija WHERE (ruta_estado, ruta_municipio, ruta_nombre) = (v_ruta_estado, v_ruta_municipio, v_ruta_nombre))
                     + (SELECT count(*) FROM dinamica WHERE (ruta_estado, ruta_municipio, ruta_nombre) = (v_ruta_estado, v_ruta_municipio, v_ruta_nombre))
                  INTO v_total_subtipos;
                IF v_total_subtipos <> 1 THEN
                    RAISE EXCEPTION 'RR-17: la ruta % (%, %) debe ser fija o dinámica, y no ambas',
                        v_ruta_nombre, v_ruta_municipio, v_ruta_estado
                        USING ERRCODE = 'check_violation';
                END IF;
            END IF;
            IF TG_OP = 'DELETE' THEN
                RETURN NULL;
            END IF;
        END IF;
        v_ruta_estado    := NEW.ruta_estado;
        v_ruta_municipio := NEW.ruta_municipio;
        v_ruta_nombre    := NEW.ruta_nombre;
    END IF;

    IF EXISTS (SELECT 1 FROM ruta WHERE (nombre_estado, nombre_municipio, nombre) = (v_ruta_estado, v_ruta_municipio, v_ruta_nombre)) THEN
        SELECT (SELECT count(*) FROM fija WHERE (ruta_estado, ruta_municipio, ruta_nombre) = (v_ruta_estado, v_ruta_municipio, v_ruta_nombre))
             + (SELECT count(*) FROM dinamica WHERE (ruta_estado, ruta_municipio, ruta_nombre) = (v_ruta_estado, v_ruta_municipio, v_ruta_nombre))
          INTO v_total_subtipos;
        IF v_total_subtipos <> 1 THEN
            RAISE EXCEPTION 'RR-17: la ruta % (%, %) debe ser fija o dinámica, y no ambas',
                v_ruta_nombre, v_ruta_municipio, v_ruta_estado
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NULL;
END
$fn$;

DROP TRIGGER IF EXISTS trg_rr17_ruta ON ruta;
CREATE CONSTRAINT TRIGGER trg_rr17_ruta
    AFTER INSERT OR UPDATE ON ruta
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr17_ruta_fija_o_dinamica();

DROP TRIGGER IF EXISTS trg_rr17_fija ON fija;
CREATE CONSTRAINT TRIGGER trg_rr17_fija
    AFTER INSERT OR UPDATE OR DELETE ON fija
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr17_ruta_fija_o_dinamica();

DROP TRIGGER IF EXISTS trg_rr17_dinamica ON dinamica;
CREATE CONSTRAINT TRIGGER trg_rr17_dinamica
    AFTER INSERT OR UPDATE OR DELETE ON dinamica
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr17_ruta_fija_o_dinamica();

-- -----------------------------------------------------------------------------
-- RR-18: toda ruta incluye al menos un hito.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr18_ruta ON ruta;
CREATE CONSTRAINT TRIGGER trg_rr18_ruta
    AFTER INSERT OR UPDATE ON ruta
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-18', 'ruta', 'nombre_estado,nombre_municipio,nombre',
                                      'incluye_hito', 'ruta_estado,ruta_municipio,ruta_nombre');

DROP TRIGGER IF EXISTS trg_rr18_incluye_hito ON incluye_hito;
CREATE CONSTRAINT TRIGGER trg_rr18_incluye_hito
    AFTER DELETE OR UPDATE ON incluye_hito
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-18', 'ruta', 'nombre_estado,nombre_municipio,nombre',
                                      'incluye_hito', 'ruta_estado,ruta_municipio,ruta_nombre');

-- -----------------------------------------------------------------------------
-- RR-19: toda ruta transcurre por al menos una vía.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr19_ruta ON ruta;
CREATE CONSTRAINT TRIGGER trg_rr19_ruta
    AFTER INSERT OR UPDATE ON ruta
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-19', 'ruta', 'nombre_estado,nombre_municipio,nombre',
                                      'transcurrido', 'ruta_estado,ruta_municipio,ruta_nombre');

DROP TRIGGER IF EXISTS trg_rr19_transcurrido ON transcurrido;
CREATE CONSTRAINT TRIGGER trg_rr19_transcurrido
    AFTER DELETE OR UPDATE ON transcurrido
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-19', 'ruta', 'nombre_estado,nombre_municipio,nombre',
                                      'transcurrido', 'ruta_estado,ruta_municipio,ruta_nombre');

-- -----------------------------------------------------------------------------
-- RR-20: toda ruta dinámica tiene al menos una modalidad preferida.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr20_dinamica ON dinamica;
CREATE CONSTRAINT TRIGGER trg_rr20_dinamica
    AFTER INSERT OR UPDATE ON dinamica
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-20', 'dinamica', 'ruta_estado,ruta_municipio,ruta_nombre',
                                      'prefiere', 'ruta_estado,ruta_municipio,ruta_nombre');

DROP TRIGGER IF EXISTS trg_rr20_prefiere ON prefiere;
CREATE CONSTRAINT TRIGGER trg_rr20_prefiere
    AFTER DELETE OR UPDATE ON prefiere
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-20', 'dinamica', 'ruta_estado,ruta_municipio,ruta_nombre',
                                      'prefiere', 'ruta_estado,ruta_municipio,ruta_nombre');

-- -----------------------------------------------------------------------------
-- RR-21 y RR-22: los hitos y paradas de una ruta forman una secuencia 1..n sin
--                huecos ni repetidos (RR-21) y son al menos dos elementos (RR-22).
-- Autor: Carlota
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr21_rr22_secuencia()
RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_ruta_estado    ruta.nombre_estado%TYPE;
    v_ruta_municipio ruta.nombre_municipio%TYPE;
    v_ruta_nombre    ruta.nombre%TYPE;
    v_total          integer;
    v_distintos      integer;
    v_orden_min      integer;
    v_orden_max      integer;
BEGIN
    IF TG_TABLE_NAME = 'ruta' THEN
        v_ruta_estado    := NEW.nombre_estado;
        v_ruta_municipio := NEW.nombre_municipio;
        v_ruta_nombre    := NEW.nombre;
    ELSE
        IF TG_OP IN ('DELETE', 'UPDATE') THEN
            v_ruta_estado    := OLD.ruta_estado;
            v_ruta_municipio := OLD.ruta_municipio;
            v_ruta_nombre    := OLD.ruta_nombre;
            IF EXISTS (SELECT 1 FROM ruta WHERE (nombre_estado, nombre_municipio, nombre) = (v_ruta_estado, v_ruta_municipio, v_ruta_nombre)) THEN
                SELECT count(*), count(DISTINCT orden), min(orden), max(orden)
                  INTO v_total, v_distintos, v_orden_min, v_orden_max
                  FROM (SELECT orden FROM incluye_hito
                         WHERE (ruta_estado, ruta_municipio, ruta_nombre) = (v_ruta_estado, v_ruta_municipio, v_ruta_nombre)
                        UNION ALL
                        SELECT orden FROM incluye_parada
                         WHERE (ruta_estado, ruta_municipio, ruta_nombre) = (v_ruta_estado, v_ruta_municipio, v_ruta_nombre)) elementos;
                IF v_total < 2 THEN
                    RAISE EXCEPTION 'RR-22: la ruta % (%, %) debe tener al menos dos elementos (hitos o paradas)',
                        v_ruta_nombre, v_ruta_municipio, v_ruta_estado
                        USING ERRCODE = 'check_violation';
                END IF;
                IF v_distintos <> v_total OR v_orden_min <> 1 OR v_orden_max <> v_total THEN
                    RAISE EXCEPTION 'RR-21: el orden de la ruta % (%, %) debe ser la secuencia 1..% sin repetidos ni huecos',
                        v_ruta_nombre, v_ruta_municipio, v_ruta_estado, v_total
                        USING ERRCODE = 'check_violation';
                END IF;
            END IF;
            IF TG_OP = 'DELETE' THEN
                RETURN NULL;
            END IF;
        END IF;
        v_ruta_estado    := NEW.ruta_estado;
        v_ruta_municipio := NEW.ruta_municipio;
        v_ruta_nombre    := NEW.ruta_nombre;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM ruta WHERE (nombre_estado, nombre_municipio, nombre) = (v_ruta_estado, v_ruta_municipio, v_ruta_nombre)) THEN
        RETURN NULL;
    END IF;

    SELECT count(*), count(DISTINCT orden), min(orden), max(orden)
      INTO v_total, v_distintos, v_orden_min, v_orden_max
      FROM (SELECT orden FROM incluye_hito
             WHERE (ruta_estado, ruta_municipio, ruta_nombre) = (v_ruta_estado, v_ruta_municipio, v_ruta_nombre)
            UNION ALL
            SELECT orden FROM incluye_parada
             WHERE (ruta_estado, ruta_municipio, ruta_nombre) = (v_ruta_estado, v_ruta_municipio, v_ruta_nombre)) elementos;

    IF v_total < 2 THEN
        RAISE EXCEPTION 'RR-22: la ruta % (%, %) debe tener al menos dos elementos (hitos o paradas)',
            v_ruta_nombre, v_ruta_municipio, v_ruta_estado
            USING ERRCODE = 'check_violation';
    END IF;
    IF v_distintos <> v_total OR v_orden_min <> 1 OR v_orden_max <> v_total THEN
        RAISE EXCEPTION 'RR-21: el orden de la ruta % (%, %) debe ser la secuencia 1..% sin repetidos ni huecos',
            v_ruta_nombre, v_ruta_municipio, v_ruta_estado, v_total
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NULL;
END
$fn$;

DROP TRIGGER IF EXISTS trg_rr21_ruta ON ruta;
CREATE CONSTRAINT TRIGGER trg_rr21_ruta
    AFTER INSERT OR UPDATE ON ruta
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr21_rr22_secuencia();

DROP TRIGGER IF EXISTS trg_rr21_incluye_hito ON incluye_hito;
CREATE CONSTRAINT TRIGGER trg_rr21_incluye_hito
    AFTER INSERT OR UPDATE OR DELETE ON incluye_hito
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr21_rr22_secuencia();

DROP TRIGGER IF EXISTS trg_rr21_incluye_parada ON incluye_parada;
CREATE CONSTRAINT TRIGGER trg_rr21_incluye_parada
    AFTER INSERT OR UPDATE OR DELETE ON incluye_parada
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr21_rr22_secuencia();

-- -----------------------------------------------------------------------------
-- RR-24: todo recorrido realizado tiene al menos una fecha y hora.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr24_realiza ON realiza;
CREATE CONSTRAINT TRIGGER trg_rr24_realiza
    AFTER INSERT OR UPDATE ON realiza
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-24', 'realiza',
        'tipo_doc_visitante,num_doc_visitante,ruta_estado,ruta_municipio,ruta_nombre',
        'realiza_fecha_hora',
        'tipo_doc_visitante,num_doc_visitante,ruta_estado,ruta_municipio,ruta_nombre');

DROP TRIGGER IF EXISTS trg_rr24_realiza_fecha_hora ON realiza_fecha_hora;
CREATE CONSTRAINT TRIGGER trg_rr24_realiza_fecha_hora
    AFTER DELETE OR UPDATE ON realiza_fecha_hora
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-24', 'realiza',
        'tipo_doc_visitante,num_doc_visitante,ruta_estado,ruta_municipio,ruta_nombre',
        'realiza_fecha_hora',
        'tipo_doc_visitante,num_doc_visitante,ruta_estado,ruta_municipio,ruta_nombre');

-- -----------------------------------------------------------------------------
-- RR-50: toda ruta pertenece a al menos una categoría.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr50_ruta ON ruta;
CREATE CONSTRAINT TRIGGER trg_rr50_ruta
    AFTER INSERT OR UPDATE ON ruta
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-50', 'ruta', 'nombre_estado,nombre_municipio,nombre',
                                      'categoriza', 'ruta_estado,ruta_municipio,ruta_nombre');

DROP TRIGGER IF EXISTS trg_rr50_categoriza ON categoriza;
CREATE CONSTRAINT TRIGGER trg_rr50_categoriza
    AFTER DELETE OR UPDATE ON categoriza
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-50', 'ruta', 'nombre_estado,nombre_municipio,nombre',
                                      'categoriza', 'ruta_estado,ruta_municipio,ruta_nombre');

-- -----------------------------------------------------------------------------
-- Procedimiento almacenado: registrar que un visitante realizó una ruta.
-- Autor: Carlota · RR-24
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_registrar_recorrido(
    p_tipo_doc  visitante.tipo_documento%TYPE,
    p_num_doc   visitante.numero_documento%TYPE,
    p_estado    ruta.nombre_estado%TYPE,
    p_municipio ruta.nombre_municipio%TYPE,
    p_ruta      ruta.nombre%TYPE,
    p_momento   realiza_fecha_hora.fecha_hora%TYPE DEFAULT now()
)
LANGUAGE plpgsql AS $sp$
DECLARE
    v_ruta_encontrada ruta.nombre%TYPE;
BEGIN
    SELECT nombre
      INTO STRICT v_ruta_encontrada
      FROM ruta
     WHERE (nombre_estado, nombre_municipio, nombre) = (p_estado, p_municipio, p_ruta);

    INSERT INTO realiza (
        tipo_doc_visitante, num_doc_visitante,
        ruta_estado, ruta_municipio, ruta_nombre
    )
    VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_ruta)
    ON CONFLICT DO NOTHING;

    INSERT INTO realiza_fecha_hora (
        tipo_doc_visitante, num_doc_visitante,
        ruta_estado, ruta_municipio, ruta_nombre, fecha_hora
    )
    VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_ruta, p_momento);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE EXCEPTION 'La ruta % no existe en %, %', p_ruta, p_municipio, p_estado;
    WHEN unique_violation THEN
        RAISE EXCEPTION 'El recorrido del visitante % % en la ruta % para % ya existe',
            p_tipo_doc, p_num_doc, p_ruta, p_momento;
    WHEN foreign_key_violation THEN
        RAISE EXCEPTION 'El visitante (% %) indicado no existe', p_tipo_doc, p_num_doc;
END
$sp$;

-- -----------------------------------------------------------------------------
-- Función almacenada: ¿la parada puede ofrecerse como transbordo de la ruta?
-- Autor: Carlota · RR-14, RR-15
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_parada_habilitada_transbordo(
    p_codigo    parada.codigo_terminal%TYPE,
    p_estado    ruta.nombre_estado%TYPE,
    p_municipio ruta.nombre_municipio%TYPE,
    p_ruta      ruta.nombre%TYPE
)
RETURNS boolean
LANGUAGE plpgsql STABLE AS $fn$
DECLARE
    v_estado_parada    parada.estado_operativo%TYPE;
    v_tiene_via_hab    boolean;
    v_tiene_cierre_tot boolean;
BEGIN
    SELECT estado_operativo
      INTO STRICT v_estado_parada
      FROM parada
     WHERE codigo_terminal = p_codigo;

    IF v_estado_parada <> 'activa' THEN
        RETURN false;
    END IF;

    SELECT EXISTS (
               SELECT 1
                 FROM adyacente_a a
                 JOIN via v
                   ON (v.nombre_estado, v.nombre_municipio, v.nombre) =
                      (a.via_estado, a.via_municipio, a.via_nombre)
                WHERE a.codigo_terminal = p_codigo
                  AND v.estado_habilitacion = 'habilitada'
           )
      INTO v_tiene_via_hab;

    IF NOT v_tiene_via_hab THEN
        RETURN false;
    END IF;

    SELECT EXISTS (
               SELECT 1
                 FROM adyacente_a a
                 JOIN transcurrido t
                   ON (t.via_estado, t.via_municipio, t.via_nombre) =
                      (a.via_estado, a.via_municipio, a.via_nombre)
                 JOIN via v
                   ON (v.nombre_estado, v.nombre_municipio, v.nombre) =
                      (a.via_estado, a.via_municipio, a.via_nombre)
                WHERE a.codigo_terminal = p_codigo
                  AND (t.ruta_estado, t.ruta_municipio, t.ruta_nombre) = (p_estado, p_municipio, p_ruta)
                  AND v.estado_habilitacion = 'cierre total por mantenimiento'
           )
      INTO v_tiene_cierre_tot;

    RETURN NOT v_tiene_cierre_tot;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END
$fn$;


-- =============================================================================
-- SECCIÓN 3 · MÓDULOS DE LUIS (Actores, Oferta y Acceso, Evaluaciones)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- RR-27: todo guía domina al menos un idioma.
-- Autor: Luis
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr27_guia ON guia;
CREATE CONSTRAINT TRIGGER trg_rr27_guia
    AFTER INSERT OR UPDATE ON guia
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-27', 'guia', 'num_registro_turistico,codigo_licencia',
                                      'domina', 'guia_registro,guia_licencia');

DROP TRIGGER IF EXISTS trg_rr27_domina ON domina;
CREATE CONSTRAINT TRIGGER trg_rr27_domina
    AFTER DELETE OR UPDATE ON domina
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-27', 'guia', 'num_registro_turistico,codigo_licencia',
                                      'domina', 'guia_registro,guia_licencia');

-- -----------------------------------------------------------------------------
-- RR-28: cada generador pertenece a exactamente un visitante, guía o institución.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr28_generador()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $fn$
DECLARE
    v_id_generador generador.id_generador%TYPE;
    v_total_duenos integer;
BEGIN
    IF TG_TABLE_NAME = 'generador' THEN
        v_id_generador := NEW.id_generador;
    ELSIF TG_OP = 'DELETE' THEN
        v_id_generador := OLD.id_generador;
    ELSE
        v_id_generador := NEW.id_generador;
        IF TG_OP = 'UPDATE' AND OLD.id_generador IS DISTINCT FROM NEW.id_generador AND OLD.id_generador IS NOT NULL THEN
            IF EXISTS (SELECT 1 FROM generador WHERE id_generador = OLD.id_generador) THEN
                SELECT (SELECT count(*) FROM visitante WHERE id_generador = OLD.id_generador)
                     + (SELECT count(*) FROM guia WHERE id_generador = OLD.id_generador)
                     + (SELECT count(*) FROM institucion WHERE id_generador = OLD.id_generador)
                  INTO v_total_duenos;
                IF v_total_duenos <> 1 THEN
                    RAISE EXCEPTION 'RR-28: el generador % debe pertenecer a exactamente un visitante, guía o institución', OLD.id_generador
                        USING ERRCODE = 'check_violation';
                END IF;
            END IF;
        END IF;
    END IF;

    IF v_id_generador IS NOT NULL AND EXISTS (SELECT 1 FROM generador WHERE id_generador = v_id_generador) THEN
        SELECT (SELECT count(*) FROM visitante WHERE id_generador = v_id_generador)
             + (SELECT count(*) FROM guia WHERE id_generador = v_id_generador)
             + (SELECT count(*) FROM institucion WHERE id_generador = v_id_generador)
          INTO v_total_duenos;
        IF v_total_duenos <> 1 THEN
            RAISE EXCEPTION 'RR-28: el generador % debe pertenecer a exactamente un visitante, guía o institución', v_id_generador
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NULL;
END
$fn$;

DROP TRIGGER IF EXISTS trg_rr28_generador ON generador;
CREATE CONSTRAINT TRIGGER trg_rr28_generador
    AFTER INSERT OR UPDATE ON generador
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr28_generador();

DROP TRIGGER IF EXISTS trg_rr28_visitante ON visitante;
CREATE CONSTRAINT TRIGGER trg_rr28_visitante
    AFTER INSERT OR UPDATE OF id_generador OR DELETE ON visitante
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr28_generador();

DROP TRIGGER IF EXISTS trg_rr28_guia ON guia;
CREATE CONSTRAINT TRIGGER trg_rr28_guia
    AFTER INSERT OR UPDATE OF id_generador OR DELETE ON guia
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr28_generador();

DROP TRIGGER IF EXISTS trg_rr28_institucion ON institucion;
CREATE CONSTRAINT TRIGGER trg_rr28_institucion
    AFTER INSERT OR UPDATE OF id_generador OR DELETE ON institucion
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr28_generador();

-- -----------------------------------------------------------------------------
-- RR-29: cada validador pertenece a exactamente un comercio o guía.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr29_validador()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $fn$
DECLARE
    v_id_validador validador.id_validador%TYPE;
    v_total_duenos integer;
BEGIN
    IF TG_TABLE_NAME = 'validador' THEN
        v_id_validador := NEW.id_validador;
    ELSIF TG_OP = 'DELETE' THEN
        v_id_validador := OLD.id_validador;
    ELSE
        v_id_validador := NEW.id_validador;
        IF TG_OP = 'UPDATE' AND OLD.id_validador IS DISTINCT FROM NEW.id_validador AND OLD.id_validador IS NOT NULL THEN
            IF EXISTS (SELECT 1 FROM validador WHERE id_validador = OLD.id_validador) THEN
                SELECT (SELECT count(*) FROM comercio WHERE id_validador = OLD.id_validador)
                     + (SELECT count(*) FROM guia WHERE id_validador = OLD.id_validador)
                  INTO v_total_duenos;
                IF v_total_duenos <> 1 THEN
                    RAISE EXCEPTION 'RR-29: el validador % debe pertenecer a exactamente un comercio o guía', OLD.id_validador
                        USING ERRCODE = 'check_violation';
                END IF;
            END IF;
        END IF;
    END IF;

    IF v_id_validador IS NOT NULL AND EXISTS (SELECT 1 FROM validador WHERE id_validador = v_id_validador) THEN
        SELECT (SELECT count(*) FROM comercio WHERE id_validador = v_id_validador)
             + (SELECT count(*) FROM guia WHERE id_validador = v_id_validador)
          INTO v_total_duenos;
        IF v_total_duenos <> 1 THEN
            RAISE EXCEPTION 'RR-29: el validador % debe pertenecer a exactamente un comercio o guía', v_id_validador
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NULL;
END
$fn$;

DROP TRIGGER IF EXISTS trg_rr29_validador ON validador;
CREATE CONSTRAINT TRIGGER trg_rr29_validador
    AFTER INSERT OR UPDATE ON validador
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr29_validador();

DROP TRIGGER IF EXISTS trg_rr29_comercio ON comercio;
CREATE CONSTRAINT TRIGGER trg_rr29_comercio
    AFTER INSERT OR UPDATE OF id_validador OR DELETE ON comercio
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr29_validador();

DROP TRIGGER IF EXISTS trg_rr29_guia ON guia;
CREATE CONSTRAINT TRIGGER trg_rr29_guia
    AFTER INSERT OR UPDATE OF id_validador OR DELETE ON guia
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr29_validador();

-- -----------------------------------------------------------------------------
-- RR-32: toda experiencia incluye al menos un hito o integra al menos un servicio.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr32_experiencia_contenido()
RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_titulo           experiencia.titulo%TYPE;
    v_fecha_activacion experiencia.fecha_activacion%TYPE;
BEGIN
    IF TG_TABLE_NAME = 'experiencia' THEN
        v_titulo           := NEW.titulo;
        v_fecha_activacion := NEW.fecha_activacion;
    ELSE
        v_titulo           := OLD.exp_titulo;
        v_fecha_activacion := OLD.exp_fecha_activacion;
    END IF;

    IF EXISTS (SELECT 1 FROM experiencia WHERE (titulo, fecha_activacion) = (v_titulo, v_fecha_activacion))
       AND NOT EXISTS (SELECT 1 FROM incluye WHERE (exp_titulo, exp_fecha_activacion) = (v_titulo, v_fecha_activacion))
       AND NOT EXISTS (SELECT 1 FROM integra WHERE (exp_titulo, exp_fecha_activacion) = (v_titulo, v_fecha_activacion)) THEN
        RAISE EXCEPTION 'RR-32: la experiencia "%" debe incluir al menos un hito o un servicio', v_titulo
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NULL;
END
$fn$;

DROP TRIGGER IF EXISTS trg_rr32_experiencia ON experiencia;
CREATE CONSTRAINT TRIGGER trg_rr32_experiencia
    AFTER INSERT OR UPDATE ON experiencia
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr32_experiencia_contenido();

DROP TRIGGER IF EXISTS trg_rr32_incluye ON incluye;
CREATE CONSTRAINT TRIGGER trg_rr32_incluye
    AFTER DELETE OR UPDATE ON incluye
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr32_experiencia_contenido();

DROP TRIGGER IF EXISTS trg_rr32_integra ON integra;
CREATE CONSTRAINT TRIGGER trg_rr32_integra
    AFTER DELETE OR UPDATE ON integra
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr32_experiencia_contenido();

-- -----------------------------------------------------------------------------
-- RR-33: los hitos que incluye una experiencia forman parte de su ruta.
--        Verifica OLD al eliminar o actualizar incluye_hito.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr33_hitos_de_la_ruta()
RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_invalidos integer;
    v_reg_ref   jsonb;
BEGIN
    IF TG_TABLE_NAME = 'incluye_hito' AND TG_OP IN ('DELETE', 'UPDATE') THEN
        v_reg_ref := to_jsonb(OLD);
    ELSE
        v_reg_ref := to_jsonb(NEW);
    END IF;

    SELECT count(*)
      INTO v_invalidos
      FROM incluye i
      JOIN experiencia e
        ON (e.titulo, e.fecha_activacion) = (i.exp_titulo, i.exp_fecha_activacion)
     WHERE NOT EXISTS (
               SELECT 1
                 FROM incluye_hito ih
                WHERE (ih.ruta_estado, ih.ruta_municipio, ih.ruta_nombre) =
                      (e.ruta_estado, e.ruta_municipio, e.ruta_nombre)
                  AND (ih.hito_estado, ih.hito_municipio, ih.hito_parroquia, ih.hito_nombre) =
                      (i.hito_estado, i.hito_municipio, i.hito_parroquia, i.hito_nombre)
           )
       AND CASE TG_TABLE_NAME
             WHEN 'incluye' THEN
                 (i.exp_titulo, i.hito_estado, i.hito_municipio, i.hito_parroquia, i.hito_nombre) =
                 (v_reg_ref ->> 'exp_titulo', v_reg_ref ->> 'hito_estado',
                  v_reg_ref ->> 'hito_municipio', v_reg_ref ->> 'hito_parroquia',
                  v_reg_ref ->> 'hito_nombre')
                 AND i.exp_fecha_activacion = (v_reg_ref ->> 'exp_fecha_activacion')::date
             WHEN 'experiencia' THEN
                 (e.titulo, e.fecha_activacion) =
                 (v_reg_ref ->> 'titulo', (v_reg_ref ->> 'fecha_activacion')::date)
             ELSE
                 (e.ruta_estado, e.ruta_municipio, e.ruta_nombre,
                  i.hito_estado, i.hito_municipio, i.hito_parroquia, i.hito_nombre) =
                 (v_reg_ref ->> 'ruta_estado', v_reg_ref ->> 'ruta_municipio', v_reg_ref ->> 'ruta_nombre',
                  v_reg_ref ->> 'hito_estado', v_reg_ref ->> 'hito_municipio',
                  v_reg_ref ->> 'hito_parroquia', v_reg_ref ->> 'hito_nombre')
           END;

    IF v_invalidos > 0 THEN
        RAISE EXCEPTION 'RR-33: los hitos que incluye una experiencia deben formar parte de la ruta sobre la que transcurre'
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NULL;
END
$fn$;

DROP TRIGGER IF EXISTS trg_rr33_incluye ON incluye;
CREATE CONSTRAINT TRIGGER trg_rr33_incluye
    AFTER INSERT OR UPDATE ON incluye
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr33_hitos_de_la_ruta();

DROP TRIGGER IF EXISTS trg_rr33_experiencia ON experiencia;
CREATE CONSTRAINT TRIGGER trg_rr33_experiencia
    AFTER INSERT OR UPDATE OF ruta_estado, ruta_municipio, ruta_nombre ON experiencia
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr33_hitos_de_la_ruta();

DROP TRIGGER IF EXISTS trg_rr33_incluye_hito ON incluye_hito;
CREATE CONSTRAINT TRIGGER trg_rr33_incluye_hito
    AFTER DELETE OR UPDATE ON incluye_hito
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr33_hitos_de_la_ruta();

-- -----------------------------------------------------------------------------
-- RR-36 y RR-37: el canje de una credencial ocurre dentro del horario autorizado.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr36_rr37_canje_en_horario()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $fn$
DECLARE
    v_dia_semana horario_visita.dia_semana%TYPE;
BEGIN
    IF NEW.fecha_hora_canje IS NULL THEN
        RETURN NEW;
    END IF;

    IF NEW.hito_nombre IS NOT NULL THEN
        v_dia_semana := (ARRAY['lunes','martes','miércoles','jueves','viernes','sábado','domingo'])
                        [extract(isodow FROM NEW.fecha_hora_canje)::int];
        IF NOT EXISTS (
            SELECT 1
              FROM horario_visita f
             WHERE (f.hito_estado, f.hito_municipio, f.hito_parroquia, f.hito_nombre) =
                   (NEW.hito_estado, NEW.hito_municipio, NEW.hito_parroquia, NEW.hito_nombre)
               AND f.dia_semana = v_dia_semana
               AND NEW.fecha_hora_canje::time BETWEEN f.hora_apertura AND f.hora_cierre
        ) THEN
            RAISE EXCEPTION 'RR-36: el canje (%) está fuera del horario de visita del hito', NEW.fecha_hora_canje
                USING ERRCODE = 'check_violation';
        END IF;
    ELSE
        IF NOT EXISTS (
            SELECT 1
              FROM comercio m
             WHERE m.rif = NEW.rif_comercio
               AND NEW.fecha_hora_canje::time BETWEEN m.hora_apertura AND m.hora_cierre
        ) THEN
            RAISE EXCEPTION 'RR-37: el canje (%) está fuera del horario de atención del comercio', NEW.fecha_hora_canje
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NEW;
END
$fn$;

DROP TRIGGER IF EXISTS trg_rr36_rr37_credencial ON credencial;
CREATE TRIGGER trg_rr36_rr37_credencial
    BEFORE INSERT OR UPDATE ON credencial
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr36_rr37_canje_en_horario();

-- -----------------------------------------------------------------------------
-- RR-47, RR-48 y RR-49: evaluación respaldada por recorrido o paso previo;
--                       verificacion_recorrido es un atributo derivado.
-- Autor: Luis
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr47_rr48_rr49_evaluacion()
RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_fecha_referencia evaluacion.fecha_emision%TYPE;
    v_tiene_respaldo   evaluacion.verificacion_recorrido%TYPE;
BEGIN
    v_fecha_referencia := COALESCE(NEW.fecha_emision, CURRENT_DATE);

    IF NEW.ruta_nombre IS NOT NULL THEN
        SELECT EXISTS (
                   SELECT 1
                     FROM realiza_fecha_hora f
                    WHERE (f.tipo_doc_visitante, f.num_doc_visitante) =
                          (NEW.tipo_doc_visitante, NEW.num_doc_visitante)
                      AND (f.ruta_estado, f.ruta_municipio, f.ruta_nombre) =
                          (NEW.ruta_estado, NEW.ruta_municipio, NEW.ruta_nombre)
                      AND f.fecha_hora::date <= v_fecha_referencia
               )
          INTO v_tiene_respaldo;

        IF NOT v_tiene_respaldo THEN
            RAISE EXCEPTION 'RR-47: el visitante no ha realizado la ruta antes de la fecha de emisión de la evaluación'
                USING ERRCODE = 'check_violation';
        END IF;
    ELSE
        SELECT EXISTS (
                   SELECT 1
                     FROM registra_fecha_hora f
                    WHERE (f.tipo_doc_visitante, f.num_doc_visitante) =
                          (NEW.tipo_doc_visitante, NEW.num_doc_visitante)
                      AND (f.hito_estado, f.hito_municipio, f.hito_parroquia, f.hito_nombre) =
                          (NEW.hito_estado, NEW.hito_municipio, NEW.hito_parroquia, NEW.hito_nombre)
                      AND f.fecha_hora::date <= v_fecha_referencia
               )
          INTO v_tiene_respaldo;

        IF NOT v_tiene_respaldo THEN
            RAISE EXCEPTION 'RR-48: el visitante no registró su paso por el hito antes de la fecha de emisión de la evaluación'
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    NEW.verificacion_recorrido := v_tiene_respaldo; -- RR-49 (derivado)
    RETURN NEW;
END
$fn$;

DROP TRIGGER IF EXISTS trg_rr47_rr48_rr49_evaluacion ON evaluacion;
CREATE TRIGGER trg_rr47_rr48_rr49_evaluacion
    BEFORE INSERT OR UPDATE ON evaluacion
    FOR EACH ROW
    EXECUTE FUNCTION fn_rr47_rr48_rr49_evaluacion();

-- -----------------------------------------------------------------------------
-- Procedimiento almacenado: canjear una credencial dentro de su horario.
-- Autor: Luis · RR-35, RR-36, RR-37
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_canjear_credencial(
    p_codigo  credencial.codigo_verificacion%TYPE,
    p_momento credencial.fecha_hora_canje%TYPE DEFAULT now()
)
LANGUAGE plpgsql AS $sp$
DECLARE
    v_estado credencial.estado%TYPE;
BEGIN
    SELECT estado
      INTO STRICT v_estado
      FROM credencial
     WHERE codigo_verificacion = p_codigo
       FOR UPDATE;

    IF v_estado <> 'emitido' THEN
        RAISE EXCEPTION 'La credencial % no se puede canjear: su estado es %', p_codigo, v_estado;
    END IF;

    UPDATE credencial
       SET estado = 'canjeado',
           fecha_hora_canje = p_momento
     WHERE codigo_verificacion = p_codigo;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE EXCEPTION 'La credencial % no existe', p_codigo;
    WHEN check_violation THEN
        RAISE;
END
$sp$;

-- -----------------------------------------------------------------------------
-- Procedimiento almacenado con cursor explícito: marca como 'vencido' las
-- credenciales en estado 'emitido' cuya fecha programada ya expiró.
-- Demuestra el ciclo completo: DECLARE CURSOR, OPEN, FETCH, EXIT WHEN,
-- WHERE CURRENT OF y CLOSE.
-- Autor: Luis · RR-34
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_vencer_credenciales_expiradas(
    p_fecha_corte    date DEFAULT CURRENT_DATE,
    INOUT p_vencidas   integer DEFAULT 0
)
LANGUAGE plpgsql AS $sp$
DECLARE
    c_credenciales CURSOR FOR
        SELECT codigo_verificacion
          FROM credencial
         WHERE estado = 'emitido'
           AND fecha_hora_visita IS NOT NULL
           AND fecha_hora_visita::date < p_fecha_corte
           FOR UPDATE;
    v_codigo credencial.codigo_verificacion%TYPE;
BEGIN
    p_vencidas := 0;

    OPEN c_credenciales;
    LOOP
        FETCH c_credenciales INTO v_codigo;
        EXIT WHEN NOT FOUND;

        UPDATE credencial
           SET estado = 'vencido'
         WHERE CURRENT OF c_credenciales;

        p_vencidas := p_vencidas + 1;
    END LOOP;
    CLOSE c_credenciales;
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Error al vencer credenciales expiradas: %', SQLERRM;
END
$sp$;

-- -----------------------------------------------------------------------------
-- Procedimiento almacenado: un visitante evalúa una ruta o un hito.
-- Autor: Luis · RR-45, RR-46, RR-47, RR-48, RR-49
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_registrar_evaluacion(
    p_codigo         evaluacion.codigo_resena%TYPE,
    p_tipo_doc       evaluacion.tipo_doc_visitante%TYPE,
    p_num_doc        evaluacion.num_doc_visitante%TYPE,
    p_calificacion   evaluacion.calificacion%TYPE,
    p_seguridad      evaluacion.indice_seguridad%TYPE,
    p_opinion        evaluacion.opinion%TYPE,
    p_ruta_estado    evaluacion.ruta_estado%TYPE DEFAULT NULL,
    p_ruta_municipio evaluacion.ruta_municipio%TYPE DEFAULT NULL,
    p_ruta           evaluacion.ruta_nombre%TYPE DEFAULT NULL,
    p_hito_estado    evaluacion.hito_estado%TYPE DEFAULT NULL,
    p_hito_municipio evaluacion.hito_municipio%TYPE DEFAULT NULL,
    p_hito_parroquia evaluacion.hito_parroquia%TYPE DEFAULT NULL,
    p_hito           evaluacion.hito_nombre%TYPE DEFAULT NULL
)
LANGUAGE plpgsql AS $sp$
BEGIN
    INSERT INTO evaluacion (
        codigo_resena, calificacion, indice_seguridad, fecha_emision, opinion,
        verificacion_recorrido, tipo_doc_visitante, num_doc_visitante,
        ruta_estado, ruta_municipio, ruta_nombre,
        hito_estado, hito_municipio, hito_parroquia, hito_nombre
    )
    VALUES (
        p_codigo, p_calificacion, p_seguridad, CURRENT_DATE, p_opinion,
        false, p_tipo_doc, p_num_doc,
        p_ruta_estado, p_ruta_municipio, p_ruta,
        p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito
    );
EXCEPTION
    WHEN unique_violation THEN
        RAISE EXCEPTION 'Ya existe una evaluación con el código %', p_codigo;
    WHEN check_violation THEN
        RAISE;
    WHEN foreign_key_violation THEN
        RAISE EXCEPTION 'El visitante, ruta o hito referido en la evaluación no existe';
END
$sp$;
