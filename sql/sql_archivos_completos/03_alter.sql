-- =============================================================================
--  RutasVenezuela · Modificaciones de estructura y restricciones explícitas (ALTER)
--  Agrega valores por defecto (DEFAULT) y restricciones explícitas de tabla
--  siguiendo la nomenclatura del curso: exp_<tabla>_r_<numero_RR>.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Valores por defecto (DEFAULT)
-- -----------------------------------------------------------------------------
-- Autor: Luis
ALTER TABLE credencial
    ALTER COLUMN estado SET DEFAULT 'emitido';

-- Autor: Mauricio
ALTER TABLE incidencia
    ALTER COLUMN estado SET DEFAULT 'preliminar',
    ALTER COLUMN fecha_hora_deteccion SET DEFAULT now();

-- Autor: Luis
ALTER TABLE evaluacion
    ALTER COLUMN fecha_emision SET DEFAULT CURRENT_DATE;

-- -----------------------------------------------------------------------------
-- 2. Restricciones explícitas de tabla (EXP_<tabla>_R_<n>)
-- -----------------------------------------------------------------------------
-- Autor: Luis · RR-37 (horario de atención de comercio)
ALTER TABLE comercio
    ADD CONSTRAINT exp_comercio_r_37_horario
        CHECK (hora_apertura < hora_cierre);

-- Autor: Mauricio · RR-04 (apertura menor que cierre)
ALTER TABLE horario_visita
    ADD CONSTRAINT exp_horario_visita_r_04_horas
        CHECK (hora_apertura < hora_cierre);

-- Autor: Mauricio · RR-06 (el evento no termina antes de iniciar)
ALTER TABLE evento
    ADD CONSTRAINT exp_evento_r_06_fechas
        CHECK (fecha_inicio <= fecha_fin);

-- Autor: Carlota · RR-11 (apertura menor que cierre en parada)
ALTER TABLE parada
    ADD CONSTRAINT exp_parada_r_11_horario
        CHECK (hora_apertura < hora_cierre);

-- Autor: Carlota · RR-23 (hito de orden 1 ubicado en el estado y municipio de la ruta)
ALTER TABLE incluye_hito
    ADD CONSTRAINT exp_incluye_hito_r_23_origen
        CHECK (orden <> 1 OR (hito_estado = ruta_estado AND hito_municipio = ruta_municipio));

-- Autor: Luis · RR-30 (fecha de vencimiento posterior a fecha de activación)
ALTER TABLE experiencia
    ADD CONSTRAINT exp_experiencia_r_30_fechas
        CHECK (fecha_vencimiento > fecha_activacion);

-- Autor: Luis · RR-35 (canjeada si y solo si tiene fecha de canje)
ALTER TABLE credencial
    ADD CONSTRAINT exp_credencial_r_35_canje
        CHECK ((estado = 'canjeado') = (fecha_hora_canje IS NOT NULL));

-- Autor: Luis · RR-36 / RR-37 (parte local: el canje ocurre el mismo día programado)
ALTER TABLE credencial
    ADD CONSTRAINT exp_credencial_r_36_37_fecha
        CHECK (fecha_hora_canje IS NULL
               OR (fecha_hora_visita IS NOT NULL AND fecha_hora_canje::date = fecha_hora_visita::date));

-- Autor: Luis · RR-38 (credencial de hito XOR servicio, todo-o-nada)
ALTER TABLE credencial
    ADD CONSTRAINT exp_credencial_r_38_hito
        CHECK (num_nulls(hito_estado, hito_municipio, hito_parroquia, hito_nombre) IN (0, 4)),
    ADD CONSTRAINT exp_credencial_r_38_servicio
        CHECK (num_nulls(rif_comercio, nombre_servicio) IN (0, 2)),
    ADD CONSTRAINT exp_credencial_r_38_xor
        CHECK ((hito_nombre IS NOT NULL) <> (nombre_servicio IS NOT NULL));

-- Autor: Mauricio · RR-39 (incidencia de hito XOR vía, todo-o-nada)
ALTER TABLE incidencia
    ADD CONSTRAINT exp_incidencia_r_39_hito
        CHECK (num_nulls(hito_estado, hito_municipio, hito_parroquia, hito_nombre) IN (0, 4)),
    ADD CONSTRAINT exp_incidencia_r_39_via
        CHECK (num_nulls(via_estado, via_municipio, via_nombre) IN (0, 3)),
    ADD CONSTRAINT exp_incidencia_r_39_xor
        CHECK ((hito_nombre IS NOT NULL) <> (via_nombre IS NOT NULL));

-- Autor: Mauricio · RR-41 (fechas de resolución y prórroga con justificación)
ALTER TABLE incidencia
    ADD CONSTRAINT exp_incidencia_r_41_estimada
        CHECK (fecha_hora_deteccion::date <= fecha_estimada_resolucion),
    ADD CONSTRAINT exp_incidencia_r_41_prorroga
        CHECK ((fecha_prorroga IS NULL) = (justificacion IS NULL)),
    ADD CONSTRAINT exp_incidencia_r_41_posterior
        CHECK (fecha_prorroga IS NULL OR fecha_prorroga > fecha_estimada_resolucion);

-- Autor: Mauricio · RR-43 (resuelta si y solo si tiene institución que cierra)
ALTER TABLE incidencia
    ADD CONSTRAINT exp_incidencia_r_43_cierre
        CHECK ((estado = 'resuelto') = (rif_cierra IS NOT NULL));

-- Autor: Mauricio · RR-52 (tramo obligatorio si es incidencia de vía, coordenadas válidas e inicio != fin)
ALTER TABLE incidencia
    ADD CONSTRAINT exp_incidencia_r_52_tramo_via
        CHECK ((via_nombre IS NOT NULL) =
               (num_nulls(tramo_inicio_latitud, tramo_inicio_longitud,
                          tramo_fin_latitud, tramo_fin_longitud) = 0)),
    ADD CONSTRAINT exp_incidencia_r_52_tramo_todo
        CHECK (num_nulls(tramo_inicio_latitud, tramo_inicio_longitud,
                         tramo_fin_latitud, tramo_fin_longitud) IN (0, 4)),
    ADD CONSTRAINT exp_incidencia_r_52_tramo_coords
        CHECK (tramo_inicio_latitud  BETWEEN -90  AND 90  AND
               tramo_inicio_longitud BETWEEN -180 AND 180 AND
               tramo_fin_latitud     BETWEEN -90  AND 90  AND
               tramo_fin_longitud    BETWEEN -180 AND 180),
    ADD CONSTRAINT exp_incidencia_r_52_tramo_distinto
        CHECK ((tramo_inicio_latitud, tramo_inicio_longitud) <> (tramo_fin_latitud, tramo_fin_longitud));

-- Autor: Luis · RR-45 (evaluación de ruta XOR hito, todo-o-nada)
ALTER TABLE evaluacion
    ADD CONSTRAINT exp_evaluacion_r_45_ruta
        CHECK (num_nulls(ruta_estado, ruta_municipio, ruta_nombre) IN (0, 3)),
    ADD CONSTRAINT exp_evaluacion_r_45_hito
        CHECK (num_nulls(hito_estado, hito_municipio, hito_parroquia, hito_nombre) IN (0, 4)),
    ADD CONSTRAINT exp_evaluacion_r_45_xor
        CHECK ((ruta_nombre IS NOT NULL) <> (hito_nombre IS NOT NULL));
