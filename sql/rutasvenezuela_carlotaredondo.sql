--6. MODULO 6: OFERTA Y ACCESO 
CREATE TABLE experiencia (
    titulo VARCHAR(130) NOT NULL,
    fecha_activacion DATE NOT NULL,
    descripcion TEXT,
    precio_total NUMERIC(12,2),
    cupo_maximo INTEGER,
    porcentaje_descuento NUMERIC(5,2),
    fecha_vencimiento DATE,
    codigo_promocional VARCHAR(30),
    rif_comercio VARCHAR(12) NOT NULL,
    guia_registro VARCHAR(30) NOT NULL,
    guia_licencia VARCHAR(30) NOT NULL,
    ruta_estado VARCHAR(60) NOT NULL,
    ruta_municipio VARCHAR(120) NOT NULL,
    CONSTRAINT pk_experiencia PRIMARY KEY (titulo, fecha_activacion),
    CONSTRAINT fk_experiencia_comercio FOREIGN KEY (rif_comercio)
        REFERENCES comercio (rif) ON UPDATE CASCADE,
    CONSTRAINT fk_experiencia_guia FOREIGN KEY (guia_registro, guia_licencia)
        REFERENCES guia (num_registro_turistico, codigo_licencia) ON UPDATE CASCADE,
    CONSTRAINT fk_experiencia_ruta FOREIGN KEY (ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES ruta (nombre_estado, nombre_municipio, nombre) ON UPDATE CASCADE,
    -- RR-30
    CONSTRAINT ck_experiencia_fechas CHECK (fecha_vencimiento > fecha_activacion),
    -- RR-31
    CONSTRAINT ck_experiencia_cupo CHECK (cupo_maximo >= 1),
    CONSTRAINT ck_experiencia_descuento CHECK (porcentaje_descuento BETWEEN 0 AND 100),
    CONSTRAINT ck_experiencia_precio CHECK (precio_total >= 0)
);

    CREATE TABLE incluye (
        exp_titulo VARCHAR(150) NOT NULL,
        exp_fecha_activacion DATE NOT NULL,
        hito_estado VARCHAR(60) NOT NULL,
        hito_municipio VARCHAR(80) NOT NULL,
        hito_parroquia VARCHAR(80) NOT NULL,
        hito_nombre VARCHAR(120) NOT NULL, 
    CONSTRAINT pk_incluye PRIMARY KEY (exp_titulo, exp_fecha_activacion, hito_estado, hito_municipio, hito_parroquia, hito_nombre),
    CONSTRAINT fk_incluye_experiencia FOREIGN KEY (exp_titulo, exp_fecha_activacion)
        REFERENCES experiencia (titulo, fecha_activacion) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_incluye_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre) ON UPDATE CASCADE,
    );

CREATE TABLE servicio (
    rif_comercio VARCHAR(12) NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    tipologia VARCHAR(60),
    CONSTRAINT pk_servicio PRIMARY KEY (rif_comercio, nombre),
    CONSTRAINT fk_servicio_comercio FOREIGN KEY (rif_comercio)
        REFERENCES comercio (rif) ON UPDATE CASCADE ON DELETE CASCADE

);

CREATE TABLE credencial (
    codigo_verificacion VARCHAR(40) NOT NULL,
    fecha_hora_visita TIMESTAMP,
    monto_abonado NUMERIC(12,2),
    cantidad_beneficiarios SMALLINT,
    estado VARCHAR(10) NOT NULL,
    fecha_hora_canje TIMESTAMP,
    tipo_doc_visitante VARCHAR(20) NOT NULL,
    hito_estado VARCHAR(60),
    hito_municipio VARCHAR(80),
    hito_parroquia VARCHAR(80),
    hito_nombre VARCHAR(120),
    rif_comercio VARCHAR(12),
    nombre_servicio VARCHAR(120),
    id_validador INTEGER NOT NULL, 
    CONSTRAINT pk_credencial PRIMARY KEY (codigo_verificacion),
    CONSTRAINT fk_credencial_visitante FOREIGN KEY (tipo_doc_visitante, num_doc_visitante)
        REFERENCES visitante (tipo_documento, num_documento) ON UPDATE CASCADE,
    CONSTRAINT fk_credencial_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre) ON UPDATE CASCADE,
    CONSTRAINT fk_credencial_servicio FOREIGN KEY (rif_comercio, nombre_servicio)
        REFERENCES servicio (rif_comercio, nombre) ON UPDATE CASCADE,
    CONSTRAINT fk_credencial_validador FOREIGN KEY (id_validador)
        REFERENCES validador (id_validador),
-- RR-34
    CONSTRAINT ck_credencial_estado CHECK (estado IN ('emitido', 'canjeada', 'cancelado', 'vencido')),
    CONSTRAINT ck_credencial_monto CHECK (monto_abonado >= 0),
    CONSTRAINT ck_credencial_beneficiarios CHECK (cantidad_beneficiarios >= 1),
-- RR-35
    CONSTRAINT ck_credencial_canje CHECK ((estado = 'canjeada' AND fecha_hora_canje IS NOT NULL) OR (estado <> 'canjeada' AND fecha_hora_canje IS NULL))    
-- RR-36 / RR-37 (parte local): el canje ocurre en la fecha programada. 
CONSTRAINT ck_credencial_fecha_canje CHECK ((fecha_hora_canje IS NULL OR fecha_hora_canje::date = fecha_hora_visita::date)), 
-- RR-38: FK del hito todo-o-nada, FK del servicio todo-o-nada, y exactamente una.
CONSTRAINT ck_credencial_hito_completo CHECK (
    num_nulls(hito_estado, hito_municipio, hito_parroquia, hito_nombre) IN (0,4)),
