-- =============================================================================
--  PARTE DE CARLOTA (comentada)
--  Todo el contenido de este archivo está dentro de un bloque de comentario para
--  que el gestor no lo ejecute. Para activarlo: borrar la línea que abre el
--  comentario (barra-asterisco, justo debajo de este encabezado) y la línea que
--  lo cierra (asterisco-barra, al final del archivo).
-- =============================================================================
/*
-- =============================================================================
--  RutasVenezuela · Integridad: triggers, procedimientos y funciones
--  Autor: Carlota
--  Reglas: RR-12, RR-13, RR-14, RR-15, RR-17, RR-18, RR-19, RR-20, RR-21, RR-22, RR-24, RR-50
--  Usa fn_exigir_minimo() definida en 02_integridad_mauricio.sql.
--  PostgreSQL 16 · lenguaje PL/pgSQL (equivalente de PL/SQL en este gestor)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- RR-12: toda vía permite al menos una modalidad de recorrido.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr12_via ON via;
CREATE CONSTRAINT TRIGGER trg_rr12_via AFTER INSERT OR UPDATE ON via
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-12', 'via', 'nombre_estado,nombre_municipio,nombre',
                                      'permite', 'via_estado,via_municipio,via_nombre');
DROP TRIGGER IF EXISTS trg_rr12_permite ON permite;
CREATE CONSTRAINT TRIGGER trg_rr12_permite AFTER DELETE OR UPDATE ON permite
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-12', 'via', 'nombre_estado,nombre_municipio,nombre',
                                      'permite', 'via_estado,via_municipio,via_nombre');

-- -----------------------------------------------------------------------------
-- RR-13: toda parada es adyacente a al menos una vía.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr13_parada ON parada;
CREATE CONSTRAINT TRIGGER trg_rr13_parada AFTER INSERT OR UPDATE ON parada
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-13', 'parada', 'codigo_terminal', 'adyacente_a', 'codigo_terminal');
DROP TRIGGER IF EXISTS trg_rr13_adyacente_a ON adyacente_a;
CREATE CONSTRAINT TRIGGER trg_rr13_adyacente_a AFTER DELETE OR UPDATE ON adyacente_a
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-13', 'parada', 'codigo_terminal', 'adyacente_a', 'codigo_terminal');

-- -----------------------------------------------------------------------------
-- RR-14: una parada activa tiene al menos una vía adyacente habilitada.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr14_parada_activa() RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_malas text;
BEGIN
    IF TG_TABLE_NAME = 'parada' THEN
        SELECT string_agg(p.codigo_terminal, ', ') INTO v_malas
          FROM parada p
         WHERE p.codigo_terminal = NEW.codigo_terminal AND p.estado_operativo = 'activa'
           AND NOT EXISTS (SELECT 1 FROM adyacente_a a JOIN via v
                             ON (v.nombre_estado, v.nombre_municipio, v.nombre) = (a.via_estado, a.via_municipio, a.via_nombre)
                            WHERE a.codigo_terminal = p.codigo_terminal AND v.estado_habilitacion = 'habilitada');
    ELSIF TG_TABLE_NAME = 'adyacente_a' THEN
        SELECT string_agg(p.codigo_terminal, ', ') INTO v_malas
          FROM parada p
         WHERE p.codigo_terminal = OLD.codigo_terminal AND p.estado_operativo = 'activa'
           AND NOT EXISTS (SELECT 1 FROM adyacente_a a JOIN via v
                             ON (v.nombre_estado, v.nombre_municipio, v.nombre) = (a.via_estado, a.via_municipio, a.via_nombre)
                            WHERE a.codigo_terminal = p.codigo_terminal AND v.estado_habilitacion = 'habilitada');
    ELSE  -- via: se revisan las paradas adyacentes a la vía modificada
        SELECT string_agg(p.codigo_terminal, ', ') INTO v_malas
          FROM parada p
         WHERE p.estado_operativo = 'activa'
           AND EXISTS (SELECT 1 FROM adyacente_a x
                        WHERE x.codigo_terminal = p.codigo_terminal
                          AND (x.via_estado, x.via_municipio, x.via_nombre) = (NEW.nombre_estado, NEW.nombre_municipio, NEW.nombre))
           AND NOT EXISTS (SELECT 1 FROM adyacente_a a JOIN via v
                             ON (v.nombre_estado, v.nombre_municipio, v.nombre) = (a.via_estado, a.via_municipio, a.via_nombre)
                            WHERE a.codigo_terminal = p.codigo_terminal AND v.estado_habilitacion = 'habilitada');
    END IF;
    IF v_malas IS NOT NULL THEN
        RAISE EXCEPTION 'RR-14: la parada activa % no tiene ninguna vía adyacente habilitada', v_malas
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NULL;
END
$fn$;
DROP TRIGGER IF EXISTS trg_rr14_parada ON parada;
CREATE CONSTRAINT TRIGGER trg_rr14_parada AFTER INSERT OR UPDATE ON parada
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr14_parada_activa();
DROP TRIGGER IF EXISTS trg_rr14_adyacente_a ON adyacente_a;
CREATE CONSTRAINT TRIGGER trg_rr14_adyacente_a AFTER DELETE OR UPDATE ON adyacente_a
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr14_parada_activa();
DROP TRIGGER IF EXISTS trg_rr14_via ON via;
CREATE CONSTRAINT TRIGGER trg_rr14_via AFTER UPDATE OF estado_habilitacion ON via
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr14_parada_activa();

-- -----------------------------------------------------------------------------
-- RR-15: una parada no es transbordo de una ruta si la vía que comparte con esa
--        ruta (adyacente a la parada y recorrida por la ruta) tiene cierre total.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr15_transbordo() RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_n integer;
    j   jsonb := to_jsonb(NEW);   -- se lee por nombre porque el trigger sirve a varias tablas
BEGIN
    SELECT count(*) INTO v_n
      FROM incluye_parada ip
      JOIN adyacente_a a ON a.codigo_terminal = ip.codigo_terminal
      JOIN transcurrido t ON (t.ruta_estado, t.ruta_municipio, t.ruta_nombre) = (ip.ruta_estado, ip.ruta_municipio, ip.ruta_nombre)
                         AND (t.via_estado, t.via_municipio, t.via_nombre) = (a.via_estado, a.via_municipio, a.via_nombre)
      JOIN via v ON (v.nombre_estado, v.nombre_municipio, v.nombre) = (a.via_estado, a.via_municipio, a.via_nombre)
     WHERE v.estado_habilitacion = 'cierre total por mantenimiento'
       AND CASE TG_TABLE_NAME
             WHEN 'incluye_parada' THEN (ip.ruta_estado, ip.ruta_municipio, ip.ruta_nombre, ip.codigo_terminal) =
                                        (j->>'ruta_estado', j->>'ruta_municipio', j->>'ruta_nombre', j->>'codigo_terminal')
             WHEN 'adyacente_a'    THEN (a.codigo_terminal, a.via_estado, a.via_municipio, a.via_nombre) =
                                        (j->>'codigo_terminal', j->>'via_estado', j->>'via_municipio', j->>'via_nombre')
             WHEN 'transcurrido'   THEN (t.ruta_estado, t.ruta_municipio, t.ruta_nombre, t.via_estado, t.via_municipio, t.via_nombre) =
                                        (j->>'ruta_estado', j->>'ruta_municipio', j->>'ruta_nombre', j->>'via_estado', j->>'via_municipio', j->>'via_nombre')
             ELSE (v.nombre_estado, v.nombre_municipio, v.nombre) = (j->>'nombre_estado', j->>'nombre_municipio', j->>'nombre')
           END;
    IF v_n > 0 THEN
        RAISE EXCEPTION 'RR-15: una parada no puede ser transbordo de una ruta cuya vía compartida tiene cierre total por mantenimiento'
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NULL;
END
$fn$;
DROP TRIGGER IF EXISTS trg_rr15_incluye_parada ON incluye_parada;
CREATE CONSTRAINT TRIGGER trg_rr15_incluye_parada AFTER INSERT OR UPDATE ON incluye_parada
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr15_transbordo();
DROP TRIGGER IF EXISTS trg_rr15_adyacente_a ON adyacente_a;
CREATE CONSTRAINT TRIGGER trg_rr15_adyacente_a AFTER INSERT OR UPDATE ON adyacente_a
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr15_transbordo();
DROP TRIGGER IF EXISTS trg_rr15_transcurrido ON transcurrido;
CREATE CONSTRAINT TRIGGER trg_rr15_transcurrido AFTER INSERT OR UPDATE ON transcurrido
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr15_transbordo();
DROP TRIGGER IF EXISTS trg_rr15_via ON via;
CREATE CONSTRAINT TRIGGER trg_rr15_via AFTER UPDATE OF estado_habilitacion ON via
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr15_transbordo();

-- -----------------------------------------------------------------------------
-- RR-17: toda ruta es fija o dinámica, y no ambas (especialización total y
--        disjunta). Las FK garantizan a lo sumo una fila por tabla; este trigger
--        exige exactamente una entre las dos.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr17_ruta_fija_o_dinamica() RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_e text; v_m text; v_n text; v_cuenta integer;
BEGIN
    IF TG_TABLE_NAME = 'ruta' THEN
        v_e := NEW.nombre_estado; v_m := NEW.nombre_municipio; v_n := NEW.nombre;
    ELSIF TG_OP = 'DELETE' THEN
        v_e := OLD.ruta_estado; v_m := OLD.ruta_municipio; v_n := OLD.ruta_nombre;
    ELSE
        v_e := NEW.ruta_estado; v_m := NEW.ruta_municipio; v_n := NEW.ruta_nombre;
    END IF;
    IF EXISTS (SELECT 1 FROM ruta WHERE (nombre_estado, nombre_municipio, nombre) = (v_e, v_m, v_n)) THEN
        SELECT (SELECT count(*) FROM fija WHERE (ruta_estado, ruta_municipio, ruta_nombre) = (v_e, v_m, v_n))
             + (SELECT count(*) FROM dinamica WHERE (ruta_estado, ruta_municipio, ruta_nombre) = (v_e, v_m, v_n))
          INTO v_cuenta;
        IF v_cuenta <> 1 THEN
            RAISE EXCEPTION 'RR-17: la ruta % (%, %) debe ser fija o dinámica, y no ambas', v_n, v_m, v_e
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NULL;
END
$fn$;
DROP TRIGGER IF EXISTS trg_rr17_ruta ON ruta;
CREATE CONSTRAINT TRIGGER trg_rr17_ruta AFTER INSERT OR UPDATE ON ruta
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr17_ruta_fija_o_dinamica();
DROP TRIGGER IF EXISTS trg_rr17_fija ON fija;
CREATE CONSTRAINT TRIGGER trg_rr17_fija AFTER INSERT OR UPDATE OR DELETE ON fija
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr17_ruta_fija_o_dinamica();
DROP TRIGGER IF EXISTS trg_rr17_dinamica ON dinamica;
CREATE CONSTRAINT TRIGGER trg_rr17_dinamica AFTER INSERT OR UPDATE OR DELETE ON dinamica
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr17_ruta_fija_o_dinamica();

-- -----------------------------------------------------------------------------
-- RR-18: toda ruta incluye al menos un hito.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr18_ruta ON ruta;
CREATE CONSTRAINT TRIGGER trg_rr18_ruta AFTER INSERT OR UPDATE ON ruta
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-18', 'ruta', 'nombre_estado,nombre_municipio,nombre',
                                      'incluye_hito', 'ruta_estado,ruta_municipio,ruta_nombre');
DROP TRIGGER IF EXISTS trg_rr18_incluye_hito ON incluye_hito;
CREATE CONSTRAINT TRIGGER trg_rr18_incluye_hito AFTER DELETE OR UPDATE ON incluye_hito
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-18', 'ruta', 'nombre_estado,nombre_municipio,nombre',
                                      'incluye_hito', 'ruta_estado,ruta_municipio,ruta_nombre');

-- -----------------------------------------------------------------------------
-- RR-19: toda ruta transcurre por al menos una vía.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr19_ruta ON ruta;
CREATE CONSTRAINT TRIGGER trg_rr19_ruta AFTER INSERT OR UPDATE ON ruta
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-19', 'ruta', 'nombre_estado,nombre_municipio,nombre',
                                      'transcurrido', 'ruta_estado,ruta_municipio,ruta_nombre');
DROP TRIGGER IF EXISTS trg_rr19_transcurrido ON transcurrido;
CREATE CONSTRAINT TRIGGER trg_rr19_transcurrido AFTER DELETE OR UPDATE ON transcurrido
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-19', 'ruta', 'nombre_estado,nombre_municipio,nombre',
                                      'transcurrido', 'ruta_estado,ruta_municipio,ruta_nombre');

-- -----------------------------------------------------------------------------
-- RR-20: toda ruta dinámica tiene al menos una modalidad preferida.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr20_dinamica ON dinamica;
CREATE CONSTRAINT TRIGGER trg_rr20_dinamica AFTER INSERT OR UPDATE ON dinamica
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-20', 'dinamica', 'ruta_estado,ruta_municipio,ruta_nombre',
                                      'prefiere', 'ruta_estado,ruta_municipio,ruta_nombre');
DROP TRIGGER IF EXISTS trg_rr20_prefiere ON prefiere;
CREATE CONSTRAINT TRIGGER trg_rr20_prefiere AFTER DELETE OR UPDATE ON prefiere
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-20', 'dinamica', 'ruta_estado,ruta_municipio,ruta_nombre',
                                      'prefiere', 'ruta_estado,ruta_municipio,ruta_nombre');

-- -----------------------------------------------------------------------------
-- RR-21 y RR-22: los hitos y paradas de una ruta forman una secuencia 1..n sin
--                huecos ni repetidos (RR-21) y son al menos dos elementos (RR-22).
-- Autor: Carlota
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rr21_rr22_secuencia() RETURNS trigger
LANGUAGE plpgsql AS $fn$
DECLARE
    v_e text; v_m text; v_n text;
    v_total integer; v_distintos integer; v_min integer; v_max integer;
BEGIN
    IF TG_TABLE_NAME = 'ruta' THEN
        v_e := NEW.nombre_estado; v_m := NEW.nombre_municipio; v_n := NEW.nombre;
    ELSIF TG_OP = 'DELETE' THEN
        v_e := OLD.ruta_estado; v_m := OLD.ruta_municipio; v_n := OLD.ruta_nombre;
    ELSE
        v_e := NEW.ruta_estado; v_m := NEW.ruta_municipio; v_n := NEW.ruta_nombre;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM ruta WHERE (nombre_estado, nombre_municipio, nombre) = (v_e, v_m, v_n)) THEN
        RETURN NULL;   -- la ruta se está eliminando
    END IF;
    SELECT count(*), count(DISTINCT orden), min(orden), max(orden)
      INTO v_total, v_distintos, v_min, v_max
      FROM (SELECT orden FROM incluye_hito
             WHERE (ruta_estado, ruta_municipio, ruta_nombre) = (v_e, v_m, v_n)
            UNION ALL
            SELECT orden FROM incluye_parada
             WHERE (ruta_estado, ruta_municipio, ruta_nombre) = (v_e, v_m, v_n)) s;
    IF v_total < 2 THEN
        RAISE EXCEPTION 'RR-22: la ruta % (%, %) debe tener al menos dos elementos (hitos o paradas)', v_n, v_m, v_e
            USING ERRCODE = 'check_violation';
    END IF;
    IF v_distintos <> v_total OR v_min <> 1 OR v_max <> v_total THEN
        RAISE EXCEPTION 'RR-21: el orden de la ruta % (%, %) debe ser la secuencia 1..% sin repetidos ni huecos', v_n, v_m, v_e, v_total
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NULL;
END
$fn$;
DROP TRIGGER IF EXISTS trg_rr21_ruta ON ruta;
CREATE CONSTRAINT TRIGGER trg_rr21_ruta AFTER INSERT OR UPDATE ON ruta
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr21_rr22_secuencia();
DROP TRIGGER IF EXISTS trg_rr21_incluye_hito ON incluye_hito;
CREATE CONSTRAINT TRIGGER trg_rr21_incluye_hito AFTER INSERT OR UPDATE OR DELETE ON incluye_hito
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr21_rr22_secuencia();
DROP TRIGGER IF EXISTS trg_rr21_incluye_parada ON incluye_parada;
CREATE CONSTRAINT TRIGGER trg_rr21_incluye_parada AFTER INSERT OR UPDATE OR DELETE ON incluye_parada
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION fn_rr21_rr22_secuencia();

-- -----------------------------------------------------------------------------
-- RR-24: todo recorrido realizado tiene al menos una fecha y hora.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr24_realiza ON realiza;
CREATE CONSTRAINT TRIGGER trg_rr24_realiza AFTER INSERT OR UPDATE ON realiza
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-24', 'realiza',
        'tipo_doc_visitante,num_doc_visitante,ruta_estado,ruta_municipio,ruta_nombre',
        'realiza_fecha_hora', 'tipo_doc_visitante,num_doc_visitante,ruta_estado,ruta_municipio,ruta_nombre');
DROP TRIGGER IF EXISTS trg_rr24_realiza_fecha_hora ON realiza_fecha_hora;
CREATE CONSTRAINT TRIGGER trg_rr24_realiza_fecha_hora AFTER DELETE OR UPDATE ON realiza_fecha_hora
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-24', 'realiza',
        'tipo_doc_visitante,num_doc_visitante,ruta_estado,ruta_municipio,ruta_nombre',
        'realiza_fecha_hora', 'tipo_doc_visitante,num_doc_visitante,ruta_estado,ruta_municipio,ruta_nombre');

-- -----------------------------------------------------------------------------
-- RR-50: toda ruta pertenece a al menos una categoría.
-- Autor: Carlota
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_rr50_ruta ON ruta;
CREATE CONSTRAINT TRIGGER trg_rr50_ruta AFTER INSERT OR UPDATE ON ruta
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-50', 'ruta', 'nombre_estado,nombre_municipio,nombre',
                                      'categoriza', 'ruta_estado,ruta_municipio,ruta_nombre');
DROP TRIGGER IF EXISTS trg_rr50_categoriza ON categoriza;
CREATE CONSTRAINT TRIGGER trg_rr50_categoriza AFTER DELETE OR UPDATE ON categoriza
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW
    EXECUTE FUNCTION fn_exigir_minimo('RR-50', 'ruta', 'nombre_estado,nombre_municipio,nombre',
                                      'categoriza', 'ruta_estado,ruta_municipio,ruta_nombre');

-- -----------------------------------------------------------------------------
-- Procedimiento: registrar que un visitante realizó una ruta en una fecha y hora.
-- Crea el vínculo (realiza) si no existe y agrega la fecha y hora (RR-24).
-- Autor: Carlota · RR-24
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_registrar_recorrido(p_tipo_doc varchar, p_num_doc varchar,
                                                   p_estado varchar, p_municipio varchar, p_ruta varchar,
                                                   p_momento timestamp DEFAULT now())
LANGUAGE plpgsql AS $sp$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM ruta WHERE (nombre_estado, nombre_municipio, nombre) = (p_estado, p_municipio, p_ruta)) THEN
        RAISE EXCEPTION 'La ruta % no existe en %, %', p_ruta, p_municipio, p_estado;
    END IF;
    INSERT INTO realiza (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre)
    VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_ruta)
    ON CONFLICT DO NOTHING;
    INSERT INTO realiza_fecha_hora (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre, fecha_hora)
    VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_ruta, p_momento);
END
$sp$;

-- -----------------------------------------------------------------------------
-- Función: ¿la parada puede ofrecerse como transbordo de la ruta? (RR-14, RR-15)
-- Autor: Carlota · RR-14, RR-15
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_parada_habilitada_transbordo(p_codigo varchar, p_estado varchar, p_municipio varchar, p_ruta varchar)
RETURNS boolean
LANGUAGE sql STABLE AS $fn$
    SELECT p.estado_operativo = 'activa'
           AND EXISTS (SELECT 1 FROM adyacente_a a JOIN via v
                         ON (v.nombre_estado, v.nombre_municipio, v.nombre) = (a.via_estado, a.via_municipio, a.via_nombre)
                        WHERE a.codigo_terminal = p.codigo_terminal AND v.estado_habilitacion = 'habilitada')
           AND NOT EXISTS (SELECT 1 FROM adyacente_a a
                             JOIN transcurrido t ON (t.via_estado, t.via_municipio, t.via_nombre) = (a.via_estado, a.via_municipio, a.via_nombre)
                             JOIN via v ON (v.nombre_estado, v.nombre_municipio, v.nombre) = (a.via_estado, a.via_municipio, a.via_nombre)
                            WHERE a.codigo_terminal = p.codigo_terminal
                              AND (t.ruta_estado, t.ruta_municipio, t.ruta_nombre) = (p_estado, p_municipio, p_ruta)
                              AND v.estado_habilitacion = 'cierre total por mantenimiento')
      FROM parada p
     WHERE p.codigo_terminal = p_codigo;
$fn$;
*/
