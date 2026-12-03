-- =============================================================================
--  RutasVenezuela · Pruebas: funciones auxiliares (viven solo en la sesión)
--  Autor: Mauricio
--  pg_temp.prueba(nombre, sql, error_esperado)
--      Ejecuta el SQL, fuerza la comprobación de las restricciones diferidas y
--      deshace todo. Si error_esperado es NULL, el SQL debe terminar sin error;
--      si no, debe fallar con un mensaje que contenga ese texto.
--  pg_temp.verifica(nombre, condicion)
--      Comprueba una condición sobre los datos cargados.
--  Una prueba que falla detiene el script con ERROR.
-- =============================================================================
CREATE OR REPLACE FUNCTION pg_temp.prueba(p_nombre text, p_sql text, p_error text DEFAULT NULL)
RETURNS void LANGUAGE plpgsql AS $fn$
DECLARE
    v_msg text;
BEGIN
    BEGIN
        EXECUTE p_sql;
        EXECUTE 'SET CONSTRAINTS ALL IMMEDIATE';
        RAISE EXCEPTION USING ERRCODE = 'P0099', MESSAGE = '__sin_error__';
    EXCEPTION WHEN OTHERS THEN
        v_msg := SQLERRM;
    END;
    IF p_error IS NULL THEN
        IF v_msg = '__sin_error__' THEN
            RAISE INFO 'OK     %', p_nombre;
        ELSE
            RAISE EXCEPTION 'FALLO  %: no debía fallar y falló con: %', p_nombre, v_msg;
        END IF;
    ELSE
        IF v_msg = '__sin_error__' THEN
            RAISE EXCEPTION 'FALLO  %: debía fallar con "%" y no falló', p_nombre, p_error;
        ELSIF v_msg LIKE '%' || p_error || '%' THEN
            RAISE INFO 'OK     % (rechazado: %)', p_nombre, p_error;
        ELSE
            RAISE EXCEPTION 'FALLO  %: debía fallar con "%" pero falló con: %', p_nombre, p_error, v_msg;
        END IF;
    END IF;
END
$fn$;

CREATE OR REPLACE FUNCTION pg_temp.verifica(p_nombre text, p_condicion boolean)
RETURNS void LANGUAGE plpgsql AS $fn$
BEGIN
    IF COALESCE(p_condicion, false) THEN
        RAISE INFO 'OK     %', p_nombre;
    ELSE
        RAISE EXCEPTION 'FALLO  %', p_nombre;
    END IF;
END
$fn$;