CONSTRAINT ck_credencial_servicio_completo CHECK (
    num_nulls(rif_comercio, nombre_servicio) IN (0,2)), 
CONSTRAINT ck_credencial_hito_o_servicio CHECK (
    (hito_nombre IS NOT NULL) <> (nombre_servicio IS NOT NULL))
 );

 CREATE TABLE integra (
    exp_titulo VARCHAR(150) NOT NULL,
    exp_fecha_activacion DATE NOT NULL,
    rif_comercio VARCHAR(12) NOT NULL,
    nombre_servicio VARCHAR(120) NOT NULL,
    CONSTRAINT pk_integra PRIMARY KEY (exp_titulo, exp_fecha_activacion, rif_comercio, nombre_servicio),
    CONSTRAINT fk_integra_experiencia FOREIGN KEY (exp_titulo, exp_fecha_activacion)
        REFERENCES experiencia (titulo, fecha_activacion) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_integra_servicio FOREIGN KEY (rif_comercio, nombre_servicio)
        REFERENCES servicio (rif_comercio, nombre) ON UPDATE CASCADE ON DELETE CASCADE 
 );

 --MODULO 7: INVIDENCIAS

 CREATE TABLE incidencia (
    numero_reporte INTEGER GENERATED BY DEFAULT AS IDENTITY,
    fecha_hora_deteccion TIMESTAMP,
    fecha_estimada_resolucion DATE,
    narrativa TEXT,
    estado VARCHAR(10) NOT NULL,
    severidad VARCHAR(10) NOT NULL,
    fecha_prorroga DATE,
    justificacion TEXT,
    id_generador INTEGER NOT NULL,
    hito_estado VARCHAR(60),
    hito_municipio VARCHAR(80),
    hito_parroquia VARCHAR(80),
    hito_nombre VARCHAR(120),
    via_estado VARCHAR(60),
    via_municipio VARCHAR(80),
    via_nombre VARCHAR(120),
    tramo_inicio_latitud NUMERIC(9,6),
    tramo_inicio_longitud NUMERIC(9,6),
    tramo_fin_latitud NUMERIC(9,6),
    tramo_fin_longitud NUMERIC(9,6),
    rif_verifica VARCHAR(12),
    rif_cierra VARCHAR(12),
    CONSTRAINT pk_incidencia PRIMARY KEY (numero_reporte),
    CONSTRAINT fk_incidencia_generador FOREIGN KEY (id_generador)
        REFERENCES generador (id_generador),
    CONSTRAINT fk_incidencia_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre) ON UPDATE CASCADE,
    CONSTRAINT fk_incidencia_via FOREIGN KEY (via_estado, via_municipio, via_nombre)
        REFERENCES via (nombre_estado, nombre_municipio, nombre) ON UPDATE CASCADE,
    CONSTRAINT fk_incidencia_verifica FOREIGN KEY (rif_verifica)
        REFERENCES institucion (rif_institucional) ON UPDATE CASCADE,
       -- RR-39
    CONSTRAINT ck_incidencia_hito_completo CHECK (
        num_nulls(hito_estado, hito_municipio, hito_parroquia, hito_nombre) IN (0, 4)),
    CONSTRAINT ck_incidencia_via_completa CHECK (
        num_nulls(via_estado, via_municipio, via_nombre) IN (0, 3)),
    CONSTRAINT ck_incidencia_hito_xor_via CHECK (
        (hito_nombre IS NOT NULL) <> (via_nombre IS NOT NULL)),
    -- RR-40
    CONSTRAINT ck_incidencia_estado CHECK (estado IN ('preliminar', 'activo', 'resuelto')),
    CONSTRAINT ck_incidencia_severidad CHECK (severidad IN ('bajo', 'medio', 'crítico')),
    -- RR-41
    CONSTRAINT ck_incidencia_fecha_estimada CHECK
        (fecha_hora_deteccion::date <= fecha_estimada_resolucion),
    CONSTRAINT ck_incidencia_prorroga_completa CHECK
        ((fecha_prorroga IS NULL) = (justificacion IS NULL)),
    CONSTRAINT ck_incidencia_prorroga_posterior CHECK
        (fecha_prorroga IS NULL OR fecha_prorroga > fecha_estimada_resolucion),
    -- RR-43
    CONSTRAINT ck_incidencia_resuelta_cierre CHECK
        ((estado = 'resuelto') = (rif_cierra IS NOT NULL)),
    -- RR-52
    CONSTRAINT ck_incidencia_tramo_si_via CHECK (
        (via_nombre IS NOT NULL) =
        (num_nulls(tramo_inicio_latitud, tramo_inicio_longitud,
                   tramo_fin_latitud, tramo_fin_longitud) = 0)),
    CONSTRAINT ck_incidencia_tramo_todo_o_nada CHECK (
        num_nulls(tramo_inicio_latitud, tramo_inicio_longitud,
                  tramo_fin_latitud, tramo_fin_longitud) IN (0, 4)),
    CONSTRAINT ck_incidencia_tramo_coordenadas CHECK (
        tramo_inicio_latitud  BETWEEN -90  AND 90  AND
        tramo_inicio_longitud BETWEEN -180 AND 180 AND
        tramo_fin_latitud     BETWEEN -90  AND 90  AND
        tramo_fin_longitud    BETWEEN -180 AND 180),
    CONSTRAINT ck_incidencia_tramo_distinto CHECK (
        (tramo_inicio_latitud, tramo_inicio_longitud) <> (tramo_fin_latitud, tramo_fin_longitud))
);
