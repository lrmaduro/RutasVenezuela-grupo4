-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  03_alter.sql · Valores por defecto (DEFAULT) y restricciones explícitas de
--  tabla. Nomenclatura: exp_<tabla>_r_<n>, con n = número de la RR del Impreso 2.
--  Las restricciones que necesitan otras tablas van en 05_integridad.sql.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Valores por defecto
-- -----------------------------------------------------------------------------
-- Autor: Luis
ALTER TABLE credencial
    ALTER COLUMN estado SET DEFAULT 'emitido';

-- Autor: Mauricio
ALTER TABLE incidencia
    ALTER COLUMN estado SET DEFAULT 'preliminar';

-- Autor: Mauricio
ALTER TABLE incidencia
    ALTER COLUMN fecha_hora_deteccion SET DEFAULT CURRENT_TIMESTAMP;   -- excepción: CURRENT_TIMESTAMP para la fecha de detección

-- Autor: Luis
ALTER TABLE evaluacion
    ALTER COLUMN fecha_emision SET DEFAULT CURRENT_DATE;   -- excepción: CURRENT_DATE para la fecha de emisión

-- -----------------------------------------------------------------------------
-- 2. Restricciones explícitas de tabla
-- -----------------------------------------------------------------------------
-- RR-04: en el horario de visita la hora de apertura es menor que la de cierre.
-- Autor: Mauricio
ALTER TABLE horario_visita
    ADD CONSTRAINT exp_horario_visita_r_04
        CHECK (hora_apertura < hora_cierre);

-- RR-06: un evento no termina antes de empezar.
-- Autor: Mauricio
ALTER TABLE evento
    ADD CONSTRAINT exp_evento_r_06
        CHECK (fecha_inicio <= fecha_fin);

-- RR-11: en la parada la hora de apertura es menor que la de cierre.
-- Autor: Carlota
ALTER TABLE parada
    ADD CONSTRAINT exp_parada_r_11
        CHECK (hora_apertura < hora_cierre);

-- RR-23: el hito de orden 1 está en el estado y municipio de la ruta.
-- Autor: Carlota
ALTER TABLE incluye_hito
    ADD CONSTRAINT exp_incluye_hito_r_23
        CHECK (orden <> 1 OR (hito_estado = ruta_estado AND hito_municipio = ruta_municipio));

-- RR-30: la fecha de vencimiento de la experiencia es posterior a la de activación.
-- Autor: Luis
ALTER TABLE experiencia
    ADD CONSTRAINT exp_experiencia_r_30
        CHECK (fecha_vencimiento > fecha_activacion);

-- RR-35: la credencial está canjeada si y solo si tiene fecha de canje.
-- Autor: Luis
ALTER TABLE credencial
    ADD CONSTRAINT exp_credencial_r_35
        CHECK ((estado = 'canjeado' AND fecha_hora_canje IS NOT NULL)
            OR (estado <> 'canjeado' AND fecha_hora_canje IS NULL));

-- RR-36 y RR-37 (parte que no necesita otras tablas): el canje ocurre el mismo
-- día programado para la visita. La hora del canje se revisa con un trigger.
-- Autor: Luis
ALTER TABLE credencial
    ADD CONSTRAINT exp_credencial_r_36
        CHECK (fecha_hora_canje IS NULL
            OR (fecha_hora_visita IS NOT NULL
                AND CAST(fecha_hora_canje AS DATE) = CAST(fecha_hora_visita AS DATE)));   -- excepción: CAST a DATE para comparar días

-- RR-38: la credencial es de un hito o de un servicio, nunca de ambos, y cada
-- grupo de columnas va completo o vacío.
-- Autor: Luis
ALTER TABLE credencial
    ADD CONSTRAINT exp_credencial_r_38
        CHECK (((hito_estado IS NOT NULL AND hito_municipio IS NOT NULL
                 AND hito_parroquia IS NOT NULL AND hito_nombre IS NOT NULL
                 AND rif_comercio IS NULL AND nombre_servicio IS NULL)
             OR (hito_estado IS NULL AND hito_municipio IS NULL
                 AND hito_parroquia IS NULL AND hito_nombre IS NULL
                 AND rif_comercio IS NOT NULL AND nombre_servicio IS NOT NULL)));

