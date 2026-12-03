-- =============================================================================
--  RutasVenezuela · Ejecuta todo el proyecto SQL, en orden
--  Uso (desde esta carpeta):
--      psql -U <usuario> -d <base_de_datos> -f 00_ejecutar_todo.sql
--  Requiere psql (usa \ir) y PostgreSQL 16. Se detiene en el primer error.
--  Los archivos de Luis y Carlota estan comentados: se ejecutan solo al
--  descomentarlos (ver el encabezado de cada uno).
-- =============================================================================
\set ON_ERROR_STOP on
SET client_min_messages = warning;

\echo === 1. Esquema (DDL)
\ir 01_create.sql

\echo === 2. Integridad: triggers, funciones y procedimientos
\ir 02_integridad_mauricio.sql
\ir 02_integridad_carlota.sql
\ir 02_integridad_luis.sql

\echo === 3. Datos de prueba
\ir 03_insert_mauricio_a.sql
\ir 03_insert_luis_a.sql
\ir 03_insert_carlota_a.sql
\ir 03_insert_luis_b.sql
\ir 03_insert_mauricio_b.sql
\ir 03_insert_carlota_b.sql
\ir 03_insert_luis_c.sql

\echo === 4. Consultas de valor agregado
\ir 04_consultas_mauricio.sql
\ir 04_consultas_carlota.sql
\ir 04_consultas_luis.sql

\echo === 5. Reportes
\ir 05_reportes_mauricio.sql
\ir 05_reportes_carlota.sql
\ir 05_reportes_luis.sql

\echo === 6. Seguridad logica (roles, cuentas y privilegios)
\ir 06_seguridad.sql

\echo === 7. Pruebas (cada linea OK es una restriccion o consulta verificada)
\ir 07_pruebas_comun.sql
\ir 07_pruebas_mauricio.sql
\ir 07_pruebas_carlota.sql
\ir 07_pruebas_luis.sql

\echo === Listo
