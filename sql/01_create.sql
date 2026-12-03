-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  Script DDL para PostgreSQL (probado en PostgreSQL 16)
--  Fuente: "Modelo relacional" del documento maestro de la Entrega 1
--          (versión del 23-nov-2026).
--
--  Contenido:
--    0. DROP de todas las tablas (orden inverso), para poder re-ejecutar.
--    1. CREATE TABLE por módulo, en un orden en que toda FK apunta a una
--       tabla ya creada: Territorio → Actores → Patrimonio y RA →
--       Red de movilidad → Rutas → Oferta y acceso → Incidencias → Evaluaciones.
--       (Actores va antes porque Registra, Dinamica, Realiza, Credencial, etc.
--        referencian a Visitante, Guia, Comercio e Institucion.)
--    Las restricciones RR-xx que se pueden verificar dentro de una sola fila
--    van como CHECK / UNIQUE. Las que consultan otras tablas o la fecha actual
--    se listan al final y quedan para triggers (Implementación II).
--
--  Convenciones:
--    · Nombres de tablas y columnas en minúsculas, igual que en el modelo.
--    · "NN" del modelo → NOT NULL. Cuando el NN aparece solo en la última
--      columna de una FK compuesta (p. ej. guia_registro, guia_licenciaNN),
--      se aplica NOT NULL a todas las columnas de esa FK.
--    · Coordenadas como NUMERIC (el alcance excluye los tipos espaciales).
-- =============================================================================

SET client_encoding = 'UTF8';

-- Autoría: cada CREATE TABLE lleva encima el integrante responsable (reparto v3:
--   Mauricio: Territorio, Patrimonio y RA, Incidencias · Carlota: Red de movilidad, Rutas ·
--   Luis: Actores, Oferta y acceso, Evaluaciones).

-- -----------------------------------------------------------------------------
-- 0. DROP
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS evaluacion               CASCADE;
DROP TABLE IF EXISTS incidencia               CASCADE;
DROP TABLE IF EXISTS integra                  CASCADE;
DROP TABLE IF EXISTS credencial               CASCADE;
DROP TABLE IF EXISTS servicio                 CASCADE;
DROP TABLE IF EXISTS incluye                  CASCADE;
DROP TABLE IF EXISTS experiencia              CASCADE;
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
DROP TABLE IF EXISTS cercana_a                CASCADE;
DROP TABLE IF EXISTS adyacente_a              CASCADE;
DROP TABLE IF EXISTS parada                   CASCADE;
DROP TABLE IF EXISTS permite                  CASCADE;
DROP TABLE IF EXISTS via_tridimensionalidad   CASCADE;
DROP TABLE IF EXISTS via                      CASCADE;
DROP TABLE IF EXISTS modalidad                CASCADE;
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
DROP TABLE IF EXISTS parroquia                CASCADE;
DROP TABLE IF EXISTS municipio                CASCADE;
DROP TABLE IF EXISTS estado                   CASCADE;

-- =============================================================================
-- 1. MÓDULO TERRITORIO
-- =============================================================================
-- Autor: Mauricio
CREATE TABLE estado (
    nombre                  VARCHAR(60)   NOT NULL,
    CONSTRAINT pk_estado PRIMARY KEY (nombre)
);

-- Autor: Mauricio
CREATE TABLE municipio (
    nombre_estado           VARCHAR(60)   NOT NULL,
    nombre                  VARCHAR(80)   NOT NULL,
    CONSTRAINT pk_municipio PRIMARY KEY (nombre_estado, nombre),
    CONSTRAINT fk_municipio_estado FOREIGN KEY (nombre_estado)
        REFERENCES estado (nombre) ON UPDATE CASCADE
);

-- Autor: Mauricio
CREATE TABLE parroquia (
    nombre_estado           VARCHAR(60)   NOT NULL,
    nombre_municipio        VARCHAR(80)   NOT NULL,
    nombre                  VARCHAR(80)   NOT NULL,
    CONSTRAINT pk_parroquia PRIMARY KEY (nombre_estado, nombre_municipio, nombre),
    CONSTRAINT fk_parroquia_municipio FOREIGN KEY (nombre_estado, nombre_municipio)
        REFERENCES municipio (nombre_estado, nombre) ON UPDATE CASCADE
);

-- =============================================================================
-- 2. MÓDULO ACTORES
-- =============================================================================
-- Autor: Luis
CREATE TABLE idioma (
    nombre                  VARCHAR(40)   NOT NULL,
    CONSTRAINT pk_idioma PRIMARY KEY (nombre)
);

-- Claves sustitutas de las categorías (unión) GENERADOR y VALIDADOR.
-- Autor: Luis
CREATE TABLE generador (
    id_generador            INTEGER GENERATED BY DEFAULT AS IDENTITY,
    CONSTRAINT pk_generador PRIMARY KEY (id_generador)
);

-- Autor: Luis
CREATE TABLE validador (
    id_validador            INTEGER GENERATED BY DEFAULT AS IDENTITY,
    CONSTRAINT pk_validador PRIMARY KEY (id_validador)
);

