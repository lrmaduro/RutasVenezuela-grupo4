-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  01_drop.sql · Borra las 48 tablas en orden inverso a su creación.
--  CASCADE arrastra las vistas, triggers y restricciones que dependen de ellas.
--  Los usuarios y roles se borran al inicio de 09_seguridad.sql.
-- =============================================================================

-- Autor: Mauricio
DROP TABLE IF EXISTS evaluacion                CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS incidencia                CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS integra                   CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS credencial                CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS servicio                  CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS incluye                   CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS experiencia               CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS realiza_fecha_hora        CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS realiza                   CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS adscrito_a                CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS transcurrido              CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS incluye_parada            CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS incluye_hito              CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS categoriza                CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS prefiere                  CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS dinamica                  CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS fija                      CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS ruta                      CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS cercana_a                 CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS adyacente_a               CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS parada                    CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS permite                   CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS via_tridimensionalidad    CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS via                       CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS modalidad                 CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS registra_fecha_hora       CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS registra                  CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS anclaje_hipervinculo      CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS anclaje                   CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS programa                  CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS evento                    CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS clasificado_en            CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS categoria                 CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS horario_visita            CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS hito                      CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS institucion               CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS comercio                  CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS domina                    CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS guia_especialidad         CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS guia                      CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS visitante_accesibilidad   CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS visitante                 CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS validador                 CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS generador                 CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS idioma                    CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS parroquia                 CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS municipio                 CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP TABLE IF EXISTS estado                    CASCADE;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
