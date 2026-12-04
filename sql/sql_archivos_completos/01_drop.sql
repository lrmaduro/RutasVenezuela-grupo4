-- =============================================================================
--  RutasVenezuela · Eliminación de objetos (DROP)
--  Elimina vistas, procedimientos, funciones y las 48 tablas en orden inverso
--  de dependencias para garantizar re-ejecución limpia.
--  Autores por módulo:
--    Mauricio : Territorio, Patrimonio y RA, Incidencias, Seguridad
--    Carlota  : Red de movilidad, Rutas
--    Luis     : Actores, Oferta y acceso, Evaluaciones
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Vistas
-- -----------------------------------------------------------------------------
-- Autor: Mauricio
DROP VIEW IF EXISTS vw_institucion_publico         CASCADE;
DROP VIEW IF EXISTS vw_guia_publico                CASCADE;
DROP VIEW IF EXISTS vw_comercio_publico            CASCADE;
DROP VIEW IF EXISTS vw_visitante_publico           CASCADE;
DROP VIEW IF EXISTS v_incidencia_vencida           CASCADE;
DROP VIEW IF EXISTS vw_incidencias_vigentes        CASCADE;
DROP VIEW IF EXISTS v_rep02_conservacion_hitos     CASCADE;

-- Autor: Carlota
DROP VIEW IF EXISTS v_rep05_desempeno_rutas        CASCADE;
DROP VIEW IF EXISTS v_rep07_disponibilidad_paradas CASCADE;

-- Autor: Luis
DROP VIEW IF EXISTS v_rep06_experiencias           CASCADE;

-- -----------------------------------------------------------------------------
-- 2. Procedimientos almacenados y funciones
-- -----------------------------------------------------------------------------
-- Autor: Mauricio
DROP PROCEDURE IF EXISTS sp_registrar_paso                CASCADE;
DROP PROCEDURE IF EXISTS sp_verificar_incidencia          CASCADE;
DROP PROCEDURE IF EXISTS sp_resolver_incidencia           CASCADE;
DROP FUNCTION  IF EXISTS fn_c01_ficha_hito                CASCADE;
DROP FUNCTION  IF EXISTS fn_c05_ra_cercanos               CASCADE;
DROP FUNCTION  IF EXISTS fn_rep04_incidencias             CASCADE;
DROP FUNCTION  IF EXISTS fn_hito_abierto                  CASCADE;
DROP FUNCTION  IF EXISTS fn_distancia_km                  CASCADE;
DROP FUNCTION  IF EXISTS fn_exigir_minimo                 CASCADE;
DROP FUNCTION  IF EXISTS fn_rr42_incidencia_preliminar    CASCADE;
DROP FUNCTION  IF EXISTS fn_rr44_incidencia_vigente       CASCADE;

-- Autor: Carlota
DROP PROCEDURE IF EXISTS sp_registrar_recorrido           CASCADE;
DROP FUNCTION  IF EXISTS fn_c02_rutas_por_categoria       CASCADE;
DROP FUNCTION  IF EXISTS fn_c06_paradas_de_ruta           CASCADE;
DROP FUNCTION  IF EXISTS fn_rep01_afluencia               CASCADE;
DROP FUNCTION  IF EXISTS fn_rep05_desempeno_rutas         CASCADE;
DROP FUNCTION  IF EXISTS fn_parada_habilitada_transbordo  CASCADE;
DROP FUNCTION  IF EXISTS fn_rr14_parada_activa            CASCADE;
DROP FUNCTION  IF EXISTS fn_rr15_transbordo               CASCADE;
DROP FUNCTION  IF EXISTS fn_rr17_ruta_fija_o_dinamica     CASCADE;
DROP FUNCTION  IF EXISTS fn_rr21_rr22_secuencia           CASCADE;

-- Autor: Luis
DROP PROCEDURE IF EXISTS sp_canjear_credencial            CASCADE;
DROP PROCEDURE IF EXISTS sp_registrar_evaluacion          CASCADE;
DROP PROCEDURE IF EXISTS sp_vencer_credenciales_expiradas CASCADE;
DROP FUNCTION  IF EXISTS fn_c03_servicios_en_recorrido    CASCADE;
DROP FUNCTION  IF EXISTS fn_c04_valoraciones_ruta         CASCADE;
DROP FUNCTION  IF EXISTS fn_c07_validar_credencial        CASCADE;
DROP FUNCTION  IF EXISTS fn_c07_experiencias_vigentes     CASCADE;
DROP FUNCTION  IF EXISTS fn_rep03_demanda_servicios       CASCADE;
DROP FUNCTION  IF EXISTS fn_rr28_generador                CASCADE;
DROP FUNCTION  IF EXISTS fn_rr29_validador                CASCADE;
DROP FUNCTION  IF EXISTS fn_rr32_experiencia_contenido    CASCADE;
DROP FUNCTION  IF EXISTS fn_rr33_hitos_de_la_ruta         CASCADE;
DROP FUNCTION  IF EXISTS fn_rr36_rr37_canje_en_horario    CASCADE;
DROP FUNCTION  IF EXISTS fn_rr47_rr48_rr49_evaluacion     CASCADE;

