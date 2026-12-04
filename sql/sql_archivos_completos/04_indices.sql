-- =============================================================================
--  RutasVenezuela · Diseño Físico e Índices (CREATE INDEX)
--  B+-tree secundarios, compuestos (respetando prefijo izquierdo) y basados en
--  funciones (UPPER). No se crean índices bitmap sobre columnas de alta
--  cardinalidad (cédula/RIF) ni índices excesivos que penalicen inserciones.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Índices de Patrimonio, RA e Incidencias (Autor: Mauricio)
-- -----------------------------------------------------------------------------
-- Índice basado en funciones para búsquedas de hitos sin distinción de mayúsculas (evita Table Scan).
-- Autor: Mauricio
CREATE INDEX idx_hito_nombre_upper
    ON hito (UPPER(nombre));

-- Índice secundario compuesto sobre FK hacia hito: acelera fn_c01_ficha_hito y consultas inversas desde hito.
-- Autor: Mauricio
CREATE INDEX idx_incluye_hito_hito
    ON incluye_hito (hito_estado, hito_municipio, hito_parroquia, hito_nombre);

-- Índice compuesto (prefijo izquierdo: estado): acelera vw_incidencias_vigentes, v_incidencia_vencida, v_rep02 y fn_rep04.
-- Autor: Mauricio
CREATE INDEX idx_incidencia_estado_plazo
    ON incidencia (estado, fecha_estimada_resolucion, fecha_prorroga);

-- Índice compuesto sobre FK de vía + estado: acelera fn_c06_paradas_de_ruta, v_rep05 y v_rep07.
-- Autor: Mauricio
CREATE INDEX idx_incidencia_via_estado
    ON incidencia (via_estado, via_municipio, via_nombre, estado);

-- Índice compuesto sobre FK de hito + estado: acelera v_rep02_conservacion_hitos.
-- Autor: Mauricio
CREATE INDEX idx_incidencia_hito_estado
    ON incidencia (hito_estado, hito_municipio, hito_parroquia, hito_nombre, estado);

-- Índice secundario por rango de fecha: acelera fn_rep01_afluencia sobre pasos en hitos.
-- Autor: Mauricio
CREATE INDEX idx_registra_fecha_hora_fecha
    ON registra_fecha_hora (fecha_hora);

-- -----------------------------------------------------------------------------
-- 2. Índices de Red de Movilidad y Rutas (Autor: Carlota)
-- -----------------------------------------------------------------------------
-- Índice basado en funciones para búsquedas de rutas por nombre.
-- Autor: Carlota
CREATE INDEX idx_ruta_nombre_upper
    ON ruta (UPPER(nombre));

-- Índice compuesto (prefijo izquierdo: nombre_categoria): acelera fn_c02_rutas_por_categoria.
-- Autor: Carlota
CREATE INDEX idx_categoriza_categoria_ubic
    ON categoriza (nombre_categoria, ruta_estado, ruta_municipio);

-- Índice secundario sobre FK hacia vía: acelera fn_rr14_parada_activa, fn_rr15_transbordo y v_rep07.
-- Autor: Carlota
CREATE INDEX idx_adyacente_a_via
    ON adyacente_a (via_estado, via_municipio, via_nombre);

-- Índice secundario por rango de fecha: acelera fn_rep01_afluencia sobre recorridos de rutas.
-- Autor: Carlota
CREATE INDEX idx_realiza_fecha_hora_fecha
    ON realiza_fecha_hora (fecha_hora);

-- -----------------------------------------------------------------------------
-- 3. Índices de Actores, Oferta y Evaluaciones (Autor: Luis)
-- -----------------------------------------------------------------------------
-- Índice basado en funciones para búsqueda de comercios aliados por razón social.
-- Autor: Luis
CREATE INDEX idx_comercio_razon_upper
    ON comercio (UPPER(razon_social));

-- Índice compuesto (prefijo izquierdo: tipologia): acelera fn_c03_servicios_en_recorrido y fn_rep03_demanda_servicios.
-- Autor: Luis
CREATE INDEX idx_servicio_tipologia
    ON servicio (tipologia, rif_comercio);

-- Índice compuesto (prefijo izquierdo: estado): acelera sp_vencer_credenciales_expiradas y fn_c07_validar_credencial.
-- Autor: Luis
CREATE INDEX idx_credencial_estado_visita
    ON credencial (estado, fecha_hora_visita);

-- Índices secundarios sobre FKs de evaluación: aceleran fn_c04_valoraciones_ruta y v_rep05_desempeno_rutas.
-- Autor: Luis
CREATE INDEX idx_evaluacion_ruta
    ON evaluacion (ruta_estado, ruta_municipio, ruta_nombre, fecha_emision);

-- Autor: Luis
CREATE INDEX idx_evaluacion_hito
    ON evaluacion (hito_estado, hito_municipio, hito_parroquia, hito_nombre, fecha_emision);