-- Autor: Luis
CREATE TABLE visitante (
    tipo_documento          VARCHAR(20)   NOT NULL,
    numero_documento        VARCHAR(20)   NOT NULL,
    primer_nombre           VARCHAR(40),
    segundo_nombre          VARCHAR(40),
    primer_apellido         VARCHAR(40),
    segundo_apellido        VARCHAR(40),
    pais_origen             VARCHAR(60),
    telefono_emergencia     VARCHAR(20),
    grupo_sanguineo         VARCHAR(3),
    contrasena              VARCHAR(255)  NOT NULL,   -- se guarda el hash
    idioma_nativo           VARCHAR(40)   NOT NULL,
    id_generador            INTEGER,
    CONSTRAINT pk_visitante PRIMARY KEY (tipo_documento, numero_documento),
    CONSTRAINT uq_visitante_generador UNIQUE (id_generador),
    CONSTRAINT fk_visitante_idioma FOREIGN KEY (idioma_nativo)
        REFERENCES idioma (nombre) ON UPDATE CASCADE,
    CONSTRAINT fk_visitante_generador FOREIGN KEY (id_generador)
        REFERENCES generador (id_generador),
    -- RR-51
    CONSTRAINT ck_visitante_tipo_doc
        CHECK (tipo_documento IN ('cédula de identidad', 'pasaporte')),
    CONSTRAINT ck_visitante_grupo_sanguineo
        CHECK (grupo_sanguineo IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'))
);

-- Autor: Luis
CREATE TABLE visitante_accesibilidad (
    tipo_documento          VARCHAR(20)   NOT NULL,
    numero_documento        VARCHAR(20)   NOT NULL,
    accesibilidad           VARCHAR(80)   NOT NULL,
    CONSTRAINT pk_visitante_accesibilidad
        PRIMARY KEY (tipo_documento, numero_documento, accesibilidad),
    CONSTRAINT fk_visitante_accesibilidad_visitante
        FOREIGN KEY (tipo_documento, numero_documento)
        REFERENCES visitante (tipo_documento, numero_documento)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Autor: Luis
CREATE TABLE guia (
    num_registro_turistico  VARCHAR(30)   NOT NULL,
    codigo_licencia         VARCHAR(30)   NOT NULL,
    acreditacion            VARCHAR(100),
    anios_trayectoria       SMALLINT,
    tarifa_horaria          NUMERIC(10,2),
    zona_asignada           VARCHAR(100),
    contrasena              VARCHAR(255)  NOT NULL,
    id_generador            INTEGER,
    id_validador            INTEGER,
    CONSTRAINT pk_guia PRIMARY KEY (num_registro_turistico, codigo_licencia),
    CONSTRAINT uq_guia_generador UNIQUE (id_generador),
    CONSTRAINT uq_guia_validador UNIQUE (id_validador),
    CONSTRAINT fk_guia_generador FOREIGN KEY (id_generador)
        REFERENCES generador (id_generador),
    CONSTRAINT fk_guia_validador FOREIGN KEY (id_validador)
        REFERENCES validador (id_validador),
    CONSTRAINT ck_guia_anios   CHECK (anios_trayectoria >= 0),
    CONSTRAINT ck_guia_tarifa  CHECK (tarifa_horaria >= 0)
);

-- Autor: Luis
CREATE TABLE guia_especialidad (
    guia_registro           VARCHAR(30)   NOT NULL,
    guia_licencia           VARCHAR(30)   NOT NULL,
    especialidad            VARCHAR(80)   NOT NULL,
    CONSTRAINT pk_guia_especialidad PRIMARY KEY (guia_registro, guia_licencia, especialidad),
    CONSTRAINT fk_guia_especialidad_guia FOREIGN KEY (guia_registro, guia_licencia)
        REFERENCES guia (num_registro_turistico, codigo_licencia)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Autor: Luis
CREATE TABLE domina (
    guia_registro           VARCHAR(30)   NOT NULL,
    guia_licencia           VARCHAR(30)   NOT NULL,
    nombre_idioma           VARCHAR(40)   NOT NULL,
    CONSTRAINT pk_domina PRIMARY KEY (guia_registro, guia_licencia, nombre_idioma),
    CONSTRAINT fk_domina_guia FOREIGN KEY (guia_registro, guia_licencia)
        REFERENCES guia (num_registro_turistico, codigo_licencia)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_domina_idioma FOREIGN KEY (nombre_idioma)
        REFERENCES idioma (nombre) ON UPDATE CASCADE
);

-- Autor: Luis
CREATE TABLE comercio (
    rif                     VARCHAR(12)   NOT NULL,
    razon_social            VARCHAR(150)  NOT NULL,
    categoria_comercial     VARCHAR(60),
    aforo                   INTEGER,
    permiso_sanitario       VARCHAR(40),
    latitud                 NUMERIC(9,6)  NOT NULL,
    longitud                NUMERIC(9,6)  NOT NULL,
    elevacion               NUMERIC(7,2),
    hora_apertura           TIME,
    hora_cierre             TIME,
    cuenta_bancaria         VARCHAR(20),
    contrasena              VARCHAR(255)  NOT NULL,
    id_validador            INTEGER,
    CONSTRAINT pk_comercio PRIMARY KEY (rif),
    CONSTRAINT uq_comercio_razon_social UNIQUE (razon_social),      -- RR-25
    CONSTRAINT uq_comercio_validador UNIQUE (id_validador),
    CONSTRAINT fk_comercio_validador FOREIGN KEY (id_validador)
        REFERENCES validador (id_validador),
    -- RR-05
    CONSTRAINT ck_comercio_latitud  CHECK (latitud  BETWEEN -90  AND 90),
    CONSTRAINT ck_comercio_longitud CHECK (longitud BETWEEN -180 AND 180),
    CONSTRAINT ck_comercio_aforo    CHECK (aforo >= 0),
    CONSTRAINT ck_comercio_horario  CHECK (hora_apertura < hora_cierre)
);

-- Autor: Luis
CREATE TABLE institucion (
    rif_institucional       VARCHAR(12)   NOT NULL,
    denominacion_oficial    VARCHAR(150)  NOT NULL,
    nivel_territorial       VARCHAR(20),
    enlace_primer_nombre    VARCHAR(40),
    enlace_segundo_nombre   VARCHAR(40),
    enlace_primer_apellido  VARCHAR(40),
    enlace_segundo_apellido VARCHAR(40),
    decreto_adscripcion     VARCHAR(100),
    contrasena              VARCHAR(255)  NOT NULL,
    id_generador            INTEGER,
    CONSTRAINT pk_institucion PRIMARY KEY (rif_institucional),
    CONSTRAINT uq_institucion_denominacion UNIQUE (denominacion_oficial),  -- RR-26
    CONSTRAINT uq_institucion_generador UNIQUE (id_generador),
    CONSTRAINT fk_institucion_generador FOREIGN KEY (id_generador)
        REFERENCES generador (id_generador)
);

-- =============================================================================
-- 3. MÓDULO PATRIMONIO Y REALIDAD AUMENTADA
-- =============================================================================
-- Autor: Mauricio
CREATE TABLE hito (
    nombre_estado           VARCHAR(60)   NOT NULL,
    nombre_municipio        VARCHAR(80)   NOT NULL,
    nombre_parroquia        VARCHAR(80)   NOT NULL,
    nombre                  VARCHAR(120)  NOT NULL,
    latitud                 NUMERIC(9,6)  NOT NULL,
    longitud                NUMERIC(9,6)  NOT NULL,
    elevacion               NUMERIC(7,2),
    estado_operativo        VARCHAR(30)   NOT NULL,
    libre_acceso            BOOLEAN,
    CONSTRAINT pk_hito PRIMARY KEY (nombre_estado, nombre_municipio, nombre_parroquia, nombre),
    CONSTRAINT fk_hito_parroquia FOREIGN KEY (nombre_estado, nombre_municipio, nombre_parroquia)
        REFERENCES parroquia (nombre_estado, nombre_municipio, nombre) ON UPDATE CASCADE,
    -- RR-03
    CONSTRAINT ck_hito_estado_operativo CHECK (estado_operativo IN
        ('disponible', 'en restauración', 'clausurado temporalmente', 'cerrado permanentemente')),
    -- RR-05
    CONSTRAINT ck_hito_latitud  CHECK (latitud  BETWEEN -90  AND 90),
    CONSTRAINT ck_hito_longitud CHECK (longitud BETWEEN -180 AND 180)
);

-- Autor: Mauricio
CREATE TABLE horario_visita (
    hito_estado             VARCHAR(60)   NOT NULL,
    hito_municipio          VARCHAR(80)   NOT NULL,
    hito_parroquia          VARCHAR(80)   NOT NULL,
    hito_nombre             VARCHAR(120)  NOT NULL,
    dia_semana              VARCHAR(10)   NOT NULL,
    hora_apertura           TIME          NOT NULL,
    hora_cierre             TIME          NOT NULL,
    CONSTRAINT pk_horario_visita PRIMARY KEY
        (hito_estado, hito_municipio, hito_parroquia, hito_nombre, dia_semana, hora_apertura, hora_cierre),
    CONSTRAINT fk_horario_visita_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE,
    -- RR-04
    CONSTRAINT ck_horario_visita_dia CHECK (dia_semana IN
        ('lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo')),
    CONSTRAINT ck_horario_visita_horas CHECK (hora_apertura < hora_cierre)
);

-- Autor: Mauricio
CREATE TABLE categoria (
    nombre                  VARCHAR(60)   NOT NULL,
    CONSTRAINT pk_categoria PRIMARY KEY (nombre)
);

-- Autor: Mauricio
CREATE TABLE clasificado_en (
    hito_estado             VARCHAR(60)   NOT NULL,
    hito_municipio          VARCHAR(80)   NOT NULL,
    hito_parroquia          VARCHAR(80)   NOT NULL,
    hito_nombre             VARCHAR(120)  NOT NULL,
    nombre_categoria        VARCHAR(60)   NOT NULL,
    CONSTRAINT pk_clasificado_en PRIMARY KEY
        (hito_estado, hito_municipio, hito_parroquia, hito_nombre, nombre_categoria),
    CONSTRAINT fk_clasificado_en_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_clasificado_en_categoria FOREIGN KEY (nombre_categoria)
        REFERENCES categoria (nombre) ON UPDATE CASCADE
);

-- Autor: Mauricio
CREATE TABLE evento (
    nombre                  VARCHAR(120)  NOT NULL,
    fecha_inicio            DATE,
    fecha_fin               DATE,
    CONSTRAINT pk_evento PRIMARY KEY (nombre),
    -- RR-06
    CONSTRAINT ck_evento_fechas CHECK (fecha_inicio <= fecha_fin)
);

-- Autor: Mauricio
CREATE TABLE programa (
    hito_estado             VARCHAR(60)   NOT NULL,
    hito_municipio          VARCHAR(80)   NOT NULL,
    hito_parroquia          VARCHAR(80)   NOT NULL,
    hito_nombre             VARCHAR(120)  NOT NULL,
    nombre_evento           VARCHAR(120)  NOT NULL,
    CONSTRAINT pk_programa PRIMARY KEY
        (hito_estado, hito_municipio, hito_parroquia, hito_nombre, nombre_evento),
    CONSTRAINT fk_programa_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_programa_evento FOREIGN KEY (nombre_evento)
        REFERENCES evento (nombre) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Autor: Mauricio
CREATE TABLE anclaje (
    id_recurso_3d           VARCHAR(64)   NOT NULL,
    latitud                 NUMERIC(9,6)  NOT NULL,
    longitud                NUMERIC(9,6)  NOT NULL,
    altitud_suelo           NUMERIC(7,2),
    azimut                  NUMERIC(6,3),
    inclinacion             NUMERIC(6,3),
    rotacion                NUMERIC(6,3),
    radio_activacion        NUMERIC(8,2),
    escala                  NUMERIC(8,3),
    hito_estado             VARCHAR(60)   NOT NULL,
    hito_municipio          VARCHAR(80)   NOT NULL,
    hito_parroquia          VARCHAR(80)   NOT NULL,
    hito_nombre             VARCHAR(120)  NOT NULL,
    CONSTRAINT pk_anclaje PRIMARY KEY (id_recurso_3d),
    CONSTRAINT fk_anclaje_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE,
    -- RR-05
    CONSTRAINT ck_anclaje_latitud  CHECK (latitud  BETWEEN -90  AND 90),
    CONSTRAINT ck_anclaje_longitud CHECK (longitud BETWEEN -180 AND 180),
    CONSTRAINT ck_anclaje_azimut   CHECK (azimut >= 0 AND azimut < 360),
    CONSTRAINT ck_anclaje_radio    CHECK (radio_activacion > 0),
    CONSTRAINT ck_anclaje_escala   CHECK (escala > 0)
);

-- Autor: Mauricio
CREATE TABLE anclaje_hipervinculo (
    id_recurso_3d           VARCHAR(64)   NOT NULL,
    hipervinculo            VARCHAR(500)  NOT NULL,
    CONSTRAINT pk_anclaje_hipervinculo PRIMARY KEY (id_recurso_3d, hipervinculo),
    CONSTRAINT fk_anclaje_hipervinculo_anclaje FOREIGN KEY (id_recurso_3d)
        REFERENCES anclaje (id_recurso_3d) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Autor: Mauricio
CREATE TABLE registra (
    tipo_doc_visitante      VARCHAR(20)   NOT NULL,
    num_doc_visitante       VARCHAR(20)   NOT NULL,
    hito_estado             VARCHAR(60)   NOT NULL,
    hito_municipio          VARCHAR(80)   NOT NULL,
    hito_parroquia          VARCHAR(80)   NOT NULL,
    hito_nombre             VARCHAR(120)  NOT NULL,
    CONSTRAINT pk_registra PRIMARY KEY
        (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre),
    CONSTRAINT fk_registra_visitante FOREIGN KEY (tipo_doc_visitante, num_doc_visitante)
        REFERENCES visitante (tipo_documento, numero_documento) ON UPDATE CASCADE,
    CONSTRAINT fk_registra_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre) ON UPDATE CASCADE
);

-- Autor: Mauricio
CREATE TABLE registra_fecha_hora (
    tipo_doc_visitante      VARCHAR(20)   NOT NULL,
    num_doc_visitante       VARCHAR(20)   NOT NULL,
    hito_estado             VARCHAR(60)   NOT NULL,
    hito_municipio          VARCHAR(80)   NOT NULL,
    hito_parroquia          VARCHAR(80)   NOT NULL,
    hito_nombre             VARCHAR(120)  NOT NULL,
    fecha_hora              TIMESTAMP     NOT NULL,
    CONSTRAINT pk_registra_fecha_hora PRIMARY KEY
        (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre, fecha_hora),
    CONSTRAINT fk_registra_fecha_hora_registra FOREIGN KEY
        (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES registra
        (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- =============================================================================
-- 4. MÓDULO RED DE MOVILIDAD
-- =============================================================================
-- Autor: Carlota
CREATE TABLE modalidad (
    nombre                  VARCHAR(40)   NOT NULL,
    CONSTRAINT pk_modalidad PRIMARY KEY (nombre)
);

-- Autor: Carlota
CREATE TABLE via (
    nombre_estado           VARCHAR(60)   NOT NULL,
    nombre_municipio        VARCHAR(80)   NOT NULL,
    nombre                  VARCHAR(120)  NOT NULL,
    tipo_via                VARCHAR(30),
    condicion_terreno       VARCHAR(40),
    estado_habilitacion     VARCHAR(40)   NOT NULL,
    CONSTRAINT pk_via PRIMARY KEY (nombre_estado, nombre_municipio, nombre),
    CONSTRAINT fk_via_municipio FOREIGN KEY (nombre_estado, nombre_municipio)
        REFERENCES municipio (nombre_estado, nombre) ON UPDATE CASCADE,
    -- RR-10
    CONSTRAINT ck_via_estado_habilitacion CHECK (estado_habilitacion IN
        ('habilitada', 'cierre total por mantenimiento'))
);

-- Autor: Carlota
CREATE TABLE via_tridimensionalidad (
    via_estado              VARCHAR(60)   NOT NULL,
    via_municipio           VARCHAR(80)   NOT NULL,
    via_nombre              VARCHAR(120)  NOT NULL,
    tridimensionalidad      VARCHAR(60)   NOT NULL,
    CONSTRAINT pk_via_tridimensionalidad PRIMARY KEY
        (via_estado, via_municipio, via_nombre, tridimensionalidad),
    CONSTRAINT fk_via_tridimensionalidad_via FOREIGN KEY (via_estado, via_municipio, via_nombre)
        REFERENCES via (nombre_estado, nombre_municipio, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Autor: Carlota
CREATE TABLE permite (
    via_estado              VARCHAR(60)   NOT NULL,
    via_municipio           VARCHAR(80)   NOT NULL,
    via_nombre              VARCHAR(120)  NOT NULL,
    nombre_modalidad        VARCHAR(40)   NOT NULL,
    CONSTRAINT pk_permite PRIMARY KEY (via_estado, via_municipio, via_nombre, nombre_modalidad),
    CONSTRAINT fk_permite_via FOREIGN KEY (via_estado, via_municipio, via_nombre)
        REFERENCES via (nombre_estado, nombre_municipio, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_permite_modalidad FOREIGN KEY (nombre_modalidad)
        REFERENCES modalidad (nombre) ON UPDATE CASCADE
);

-- Autor: Carlota
CREATE TABLE parada (
    codigo_terminal         VARCHAR(20)   NOT NULL,
    nombre                  VARCHAR(120),
    tarifa_basica           NUMERIC(10,2),
    adecuacion_discapacidad BOOLEAN,
    latitud                 NUMERIC(9,6)  NOT NULL,
    longitud                NUMERIC(9,6)  NOT NULL,
    elevacion               NUMERIC(7,2),
    hora_apertura           TIME,
    hora_cierre             TIME,
    estado_operativo        VARCHAR(20)   NOT NULL,
    frecuencia_min          SMALLINT,
    aforo_maximo            INTEGER,
    techo                   BOOLEAN,
    iluminacion             BOOLEAN,
    taquilla                BOOLEAN,
    vigilancia              BOOLEAN,
    estacionamiento         BOOLEAN,
    resguardo_bicicletas    BOOLEAN,
    nombre_modalidad        VARCHAR(40)   NOT NULL,
    CONSTRAINT pk_parada PRIMARY KEY (codigo_terminal),
    CONSTRAINT fk_parada_modalidad FOREIGN KEY (nombre_modalidad)
        REFERENCES modalidad (nombre) ON UPDATE CASCADE,
    -- RR-11
    CONSTRAINT ck_parada_estado_operativo CHECK (estado_operativo IN
        ('activa', 'en mantenimiento', 'fuera de servicio')),
    CONSTRAINT ck_parada_horario CHECK (hora_apertura < hora_cierre),
    -- RR-05
    CONSTRAINT ck_parada_latitud  CHECK (latitud  BETWEEN -90  AND 90),
    CONSTRAINT ck_parada_longitud CHECK (longitud BETWEEN -180 AND 180),
    CONSTRAINT ck_parada_tarifa     CHECK (tarifa_basica >= 0),
    CONSTRAINT ck_parada_frecuencia CHECK (frecuencia_min > 0),
    CONSTRAINT ck_parada_aforo      CHECK (aforo_maximo > 0)
);

-- Autor: Carlota
CREATE TABLE adyacente_a (
    codigo_terminal         VARCHAR(20)   NOT NULL,
    via_estado              VARCHAR(60)   NOT NULL,
    via_municipio           VARCHAR(80)   NOT NULL,
    via_nombre              VARCHAR(120)  NOT NULL,
    CONSTRAINT pk_adyacente_a PRIMARY KEY (codigo_terminal, via_estado, via_municipio, via_nombre),
    CONSTRAINT fk_adyacente_a_parada FOREIGN KEY (codigo_terminal)
        REFERENCES parada (codigo_terminal) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_adyacente_a_via FOREIGN KEY (via_estado, via_municipio, via_nombre)
        REFERENCES via (nombre_estado, nombre_municipio, nombre) ON UPDATE CASCADE
);

-- Autor: Carlota
CREATE TABLE cercana_a (
    codigo_terminal         VARCHAR(20)   NOT NULL,
    hito_estado             VARCHAR(60)   NOT NULL,
    hito_municipio          VARCHAR(80)   NOT NULL,
    hito_parroquia          VARCHAR(80)   NOT NULL,
    hito_nombre             VARCHAR(120)  NOT NULL,
    CONSTRAINT pk_cercana_a PRIMARY KEY
        (codigo_terminal, hito_estado, hito_municipio, hito_parroquia, hito_nombre),
    CONSTRAINT fk_cercana_a_parada FOREIGN KEY (codigo_terminal)
        REFERENCES parada (codigo_terminal) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_cercana_a_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- =============================================================================
-- 5. MÓDULO RUTAS
-- =============================================================================
-- Autor: Carlota
CREATE TABLE ruta (
    nombre_estado           VARCHAR(60)   NOT NULL,
    nombre_municipio        VARCHAR(80)   NOT NULL,
    nombre                  VARCHAR(120)  NOT NULL,
    duracion_estimada       INTERVAL,
    mejor_horario_inicio    TIME,
    nivel_dificultad        VARCHAR(5),
    CONSTRAINT pk_ruta PRIMARY KEY (nombre_estado, nombre_municipio, nombre),
    CONSTRAINT fk_ruta_municipio FOREIGN KEY (nombre_estado, nombre_municipio)
        REFERENCES municipio (nombre_estado, nombre) ON UPDATE CASCADE,
    -- RR-16
    CONSTRAINT ck_ruta_nivel_dificultad CHECK (nivel_dificultad IN ('baja', 'media', 'alta')),
    CONSTRAINT ck_ruta_duracion CHECK (duracion_estimada > INTERVAL '0')
);

-- Autor: Carlota
CREATE TABLE fija (
    ruta_estado             VARCHAR(60)   NOT NULL,
    ruta_municipio          VARCHAR(80)   NOT NULL,
    ruta_nombre             VARCHAR(120)  NOT NULL,
    CONSTRAINT pk_fija PRIMARY KEY (ruta_estado, ruta_municipio, ruta_nombre),
    CONSTRAINT fk_fija_ruta FOREIGN KEY (ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES ruta (nombre_estado, nombre_municipio, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Autor: Carlota
CREATE TABLE dinamica (
    ruta_estado             VARCHAR(60)   NOT NULL,
    ruta_municipio          VARCHAR(80)   NOT NULL,
    ruta_nombre             VARCHAR(120)  NOT NULL,
    tipo_doc_autor          VARCHAR(20)   NOT NULL,
    num_doc_autor           VARCHAR(20)   NOT NULL,
    CONSTRAINT pk_dinamica PRIMARY KEY (ruta_estado, ruta_municipio, ruta_nombre),
    CONSTRAINT fk_dinamica_ruta FOREIGN KEY (ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES ruta (nombre_estado, nombre_municipio, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_dinamica_visitante FOREIGN KEY (tipo_doc_autor, num_doc_autor)
        REFERENCES visitante (tipo_documento, numero_documento) ON UPDATE CASCADE
);

-- Autor: Carlota
CREATE TABLE prefiere (
    ruta_estado             VARCHAR(60)   NOT NULL,
    ruta_municipio          VARCHAR(80)   NOT NULL,
    ruta_nombre             VARCHAR(120)  NOT NULL,
    nombre_modalidad        VARCHAR(40)   NOT NULL,
    CONSTRAINT pk_prefiere PRIMARY KEY (ruta_estado, ruta_municipio, ruta_nombre, nombre_modalidad),
    CONSTRAINT fk_prefiere_dinamica FOREIGN KEY (ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES dinamica (ruta_estado, ruta_municipio, ruta_nombre)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_prefiere_modalidad FOREIGN KEY (nombre_modalidad)
        REFERENCES modalidad (nombre) ON UPDATE CASCADE
);

-- Autor: Carlota
CREATE TABLE categoriza (
    ruta_estado             VARCHAR(60)   NOT NULL,
    ruta_municipio          VARCHAR(80)   NOT NULL,
    ruta_nombre             VARCHAR(120)  NOT NULL,
    nombre_categoria        VARCHAR(60)   NOT NULL,
    CONSTRAINT pk_categoriza PRIMARY KEY (ruta_estado, ruta_municipio, ruta_nombre, nombre_categoria),
    CONSTRAINT fk_categoriza_ruta FOREIGN KEY (ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES ruta (nombre_estado, nombre_municipio, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_categoriza_categoria FOREIGN KEY (nombre_categoria)
        REFERENCES categoria (nombre) ON UPDATE CASCADE
);

-- Autor: Carlota
CREATE TABLE incluye_hito (
    ruta_estado             VARCHAR(60)   NOT NULL,
    ruta_municipio          VARCHAR(80)   NOT NULL,
    ruta_nombre             VARCHAR(120)  NOT NULL,
    hito_estado             VARCHAR(60)   NOT NULL,
    hito_municipio          VARCHAR(80)   NOT NULL,
    hito_parroquia          VARCHAR(80)   NOT NULL,
    hito_nombre             VARCHAR(120)  NOT NULL,
    orden                   SMALLINT      NOT NULL,
    CONSTRAINT pk_incluye_hito PRIMARY KEY
        (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre),
    -- RR-21 (parte local): el orden no se repite entre los hitos de una ruta.
    CONSTRAINT uq_incluye_hito_orden UNIQUE (ruta_estado, ruta_municipio, ruta_nombre, orden),
    CONSTRAINT fk_incluye_hito_ruta FOREIGN KEY (ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES ruta (nombre_estado, nombre_municipio, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_incluye_hito_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre) ON UPDATE CASCADE,
    CONSTRAINT ck_incluye_hito_orden CHECK (orden >= 1),
    -- RR-23
    CONSTRAINT ck_incluye_hito_origen CHECK
        (orden <> 1 OR (hito_estado = ruta_estado AND hito_municipio = ruta_municipio))
);

-- Autor: Carlota
CREATE TABLE incluye_parada (
    ruta_estado             VARCHAR(60)   NOT NULL,
    ruta_municipio          VARCHAR(80)   NOT NULL,
    ruta_nombre             VARCHAR(120)  NOT NULL,
    codigo_terminal         VARCHAR(20)   NOT NULL,
    orden                   SMALLINT      NOT NULL,
    CONSTRAINT pk_incluye_parada PRIMARY KEY (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal),
    -- RR-21 (parte local): el orden no se repite entre las paradas de una ruta.
    CONSTRAINT uq_incluye_parada_orden UNIQUE (ruta_estado, ruta_municipio, ruta_nombre, orden),
    CONSTRAINT fk_incluye_parada_ruta FOREIGN KEY (ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES ruta (nombre_estado, nombre_municipio, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_incluye_parada_parada FOREIGN KEY (codigo_terminal)
        REFERENCES parada (codigo_terminal) ON UPDATE CASCADE,
    CONSTRAINT ck_incluye_parada_orden CHECK (orden >= 1)
);

-- Autor: Carlota
CREATE TABLE transcurrido (
    ruta_estado             VARCHAR(60)   NOT NULL,
    ruta_municipio          VARCHAR(80)   NOT NULL,
    ruta_nombre             VARCHAR(120)  NOT NULL,
    via_estado              VARCHAR(60)   NOT NULL,
    via_municipio           VARCHAR(80)   NOT NULL,
    via_nombre              VARCHAR(120)  NOT NULL,
    CONSTRAINT pk_transcurrido PRIMARY KEY
        (ruta_estado, ruta_municipio, ruta_nombre, via_estado, via_municipio, via_nombre),
    CONSTRAINT fk_transcurrido_ruta FOREIGN KEY (ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES ruta (nombre_estado, nombre_municipio, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_transcurrido_via FOREIGN KEY (via_estado, via_municipio, via_nombre)
        REFERENCES via (nombre_estado, nombre_municipio, nombre) ON UPDATE CASCADE
);

-- Autor: Carlota
CREATE TABLE adscrito_a (
    guia_registro           VARCHAR(30)   NOT NULL,
    guia_licencia           VARCHAR(30)   NOT NULL,
    ruta_estado             VARCHAR(60)   NOT NULL,
    ruta_municipio          VARCHAR(80)   NOT NULL,
    ruta_nombre             VARCHAR(120)  NOT NULL,
    CONSTRAINT pk_adscrito_a PRIMARY KEY
        (guia_registro, guia_licencia, ruta_estado, ruta_municipio, ruta_nombre),
    CONSTRAINT fk_adscrito_a_guia FOREIGN KEY (guia_registro, guia_licencia)
        REFERENCES guia (num_registro_turistico, codigo_licencia)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_adscrito_a_ruta FOREIGN KEY (ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES ruta (nombre_estado, nombre_municipio, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Autor: Carlota
CREATE TABLE realiza (
    tipo_doc_visitante      VARCHAR(20)   NOT NULL,
    num_doc_visitante       VARCHAR(20)   NOT NULL,
    ruta_estado             VARCHAR(60)   NOT NULL,
    ruta_municipio          VARCHAR(80)   NOT NULL,
    ruta_nombre             VARCHAR(120)  NOT NULL,
    CONSTRAINT pk_realiza PRIMARY KEY
        (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre),
    CONSTRAINT fk_realiza_visitante FOREIGN KEY (tipo_doc_visitante, num_doc_visitante)
        REFERENCES visitante (tipo_documento, numero_documento) ON UPDATE CASCADE,
    CONSTRAINT fk_realiza_ruta FOREIGN KEY (ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES ruta (nombre_estado, nombre_municipio, nombre) ON UPDATE CASCADE
);

-- Autor: Carlota
CREATE TABLE realiza_fecha_hora (
    tipo_doc_visitante      VARCHAR(20)   NOT NULL,
    num_doc_visitante       VARCHAR(20)   NOT NULL,
    ruta_estado             VARCHAR(60)   NOT NULL,
    ruta_municipio          VARCHAR(80)   NOT NULL,
    ruta_nombre             VARCHAR(120)  NOT NULL,
    fecha_hora              TIMESTAMP     NOT NULL,
    CONSTRAINT pk_realiza_fecha_hora PRIMARY KEY
        (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre, fecha_hora),
    CONSTRAINT fk_realiza_fecha_hora_realiza FOREIGN KEY
        (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES realiza
        (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- =============================================================================
-- 6. MÓDULO OFERTA Y ACCESO
-- =============================================================================
-- Autor: Luis
CREATE TABLE experiencia (
    titulo                  VARCHAR(150)  NOT NULL,
    fecha_activacion        DATE          NOT NULL,
    descripcion             TEXT,
    precio_total            NUMERIC(12,2),
    cupo_maximo             INTEGER,
    porcentaje_descuento    NUMERIC(5,2),
    fecha_vencimiento       DATE,
    codigo_promocional      VARCHAR(30),
    rif_comercio            VARCHAR(12)   NOT NULL,
    guia_registro           VARCHAR(30)   NOT NULL,
    guia_licencia           VARCHAR(30)   NOT NULL,
    ruta_estado             VARCHAR(60)   NOT NULL,
    ruta_municipio          VARCHAR(80)   NOT NULL,
    ruta_nombre             VARCHAR(120)  NOT NULL,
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

-- Autor: Luis
CREATE TABLE incluye (
    exp_titulo              VARCHAR(150)  NOT NULL,
    exp_fecha_activacion    DATE          NOT NULL,
    hito_estado             VARCHAR(60)   NOT NULL,
    hito_municipio          VARCHAR(80)   NOT NULL,
    hito_parroquia          VARCHAR(80)   NOT NULL,
    hito_nombre             VARCHAR(120)  NOT NULL,
    CONSTRAINT pk_incluye PRIMARY KEY
        (exp_titulo, exp_fecha_activacion, hito_estado, hito_municipio, hito_parroquia, hito_nombre),
    CONSTRAINT fk_incluye_experiencia FOREIGN KEY (exp_titulo, exp_fecha_activacion)
        REFERENCES experiencia (titulo, fecha_activacion)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_incluye_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre) ON UPDATE CASCADE
);

-- Autor: Luis
CREATE TABLE servicio (
    rif_comercio            VARCHAR(12)   NOT NULL,
    nombre                  VARCHAR(120)  NOT NULL,
    tipologia               VARCHAR(60),
    CONSTRAINT pk_servicio PRIMARY KEY (rif_comercio, nombre),
    CONSTRAINT fk_servicio_comercio FOREIGN KEY (rif_comercio)
        REFERENCES comercio (rif) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Autor: Luis
CREATE TABLE credencial (
    codigo_verificacion     VARCHAR(40)   NOT NULL,
    fecha_hora_visita       TIMESTAMP,
    monto_abonado           NUMERIC(12,2),
    cantidad_beneficiarios  SMALLINT,
    estado                  VARCHAR(10)   NOT NULL,
    fecha_hora_canje        TIMESTAMP,
    tipo_doc_visitante      VARCHAR(20)   NOT NULL,
    num_doc_visitante       VARCHAR(20)   NOT NULL,
    hito_estado             VARCHAR(60),
    hito_municipio          VARCHAR(80),
    hito_parroquia          VARCHAR(80),
    hito_nombre             VARCHAR(120),
    rif_comercio            VARCHAR(12),
    nombre_servicio         VARCHAR(120),
    id_validador            INTEGER       NOT NULL,
    CONSTRAINT pk_credencial PRIMARY KEY (codigo_verificacion),
    CONSTRAINT fk_credencial_visitante FOREIGN KEY (tipo_doc_visitante, num_doc_visitante)
        REFERENCES visitante (tipo_documento, numero_documento) ON UPDATE CASCADE,
    CONSTRAINT fk_credencial_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre) ON UPDATE CASCADE,
    CONSTRAINT fk_credencial_servicio FOREIGN KEY (rif_comercio, nombre_servicio)
        REFERENCES servicio (rif_comercio, nombre) ON UPDATE CASCADE,
    CONSTRAINT fk_credencial_validador FOREIGN KEY (id_validador)
        REFERENCES validador (id_validador),
    -- RR-34
    CONSTRAINT ck_credencial_estado CHECK (estado IN ('emitido', 'canjeado', 'cancelado', 'vencido')),
    CONSTRAINT ck_credencial_beneficiarios CHECK (cantidad_beneficiarios >= 1),
    CONSTRAINT ck_credencial_monto CHECK (monto_abonado >= 0),
    -- RR-35
    CONSTRAINT ck_credencial_canje CHECK ((estado = 'canjeado') = (fecha_hora_canje IS NOT NULL)),
    -- RR-36 / RR-37 (parte local): el canje ocurre en la fecha programada.
    CONSTRAINT ck_credencial_fecha_canje CHECK
        (fecha_hora_canje IS NULL OR fecha_hora_canje::date = fecha_hora_visita::date),
    -- RR-38: FK del hito todo-o-nada, FK del servicio todo-o-nada, y exactamente una.
    CONSTRAINT ck_credencial_hito_completo CHECK (
        num_nulls(hito_estado, hito_municipio, hito_parroquia, hito_nombre) IN (0, 4)),
    CONSTRAINT ck_credencial_servicio_completo CHECK (
        num_nulls(rif_comercio, nombre_servicio) IN (0, 2)),
    CONSTRAINT ck_credencial_hito_xor_servicio CHECK (
        (hito_nombre IS NOT NULL) <> (nombre_servicio IS NOT NULL))
);

-- Autor: Luis
CREATE TABLE integra (
    exp_titulo              VARCHAR(150)  NOT NULL,
    exp_fecha_activacion    DATE          NOT NULL,
    rif_comercio            VARCHAR(12)   NOT NULL,
    nombre_servicio         VARCHAR(120)  NOT NULL,
    CONSTRAINT pk_integra PRIMARY KEY (exp_titulo, exp_fecha_activacion, rif_comercio, nombre_servicio),
    CONSTRAINT fk_integra_experiencia FOREIGN KEY (exp_titulo, exp_fecha_activacion)
        REFERENCES experiencia (titulo, fecha_activacion)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_integra_servicio FOREIGN KEY (rif_comercio, nombre_servicio)
        REFERENCES servicio (rif_comercio, nombre) ON UPDATE CASCADE
);

-- =============================================================================
-- 7. MÓDULO INCIDENCIAS
-- =============================================================================
-- Autor: Mauricio
CREATE TABLE incidencia (
    numero_reporte            INTEGER GENERATED BY DEFAULT AS IDENTITY,
    fecha_hora_deteccion      TIMESTAMP,
    fecha_estimada_resolucion DATE,
    narrativa                 TEXT,
    estado                    VARCHAR(10)   NOT NULL,
    severidad                 VARCHAR(10)   NOT NULL,
    fecha_prorroga            DATE,
    justificacion             TEXT,
    id_generador              INTEGER       NOT NULL,
    hito_estado               VARCHAR(60),
    hito_municipio            VARCHAR(80),
    hito_parroquia            VARCHAR(80),
    hito_nombre               VARCHAR(120),
    via_estado                VARCHAR(60),
    via_municipio             VARCHAR(80),
    via_nombre                VARCHAR(120),
    tramo_inicio_latitud      NUMERIC(9,6),
    tramo_inicio_longitud     NUMERIC(9,6),
    tramo_fin_latitud         NUMERIC(9,6),
    tramo_fin_longitud        NUMERIC(9,6),
    rif_verifica              VARCHAR(12),
    rif_cierra                VARCHAR(12),
    CONSTRAINT pk_incidencia PRIMARY KEY (numero_reporte),
    CONSTRAINT fk_incidencia_generador FOREIGN KEY (id_generador)
        REFERENCES generador (id_generador),
    CONSTRAINT fk_incidencia_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre) ON UPDATE CASCADE,
    CONSTRAINT fk_incidencia_via FOREIGN KEY (via_estado, via_municipio, via_nombre)
        REFERENCES via (nombre_estado, nombre_municipio, nombre) ON UPDATE CASCADE,
    CONSTRAINT fk_incidencia_verifica FOREIGN KEY (rif_verifica)
        REFERENCES institucion (rif_institucional) ON UPDATE CASCADE,
    CONSTRAINT fk_incidencia_cierra FOREIGN KEY (rif_cierra)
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

-- =============================================================================
-- 8. MÓDULO EVALUACIONES
-- =============================================================================
-- Autor: Luis
CREATE TABLE evaluacion (
    codigo_resena           VARCHAR(40)   NOT NULL,
    calificacion            SMALLINT,
    indice_seguridad        SMALLINT,
    fecha_emision           DATE,
    opinion                 TEXT,
    verificacion_recorrido  BOOLEAN,
    tipo_doc_visitante      VARCHAR(20)   NOT NULL,
    num_doc_visitante       VARCHAR(20)   NOT NULL,
    ruta_estado             VARCHAR(60),
    ruta_municipio          VARCHAR(80),
    ruta_nombre             VARCHAR(120),
    hito_estado             VARCHAR(60),
    hito_municipio          VARCHAR(80),
    hito_parroquia          VARCHAR(80),
    hito_nombre             VARCHAR(120),
    CONSTRAINT pk_evaluacion PRIMARY KEY (codigo_resena),
    CONSTRAINT fk_evaluacion_visitante FOREIGN KEY (tipo_doc_visitante, num_doc_visitante)
        REFERENCES visitante (tipo_documento, numero_documento) ON UPDATE CASCADE,
    CONSTRAINT fk_evaluacion_ruta FOREIGN KEY (ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES ruta (nombre_estado, nombre_municipio, nombre) ON UPDATE CASCADE,
    CONSTRAINT fk_evaluacion_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre) ON UPDATE CASCADE,
    -- RR-45
    CONSTRAINT ck_evaluacion_ruta_completa CHECK (
        num_nulls(ruta_estado, ruta_municipio, ruta_nombre) IN (0, 3)),
    CONSTRAINT ck_evaluacion_hito_completo CHECK (
        num_nulls(hito_estado, hito_municipio, hito_parroquia, hito_nombre) IN (0, 4)),
    CONSTRAINT ck_evaluacion_ruta_xor_hito CHECK (
        (ruta_nombre IS NOT NULL) <> (hito_nombre IS NOT NULL)),
    -- RR-46
    CONSTRAINT ck_evaluacion_calificacion CHECK (calificacion BETWEEN 1 AND 5),
    CONSTRAINT ck_evaluacion_seguridad    CHECK (indice_seguridad BETWEEN 1 AND 5)
);

-- =============================================================================
--  RESTRICCIONES QUE NO SE PUEDEN EXPRESAR CON PK/FK/UNIQUE/CHECK
--  (consultan otras filas/tablas o la fecha actual). Se implementan con
--  triggers, funciones y procedimientos en los archivos 02_integridad_*.sql:
--
--  Totalidad / cardinalidad mínima:
--    RR-01 estado ≥1 municipio · RR-02 municipio ≥1 parroquia
--    RR-07 hito ≥1 categoría · RR-08 evento ≥1 hito · RR-09 registra ≥1 fecha_hora
--    RR-12 vía ≥1 modalidad · RR-13 parada ≥1 vía · RR-18 ruta ≥1 hito
--    RR-19 ruta ≥1 vía · RR-20 dinámica ≥1 preferencia · RR-22 ruta ≥2 elementos
--    RR-24 realiza ≥1 fecha_hora · RR-27 guía ≥1 idioma · RR-32 experiencia ≥1 hito o servicio
--    RR-50 ruta ≥1 categoría
--  Coherencia entre tablas:
--    RR-14 parada activa ⇒ alguna vía habilitada
--    RR-15 transbordo no permitido en vía con cierre total
--    RR-17 toda ruta es fija XOR dinámica (las FK solo garantizan "a lo sumo"
--          una fila en cada subtipo; falta disyunción y totalidad)
--    RR-21 orden único y consecutivo 1..n combinando incluye_hito e incluye_parada
--          (aquí solo se garantiza unicidad dentro de cada tabla por separado)
--    RR-28 cada generador pertenece a exactamente un visitante, guía o institución
--    RR-29 cada validador pertenece a exactamente un comercio o guía
--          (aquí UNIQUE garantiza que no se repite dentro de una misma tabla)
--    RR-33 hitos de una experiencia ∈ hitos de su ruta
--    RR-36 canje de hito dentro de una franja de horario_visita
--    RR-37 canje de servicio dentro del horario del comercio
--    RR-42 incidencia de visitante/guía: preliminar ⇔ rif_verifica IS NULL
--    RR-44 incidencia activa solo hasta la fecha estimada o la prórroga (usa HOY)
--    RR-47, RR-48, RR-49 evaluación respaldada por recorrido/paso previo
-- =============================================================================