-- -----------------------------------------------------------------------------
-- 3. Tablas (orden inverso al de creación)
-- -----------------------------------------------------------------------------
-- Módulo 8. Evaluaciones · Autor: Luis
DROP TABLE IF EXISTS evaluacion               CASCADE;

-- Módulo 7. Incidencias · Autor: Mauricio
DROP TABLE IF EXISTS incidencia               CASCADE;

-- Módulo 6. Oferta y acceso · Autor: Luis
DROP TABLE IF EXISTS integra                  CASCADE;
DROP TABLE IF EXISTS credencial               CASCADE;
DROP TABLE IF EXISTS servicio                 CASCADE;
DROP TABLE IF EXISTS incluye                  CASCADE;
DROP TABLE IF EXISTS experiencia              CASCADE;

-- Módulo 4. Rutas · Autor: Carlota
DROP TABLE IF EXISTS realiza_fecha_hora       CASCADE;
DROP TABLE IF EXISTS realiza                  CASCADE;
DROP TABLE IF EXISTS adscrito_a               CASCADE;
DROP TABLE IF EXISTS transcurrido             CASCADE;
DROP TABLE IF EXISTS incluye_parada           CASCADE;
DROP TABLE IF EXISTS incluye_hito             CASCADE;
DROP TABLE IF EXISTS categoriza               CASCADE;
DROP TABLE IF EXISTS prefiere                 CASCADE;
DROP TABLE IF EXISTS dinamica                 CASCADE;
DROP TABLE IF EXISTS fija                     CASCADE;
DROP TABLE IF EXISTS ruta                     CASCADE;

-- Módulo 3. Red de movilidad · Autor: Carlota
DROP TABLE IF EXISTS cercana_a                CASCADE;
DROP TABLE IF EXISTS adyacente_a              CASCADE;
DROP TABLE IF EXISTS parada                   CASCADE;
DROP TABLE IF EXISTS permite                  CASCADE;
DROP TABLE IF EXISTS via_tridimensionalidad   CASCADE;
DROP TABLE IF EXISTS via                      CASCADE;
DROP TABLE IF EXISTS modalidad                CASCADE;

-- Módulo 2. Patrimonio y RA · Autor: Mauricio
DROP TABLE IF EXISTS registra_fecha_hora      CASCADE;
DROP TABLE IF EXISTS registra                 CASCADE;
DROP TABLE IF EXISTS anclaje_hipervinculo     CASCADE;
DROP TABLE IF EXISTS anclaje                  CASCADE;
DROP TABLE IF EXISTS programa                 CASCADE;
DROP TABLE IF EXISTS evento                   CASCADE;
DROP TABLE IF EXISTS clasificado_en           CASCADE;
DROP TABLE IF EXISTS categoria                CASCADE;
DROP TABLE IF EXISTS horario_visita           CASCADE;
DROP TABLE IF EXISTS hito                     CASCADE;

-- Módulo 5. Actores · Autor: Luis
DROP TABLE IF EXISTS institucion              CASCADE;
DROP TABLE IF EXISTS comercio                 CASCADE;
DROP TABLE IF EXISTS domina                   CASCADE;
DROP TABLE IF EXISTS guia_especialidad        CASCADE;
DROP TABLE IF EXISTS guia                     CASCADE;
DROP TABLE IF EXISTS visitante_accesibilidad  CASCADE;
DROP TABLE IF EXISTS visitante                CASCADE;
DROP TABLE IF EXISTS validador                CASCADE;
DROP TABLE IF EXISTS generador                CASCADE;
DROP TABLE IF EXISTS idioma                   CASCADE;

-- Módulo 1. Territorio · Autor: Mauricio
DROP TABLE IF EXISTS parroquia                CASCADE;
DROP TABLE IF EXISTS municipio                CASCADE;
DROP TABLE IF EXISTS estado                   CASCADE;
