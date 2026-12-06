-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  00_ejecutar_todo.sql · Carga todo el proyecto con psql, desde la carpeta sql/:
--      psql -U postgres -c "CREATE DATABASE rutas_venezuela"
--      psql -U postgres -d rutas_venezuela -f 00_ejecutar_todo.sql
--  En pgAdmin se usa rutasvenezuela_completo.sql, que no tiene órdenes de psql.
-- =============================================================================
-- Autor: Luis
\set ON_ERROR_STOP on
\encoding UTF8

\i 01_drop.sql
\i 02_create.sql
\i 03_alter.sql
\i 04_indices.sql
\i 05_integridad.sql
\i 06_insert.sql
\i 07_consultas.sql
\i 08_reportes.sql
\i 09_seguridad.sql

-- Las pruebas provocan errores a propósito, por eso se ejecutan aparte:
--     psql -U postgres -d rutas_venezuela -f 10_pruebas.sql
