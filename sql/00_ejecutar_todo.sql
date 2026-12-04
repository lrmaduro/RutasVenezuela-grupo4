-- =============================================================================
--  RutasVenezuela · Ejecuta todo el proyecto SQL, en orden
--  Uso (desde esta carpeta):
--      psql -U <usuario> -d <base_de_datos> -f 00_ejecutar_todo.sql
--  Requiere psql (usa \ir) y PostgreSQL 16. Se detiene en el primer error.
-- =============================================================================
\set ON_ERROR_STOP on
SET client_min_messages = warning;

\echo === 1. Eliminacion de objetos previos (DROP)
\ir 01_drop.sql

\echo === 2. Creacion de tablas y restricciones de dominio/clave (CREATE)
\ir 02_create.sql

\echo === 3. Restricciones de tabla y valores por defecto (ALTER)
\ir 03_alter.sql

\echo === 4. Indices de diseno fisico (INDEX)
\ir 04_indices.sql

\echo === 5. Integridad: triggers, funciones, procedimientos y cursores (PL/pgSQL)
\ir 05_integridad.sql

\echo === 6. Carga de datos de prueba (INSERT)
\ir 06_insert.sql

\echo === 7. Consultas de valor agregado (PL/pgSQL)
\ir 07_consultas.sql

\echo === 8. Reportes (vistas y funciones PL/pgSQL)
\ir 08_reportes.sql

\echo === 9. Seguridad logica: roles, cuentas y privilegios (DCL)
\ir 09_seguridad.sql

\echo === 10. Pruebas de aceptacion, rechazo, consultas y reportes
\ir 10_pruebas.sql

\echo === Listo