-- RR-39: la incidencia afecta a un hito o a una vía, nunca a ambos, y cada grupo
-- de columnas va completo o vacío.
-- Autor: Mauricio
ALTER TABLE incidencia
    ADD CONSTRAINT exp_incidencia_r_39
        CHECK (((hito_estado IS NOT NULL AND hito_municipio IS NOT NULL
                 AND hito_parroquia IS NOT NULL AND hito_nombre IS NOT NULL
                 AND via_estado IS NULL AND via_municipio IS NULL AND via_nombre IS NULL)
             OR (hito_estado IS NULL AND hito_municipio IS NULL
                 AND hito_parroquia IS NULL AND hito_nombre IS NULL
                 AND via_estado IS NOT NULL AND via_municipio IS NOT NULL AND via_nombre IS NOT NULL)));

-- RR-41: la fecha estimada no es anterior a la detección; la prórroga lleva
-- justificación y es posterior a la fecha estimada.
-- Autor: Mauricio
ALTER TABLE incidencia
    ADD CONSTRAINT exp_incidencia_r_41
        CHECK (CAST(fecha_hora_deteccion AS DATE) <= fecha_estimada_resolucion   -- excepción: CAST a DATE para comparar días
           AND ((fecha_prorroga IS NULL AND justificacion IS NULL)
             OR (fecha_prorroga IS NOT NULL AND justificacion IS NOT NULL))
           AND (fecha_prorroga IS NULL OR fecha_prorroga > fecha_estimada_resolucion));

-- RR-43: la incidencia está resuelta si y solo si tiene institución que la cierra.
-- Autor: Mauricio
ALTER TABLE incidencia
    ADD CONSTRAINT exp_incidencia_r_43
        CHECK ((estado = 'resuelto' AND rif_cierra IS NOT NULL)
            OR (estado <> 'resuelto' AND rif_cierra IS NULL));

-- RR-52: la incidencia de vía lleva el tramo completo (inicio y fin), con
-- coordenadas válidas y un inicio distinto del fin; la de hito no lleva tramo.
-- Autor: Mauricio
ALTER TABLE incidencia
    ADD CONSTRAINT exp_incidencia_r_52
        CHECK ((via_nombre IS NULL
                AND tramo_inicio_latitud IS NULL AND tramo_inicio_longitud IS NULL
                AND tramo_fin_latitud IS NULL AND tramo_fin_longitud IS NULL)
            OR (via_nombre IS NOT NULL
                AND tramo_inicio_latitud IS NOT NULL AND tramo_inicio_longitud IS NOT NULL
                AND tramo_fin_latitud IS NOT NULL AND tramo_fin_longitud IS NOT NULL
                AND tramo_inicio_latitud BETWEEN -90 AND 90
                AND tramo_inicio_longitud BETWEEN -180 AND 180
                AND tramo_fin_latitud BETWEEN -90 AND 90
                AND tramo_fin_longitud BETWEEN -180 AND 180
                AND (tramo_inicio_latitud <> tramo_fin_latitud
                     OR tramo_inicio_longitud <> tramo_fin_longitud)));

-- RR-45: la evaluación es de una ruta o de un hito, nunca de ambos, y cada grupo
-- de columnas va completo o vacío.
-- Autor: Luis
ALTER TABLE evaluacion
    ADD CONSTRAINT exp_evaluacion_r_45
        CHECK (((ruta_estado IS NOT NULL AND ruta_municipio IS NOT NULL AND ruta_nombre IS NOT NULL
                 AND hito_estado IS NULL AND hito_municipio IS NULL
                 AND hito_parroquia IS NULL AND hito_nombre IS NULL)
             OR (ruta_estado IS NULL AND ruta_municipio IS NULL AND ruta_nombre IS NULL
                 AND hito_estado IS NOT NULL AND hito_municipio IS NOT NULL
                 AND hito_parroquia IS NOT NULL AND hito_nombre IS NOT NULL)));
