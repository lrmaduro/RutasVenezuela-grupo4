-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  11_jobs.sql · Tarea diaria que marca como vencidas las credenciales emitidas
--  cuya fecha de visita ya pasó. Equivale a un DBMS_SCHEDULER de Oracle.
--
--  Solo para Supabase: usa la extensión pg_cron, que el PostgreSQL instalado en
--  una PC no trae. Por eso no está en 00_ejecutar_todo.sql ni en
--  rutasvenezuela_completo.sql. Se ejecuta una vez, después de cargar el proyecto.
--  Para saber si el servidor la tiene:
--      SELECT name FROM pg_available_extensions WHERE name = 'pg_cron';
--  En una base local se llama al procedimiento a mano:
--      CALL sp_vencer_credenciales_expiradas(CURRENT_DATE, NULL);
-- =============================================================================

-- Autor: Luis
CREATE EXTENSION IF NOT EXISTS pg_cron;   -- excepción: extensión para programar tareas por tiempo

-- Todos los días a las 04:05 UTC (00:05 en Venezuela). Si la tarea ya existe,
-- cron.schedule la reemplaza.
-- Autor: Luis
SELECT cron.schedule(   -- excepción: función de pg_cron
    'vencer_credenciales',
    '5 4 * * *',
    'CALL sp_vencer_credenciales_expiradas(CURRENT_DATE, NULL)'   -- excepción: CURRENT_DATE como fecha de corte
);
