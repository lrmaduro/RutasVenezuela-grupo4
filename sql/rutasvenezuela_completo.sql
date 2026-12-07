-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  rutasvenezuela_completo.sql · Todo el proyecto en un solo archivo (01 a 09).
--  Cómo ejecutarlo en pgAdmin:
--    1. Crear la base de datos rutas_venezuela (Databases > Create > Database).
--    2. Con esa base seleccionada, abrir Tools > Query Tool.
--    3. Abrir este archivo (Open File) y presionar F5.
--  No se edita a mano: se cambia el script de origen y se ejecuta npm run sql:unir.
-- =============================================================================

-- >>>>> 01_drop.sql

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

-- >>>>> 02_create.sql

-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  02_create.sql · Creación de las 48 tablas (CREATE TABLE) · PostgreSQL
--
--  Nomenclatura aplicada (estándar del curso):
--    · Columnas: tipo de dato y nulidad explícita (NULL | NOT NULL).
--    · Clave primaria        : pk_<tabla>
--    · Clave alterna (UNIQUE): ak_<tabla>[_<detalle>]
--    · Clave foránea         : fk_<tabla1>_<tabla2>[_<rol>]
--    · CHECK de dominio      : dom_<tabla>_<columna>
--    · Las restricciones explícitas de tabla exp_<tabla>_r_<n> (n = número de la
--      RR del Impreso 2) y los valores DEFAULT se agregan en 03_alter.sql.
--    · Municipio y parroquia se borran en cascada con su estado o municipio: así
--      se puede eliminar un nivel vacío del territorio sin violar RR-01 y RR-02.
-- =============================================================================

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
        REFERENCES estado (nombre) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Autor: Mauricio
CREATE TABLE parroquia (
    nombre_estado           VARCHAR(60)   NOT NULL,
    nombre_municipio        VARCHAR(80)   NOT NULL,
    nombre                  VARCHAR(80)   NOT NULL,
    CONSTRAINT pk_parroquia PRIMARY KEY (nombre_estado, nombre_municipio, nombre),
    CONSTRAINT fk_parroquia_municipio FOREIGN KEY (nombre_estado, nombre_municipio)
        REFERENCES municipio (nombre_estado, nombre) ON UPDATE CASCADE ON DELETE CASCADE
);

-- =============================================================================
-- 2. MÓDULO ACTORES (va antes que Patrimonio y Rutas por dependencias de FK)
-- =============================================================================
-- Autor: Luis
CREATE TABLE idioma (
    nombre                  VARCHAR(40)   NOT NULL,
    CONSTRAINT pk_idioma PRIMARY KEY (nombre)
);

-- Claves sustitutas de las categorías (unión) GENERADOR y VALIDADOR.
-- Autor: Luis
CREATE TABLE generador (
    id_generador            INTEGER       NOT NULL,
    CONSTRAINT pk_generador PRIMARY KEY (id_generador)
);

-- Autor: Luis
CREATE TABLE validador (
    id_validador            INTEGER       NOT NULL,
    CONSTRAINT pk_validador PRIMARY KEY (id_validador)
);

-- Autor: Luis
CREATE TABLE visitante (
    tipo_documento          VARCHAR(20)   NOT NULL,
    numero_documento        VARCHAR(20)   NOT NULL,
    primer_nombre           VARCHAR(40)   NULL,
    segundo_nombre          VARCHAR(40)   NULL,
    primer_apellido         VARCHAR(40)   NULL,
    segundo_apellido        VARCHAR(40)   NULL,
    pais_origen             VARCHAR(60)   NULL,
    telefono_emergencia     VARCHAR(20)   NULL,
    grupo_sanguineo         VARCHAR(3)    NULL,
    contrasena              VARCHAR(255)  NOT NULL,   -- se guarda el hash
    idioma_nativo           VARCHAR(40)   NOT NULL,
    id_generador            INTEGER       NULL,
    CONSTRAINT pk_visitante PRIMARY KEY (tipo_documento, numero_documento),
    CONSTRAINT ak_visitante_generador UNIQUE (id_generador),
    CONSTRAINT fk_visitante_idioma FOREIGN KEY (idioma_nativo)
        REFERENCES idioma (nombre) ON UPDATE CASCADE,
    CONSTRAINT fk_visitante_generador FOREIGN KEY (id_generador)
        REFERENCES generador (id_generador),
    -- RR-51
    CONSTRAINT dom_visitante_tipo_documento
        CHECK (tipo_documento IN ('cédula de identidad', 'pasaporte')),
    CONSTRAINT dom_visitante_grupo_sanguineo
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
    acreditacion            VARCHAR(100)  NULL,
    anios_trayectoria       SMALLINT      NULL,
    tarifa_horaria          NUMERIC(10,2) NULL,
    zona_asignada           VARCHAR(100)  NULL,
    contrasena              VARCHAR(255)  NOT NULL,
    id_generador            INTEGER       NULL,
    id_validador            INTEGER       NULL,
    CONSTRAINT pk_guia PRIMARY KEY (num_registro_turistico, codigo_licencia),
    CONSTRAINT ak_guia_generador UNIQUE (id_generador),
    CONSTRAINT ak_guia_validador UNIQUE (id_validador),
    CONSTRAINT fk_guia_generador FOREIGN KEY (id_generador)
        REFERENCES generador (id_generador),
    CONSTRAINT fk_guia_validador FOREIGN KEY (id_validador)
        REFERENCES validador (id_validador),
    CONSTRAINT dom_guia_anios_trayectoria CHECK (anios_trayectoria >= 0),
    CONSTRAINT dom_guia_tarifa_horaria    CHECK (tarifa_horaria >= 0)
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
    categoria_comercial     VARCHAR(60)   NULL,
    aforo                   INTEGER       NULL,
    permiso_sanitario       VARCHAR(40)   NULL,
    latitud                 NUMERIC(9,6)  NOT NULL,
    longitud                NUMERIC(9,6)  NOT NULL,
    elevacion               NUMERIC(7,2)  NULL,
    hora_apertura           TIME          NULL,
    hora_cierre             TIME          NULL,
    cuenta_bancaria         VARCHAR(20)   NULL,
    contrasena              VARCHAR(255)  NOT NULL,
    id_validador            INTEGER       NULL,
    CONSTRAINT pk_comercio PRIMARY KEY (rif),
    -- RR-25
    CONSTRAINT ak_comercio_razon_social UNIQUE (razon_social),
    CONSTRAINT ak_comercio_validador UNIQUE (id_validador),
    CONSTRAINT fk_comercio_validador FOREIGN KEY (id_validador)
        REFERENCES validador (id_validador),
    -- RR-05
    CONSTRAINT dom_comercio_latitud  CHECK (latitud  BETWEEN -90  AND 90),
    CONSTRAINT dom_comercio_longitud CHECK (longitud BETWEEN -180 AND 180),
    CONSTRAINT dom_comercio_aforo    CHECK (aforo >= 0)
);

-- Autor: Luis
CREATE TABLE institucion (
    rif_institucional       VARCHAR(12)   NOT NULL,
    denominacion_oficial    VARCHAR(150)  NOT NULL,
    nivel_territorial       VARCHAR(20)   NULL,
    enlace_primer_nombre    VARCHAR(40)   NULL,
    enlace_segundo_nombre   VARCHAR(40)   NULL,
    enlace_primer_apellido  VARCHAR(40)   NULL,
    enlace_segundo_apellido VARCHAR(40)   NULL,
    decreto_adscripcion     VARCHAR(100)  NULL,
    contrasena              VARCHAR(255)  NOT NULL,
    id_generador            INTEGER       NULL,
    CONSTRAINT pk_institucion PRIMARY KEY (rif_institucional),
    -- RR-26
    CONSTRAINT ak_institucion_denominacion UNIQUE (denominacion_oficial),
    CONSTRAINT ak_institucion_generador UNIQUE (id_generador),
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
    elevacion               NUMERIC(7,2)  NULL,
    estado_operativo        VARCHAR(30)   NOT NULL,
    libre_acceso            BOOLEAN       NULL,
    CONSTRAINT pk_hito PRIMARY KEY (nombre_estado, nombre_municipio, nombre_parroquia, nombre),
    CONSTRAINT fk_hito_parroquia FOREIGN KEY (nombre_estado, nombre_municipio, nombre_parroquia)
        REFERENCES parroquia (nombre_estado, nombre_municipio, nombre) ON UPDATE CASCADE,
    -- RR-03
    CONSTRAINT dom_hito_estado_operativo CHECK (estado_operativo IN
        ('disponible', 'en restauración', 'clausurado temporalmente', 'cerrado permanentemente')),
    -- RR-05
    CONSTRAINT dom_hito_latitud  CHECK (latitud  BETWEEN -90  AND 90),
    CONSTRAINT dom_hito_longitud CHECK (longitud BETWEEN -180 AND 180)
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
    CONSTRAINT dom_horario_visita_dia_semana CHECK (dia_semana IN
        ('lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'))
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
    fecha_inicio            DATE          NULL,
    fecha_fin               DATE          NULL,
    CONSTRAINT pk_evento PRIMARY KEY (nombre)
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
    altitud_suelo           NUMERIC(7,2)  NULL,
    azimut                  NUMERIC(6,3)  NULL,
    inclinacion             NUMERIC(6,3)  NULL,
    rotacion                NUMERIC(6,3)  NULL,
    radio_activacion        NUMERIC(8,2)  NULL,
    escala                  NUMERIC(8,3)  NULL,
    hito_estado             VARCHAR(60)   NOT NULL,
    hito_municipio          VARCHAR(80)   NOT NULL,
    hito_parroquia          VARCHAR(80)   NOT NULL,
    hito_nombre             VARCHAR(120)  NOT NULL,
    CONSTRAINT pk_anclaje PRIMARY KEY (id_recurso_3d),
    CONSTRAINT fk_anclaje_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE,
    -- RR-05
    CONSTRAINT dom_anclaje_latitud          CHECK (latitud  BETWEEN -90  AND 90),
    CONSTRAINT dom_anclaje_longitud         CHECK (longitud BETWEEN -180 AND 180),
    CONSTRAINT dom_anclaje_azimut           CHECK (azimut >= 0 AND azimut < 360),
    CONSTRAINT dom_anclaje_radio_activacion CHECK (radio_activacion > 0),
    CONSTRAINT dom_anclaje_escala           CHECK (escala > 0)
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
    tipo_via                VARCHAR(30)   NULL,
    condicion_terreno       VARCHAR(40)   NULL,
    estado_habilitacion     VARCHAR(40)   NOT NULL,
    CONSTRAINT pk_via PRIMARY KEY (nombre_estado, nombre_municipio, nombre),
    CONSTRAINT fk_via_municipio FOREIGN KEY (nombre_estado, nombre_municipio)
        REFERENCES municipio (nombre_estado, nombre) ON UPDATE CASCADE,
    -- RR-10
    CONSTRAINT dom_via_estado_habilitacion CHECK (estado_habilitacion IN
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
    nombre                  VARCHAR(120)  NULL,
    tarifa_basica           NUMERIC(10,2) NULL,
    adecuacion_discapacidad BOOLEAN       NULL,
    latitud                 NUMERIC(9,6)  NOT NULL,
    longitud                NUMERIC(9,6)  NOT NULL,
    elevacion               NUMERIC(7,2)  NULL,
    hora_apertura           TIME          NULL,
    hora_cierre             TIME          NULL,
    estado_operativo        VARCHAR(20)   NOT NULL,
    frecuencia_min          SMALLINT      NULL,
    aforo_maximo            INTEGER       NULL,
    techo                   BOOLEAN       NULL,
    iluminacion             BOOLEAN       NULL,
    taquilla                BOOLEAN       NULL,
    vigilancia              BOOLEAN       NULL,
    estacionamiento         BOOLEAN       NULL,
    resguardo_bicicletas    BOOLEAN       NULL,
    nombre_modalidad        VARCHAR(40)   NOT NULL,
    CONSTRAINT pk_parada PRIMARY KEY (codigo_terminal),
    CONSTRAINT fk_parada_modalidad FOREIGN KEY (nombre_modalidad)
        REFERENCES modalidad (nombre) ON UPDATE CASCADE,
    -- RR-11
    CONSTRAINT dom_parada_estado_operativo CHECK (estado_operativo IN
        ('activa', 'en mantenimiento', 'fuera de servicio')),
    -- RR-05
    CONSTRAINT dom_parada_latitud        CHECK (latitud  BETWEEN -90  AND 90),
    CONSTRAINT dom_parada_longitud       CHECK (longitud BETWEEN -180 AND 180),
    CONSTRAINT dom_parada_tarifa_basica  CHECK (tarifa_basica >= 0),
    CONSTRAINT dom_parada_frecuencia_min CHECK (frecuencia_min > 0),
    CONSTRAINT dom_parada_aforo_maximo   CHECK (aforo_maximo > 0)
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
    duracion_estimada       SMALLINT      NULL,   -- minutos
    mejor_horario_inicio    TIME          NULL,
    nivel_dificultad        VARCHAR(5)    NULL,
    CONSTRAINT pk_ruta PRIMARY KEY (nombre_estado, nombre_municipio, nombre),
    CONSTRAINT fk_ruta_municipio FOREIGN KEY (nombre_estado, nombre_municipio)
        REFERENCES municipio (nombre_estado, nombre) ON UPDATE CASCADE,
    -- RR-16
    CONSTRAINT dom_ruta_nivel_dificultad  CHECK (nivel_dificultad IN ('baja', 'media', 'alta')),
    CONSTRAINT dom_ruta_duracion_estimada CHECK (duracion_estimada > 0)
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
    CONSTRAINT ak_incluye_hito_orden UNIQUE (ruta_estado, ruta_municipio, ruta_nombre, orden),
    CONSTRAINT fk_incluye_hito_ruta FOREIGN KEY (ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES ruta (nombre_estado, nombre_municipio, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_incluye_hito_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre) ON UPDATE CASCADE,
    CONSTRAINT dom_incluye_hito_orden CHECK (orden >= 1)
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
    CONSTRAINT ak_incluye_parada_orden UNIQUE (ruta_estado, ruta_municipio, ruta_nombre, orden),
    CONSTRAINT fk_incluye_parada_ruta FOREIGN KEY (ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES ruta (nombre_estado, nombre_municipio, nombre)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_incluye_parada_parada FOREIGN KEY (codigo_terminal)
        REFERENCES parada (codigo_terminal) ON UPDATE CASCADE,
    CONSTRAINT dom_incluye_parada_orden CHECK (orden >= 1)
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
    descripcion             TEXT          NULL,
    precio_total            NUMERIC(12,2) NULL,
    cupo_maximo             INTEGER       NULL,
    porcentaje_descuento    NUMERIC(5,2)  NULL,
    fecha_vencimiento       DATE          NULL,
    codigo_promocional      VARCHAR(30)   NULL,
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
    -- RR-31
    CONSTRAINT dom_experiencia_cupo_maximo          CHECK (cupo_maximo >= 1),
    CONSTRAINT dom_experiencia_porcentaje_descuento CHECK (porcentaje_descuento BETWEEN 0 AND 100),
    CONSTRAINT dom_experiencia_precio_total         CHECK (precio_total >= 0)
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
    tipologia               VARCHAR(60)   NULL,
    CONSTRAINT pk_servicio PRIMARY KEY (rif_comercio, nombre),
    CONSTRAINT fk_servicio_comercio FOREIGN KEY (rif_comercio)
        REFERENCES comercio (rif) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Autor: Luis
CREATE TABLE credencial (
    codigo_verificacion     VARCHAR(40)   NOT NULL,
    fecha_hora_visita       TIMESTAMP     NULL,
    monto_abonado           NUMERIC(12,2) NULL,
    cantidad_beneficiarios  SMALLINT      NULL,
    estado                  VARCHAR(10)   NOT NULL,
    fecha_hora_canje        TIMESTAMP     NULL,
    tipo_doc_visitante      VARCHAR(20)   NOT NULL,
    num_doc_visitante       VARCHAR(20)   NOT NULL,
    hito_estado             VARCHAR(60)   NULL,
    hito_municipio          VARCHAR(80)   NULL,
    hito_parroquia          VARCHAR(80)   NULL,
    hito_nombre             VARCHAR(120)  NULL,
    rif_comercio            VARCHAR(12)   NULL,
    nombre_servicio         VARCHAR(120)  NULL,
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
    CONSTRAINT dom_credencial_estado                 CHECK (estado IN ('emitido', 'canjeado', 'cancelado', 'vencido')),
    CONSTRAINT dom_credencial_cantidad_beneficiarios CHECK (cantidad_beneficiarios >= 1),
    CONSTRAINT dom_credencial_monto_abonado          CHECK (monto_abonado >= 0)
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
    numero_reporte            INTEGER       NOT NULL,
    fecha_hora_deteccion      TIMESTAMP     NULL,
    fecha_estimada_resolucion DATE          NULL,
    narrativa                 TEXT          NULL,
    estado                    VARCHAR(10)   NOT NULL,
    severidad                 VARCHAR(10)   NOT NULL,
    fecha_prorroga            DATE          NULL,
    justificacion             TEXT          NULL,
    id_generador              INTEGER       NOT NULL,
    hito_estado               VARCHAR(60)   NULL,
    hito_municipio            VARCHAR(80)   NULL,
    hito_parroquia            VARCHAR(80)   NULL,
    hito_nombre               VARCHAR(120)  NULL,
    via_estado                VARCHAR(60)   NULL,
    via_municipio             VARCHAR(80)   NULL,
    via_nombre                VARCHAR(120)  NULL,
    tramo_inicio_latitud      NUMERIC(9,6)  NULL,
    tramo_inicio_longitud     NUMERIC(9,6)  NULL,
    tramo_fin_latitud         NUMERIC(9,6)  NULL,
    tramo_fin_longitud        NUMERIC(9,6)  NULL,
    rif_verifica              VARCHAR(12)   NULL,
    rif_cierra                VARCHAR(12)   NULL,
    CONSTRAINT pk_incidencia PRIMARY KEY (numero_reporte),
    CONSTRAINT fk_incidencia_generador FOREIGN KEY (id_generador)
        REFERENCES generador (id_generador),
    CONSTRAINT fk_incidencia_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre) ON UPDATE CASCADE,
    CONSTRAINT fk_incidencia_via FOREIGN KEY (via_estado, via_municipio, via_nombre)
        REFERENCES via (nombre_estado, nombre_municipio, nombre) ON UPDATE CASCADE,
    CONSTRAINT fk_incidencia_institucion_verifica FOREIGN KEY (rif_verifica)
        REFERENCES institucion (rif_institucional) ON UPDATE CASCADE,
    CONSTRAINT fk_incidencia_institucion_cierra FOREIGN KEY (rif_cierra)
        REFERENCES institucion (rif_institucional) ON UPDATE CASCADE,
    -- RR-40
    CONSTRAINT dom_incidencia_estado    CHECK (estado IN ('preliminar', 'activo', 'resuelto')),
    CONSTRAINT dom_incidencia_severidad CHECK (severidad IN ('bajo', 'medio', 'crítico'))
);

-- =============================================================================
-- 8. MÓDULO EVALUACIONES
-- =============================================================================
-- Autor: Luis
CREATE TABLE evaluacion (
    codigo_resena           VARCHAR(40)   NOT NULL,
    calificacion            SMALLINT      NULL,
    indice_seguridad        SMALLINT      NULL,
    fecha_emision           DATE          NULL,
    opinion                 TEXT          NULL,
    verificacion_recorrido  BOOLEAN       NULL,
    tipo_doc_visitante      VARCHAR(20)   NOT NULL,
    num_doc_visitante       VARCHAR(20)   NOT NULL,
    ruta_estado             VARCHAR(60)   NULL,
    ruta_municipio          VARCHAR(80)   NULL,
    ruta_nombre             VARCHAR(120)  NULL,
    hito_estado             VARCHAR(60)   NULL,
    hito_municipio          VARCHAR(80)   NULL,
    hito_parroquia          VARCHAR(80)   NULL,
    hito_nombre             VARCHAR(120)  NULL,
    CONSTRAINT pk_evaluacion PRIMARY KEY (codigo_resena),
    CONSTRAINT fk_evaluacion_visitante FOREIGN KEY (tipo_doc_visitante, num_doc_visitante)
        REFERENCES visitante (tipo_documento, numero_documento) ON UPDATE CASCADE,
    CONSTRAINT fk_evaluacion_ruta FOREIGN KEY (ruta_estado, ruta_municipio, ruta_nombre)
        REFERENCES ruta (nombre_estado, nombre_municipio, nombre) ON UPDATE CASCADE,
    CONSTRAINT fk_evaluacion_hito FOREIGN KEY (hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre) ON UPDATE CASCADE,
    -- RR-46
    CONSTRAINT dom_evaluacion_calificacion     CHECK (calificacion BETWEEN 1 AND 5),
    CONSTRAINT dom_evaluacion_indice_seguridad CHECK (indice_seguridad BETWEEN 1 AND 5)
);

-- >>>>> 03_alter.sql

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

-- >>>>> 04_indices.sql

-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  04_indices.sql · Diseño físico. Índices B+-tree secundarios (los de clave
--  primaria y UNIQUE los crea el motor). Se crean pocos para no frenar las
--  inserciones; cada uno indica la consulta que acelera y el caso de la
--  práctica de índices que lo justifica.
-- =============================================================================

-- Búsqueda de hitos por nombre sin distinguir mayúsculas (pantalla de hitos de
-- la aplicación y consulta C01). Un WHERE UPPER(nombre) LIKE ... no puede usar
-- el índice de la clave primaria; hace falta un índice basado en la función
-- (Práctica, caso 3).
-- Autor: Mauricio
CREATE INDEX idx_hito_nombre_upper   -- excepción: CREATE INDEX (diseño físico)
    ON hito (UPPER(nombre));

-- Incidencias activas y vencidas (vistas vr02 y vc06): filtran
-- por estado y comparan la fecha estimada de resolución. Índice compuesto con
-- estado como prefijo izquierdo, porque es la columna de igualdad (Práctica,
-- caso 4).
-- Autor: Mauricio
CREATE INDEX idx_incidencia_estado_fecha   -- excepción: CREATE INDEX (diseño físico)
    ON incidencia (estado, fecha_estimada_resolucion);

-- FK de incluye_hito hacia hito: la ficha del hito (vc01) y el borrado de hitos
-- buscan las rutas que incluyen un hito. La clave primaria empieza por la ruta,
-- así que no sirve para buscar por hito (Práctica, caso de índice secundario
-- sobre clave foránea).
-- Autor: Carlota
CREATE INDEX idx_incluye_hito_hito   -- excepción: CREATE INDEX (diseño físico)
    ON incluye_hito (hito_estado, hito_municipio, hito_parroquia, hito_nombre);

-- FK de credencial hacia visitante: «Mis credenciales» y los reportes buscan
-- las credenciales de un visitante; la clave primaria es el código (Práctica,
-- caso de índice secundario sobre clave foránea).
-- Autor: Luis
CREATE INDEX idx_credencial_visitante   -- excepción: CREATE INDEX (diseño físico)
    ON credencial (tipo_doc_visitante, num_doc_visitante);

-- >>>>> 05_integridad.sql

-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  05_integridad.sql · Restricciones explícitas que necesitan otras tablas
--  (triggers), funciones y procedimientos almacenados en PL/pgSQL.
--
--  Cómo se cumplen las cardinalidades mínimas («al menos uno»):
--    a) Los procedimientos sp_registrar_* / sp_crear_* insertan el padre junto
--       con su primer hijo; los hijos adicionales se agregan con sp_agregar_*.
--    b) Un trigger BEFORE DELETE en la tabla hija impide borrar el último hijo
--       mientras el padre exista. Si se borra el padre, los hijos se van en
--       cascada y el trigger lo permite (el padre ya no existe).
--  Cada función de trigger pertenece a una sola tabla; si la regla es la misma
--  al insertar y al modificar, una función atiende los dos eventos.
--  Los procedimientos que llama la aplicación son SECURITY DEFINER (se ejecutan
--  con los permisos del dueño, como los «definer rights» de Oracle): el usuario
--  de la aplicación no tiene permisos sobre las tablas.
--  Los mensajes de error empiezan por el número de la restricción (RR-xx).
--  Los procedimientos de varios pasos avisan del fallo en su sección EXCEPTION y
--  vuelven a lanzar el error con RAISE: el bloque deshace lo que hizo y quien
--  llamó recibe el mensaje original. No usan COMMIT ni ROLLBACK porque en
--  PostgreSQL un procedimiento SECURITY DEFINER no puede terminar la transacción;
--  la confirma o la deshace quien lo llama.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Limpieza: 01_drop.sql borra las tablas (y con ellas triggers y vistas), pero
-- las rutinas con privilegios otorgados quedan e impedirían borrar los roles de
-- 09_seguridad.sql al ejecutar el script otra vez.
-- Autor: Luis
-- -----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_login;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP FUNCTION IF EXISTS fn_validar_credencial;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_estado;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_municipio;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_parroquia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_renombrar_territorio;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_eliminar_territorio;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_hito;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_evento;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_via;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_modificar_via;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_eliminar_via;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_modalidad_via;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_quitar_modalidad_via;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_tridimensionalidad;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_quitar_tridimensionalidad;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_parada;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_via_parada;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_crear_ruta_fija;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_parada_ruta;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_catalogo;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_renombrar_catalogo;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_eliminar_catalogo;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_guardar_perfil_institucion;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_reportar_incidencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_reportar_incidencia_ente;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_reportar_incidencia_visitante;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_reportar_incidencia_guia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_verificar_incidencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_descartar_incidencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_prorrogar_incidencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_resolver_incidencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_servicio;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_modificar_servicio;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_eliminar_servicio;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_crear_experiencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_hito_experiencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_servicio_experiencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_canjear_credencial;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_guardar_perfil_comercio;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_guardar_perfil_guia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_quitar_especialidades;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_especialidad;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_idioma_guia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_quitar_idioma_guia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_crear_ruta_dinamica;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_hito_ruta;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_modalidad_ruta;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_paso;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_modificar_paso;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_eliminar_paso;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_recorrido;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_modificar_recorrido;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_eliminar_recorrido;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_emitir_credencial;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_emitir_credencial_experiencia;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_cancelar_credencial;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_evaluacion;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_guardar_perfil_visitante;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_quitar_accesibilidades;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_agregar_accesibilidad;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP PROCEDURE IF EXISTS sp_registrar_visitante;   -- excepción: IF EXISTS para poder ejecutar el script varias veces

-- -----------------------------------------------------------------------------
-- 0. Funciones de apoyo
-- -----------------------------------------------------------------------------
-- Día de la semana en español de una fecha y hora (RR-36: horario por día).
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_dia_semana(p_momento TIMESTAMP)
RETURNS VARCHAR LANGUAGE plpgsql AS $$
DECLARE
    v_dia INTEGER;
BEGIN
    v_dia := EXTRACT(DOW FROM p_momento);   -- excepción: EXTRACT(DOW) para saber el día de la semana
    IF v_dia = 0 THEN RETURN 'domingo';
    ELSIF v_dia = 1 THEN RETURN 'lunes';
    ELSIF v_dia = 2 THEN RETURN 'martes';
    ELSIF v_dia = 3 THEN RETURN 'miércoles';
    ELSIF v_dia = 4 THEN RETURN 'jueves';
    ELSIF v_dia = 5 THEN RETURN 'viernes';
    END IF;
    RETURN 'sábado';
END $$;

-- Distancia aproximada en km entre dos coordenadas. Un grado de latitud mide
-- unos 111 km y, a la latitud de Venezuela (0° a 12° N), un grado de longitud
-- mide unos 109 km (111 × cos 10°). Para distancias cortas (paradas, comercios
-- y anclajes cercanos) el error es menor que el 2 %.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_distancia_km(p_lat1 NUMERIC, p_lon1 NUMERIC, p_lat2 NUMERIC, p_lon2 NUMERIC)
RETURNS NUMERIC LANGUAGE plpgsql AS $$
DECLARE
    v_norte NUMERIC;
    v_este  NUMERIC;
BEGIN
    v_norte := (p_lat2 - p_lat1) * 111;
    v_este  := (p_lon2 - p_lon1) * 109;
    RETURN SQRT(v_norte * v_norte + v_este * v_este);   -- excepción: SQRT para la distancia
END $$;

-- Siguiente número de cuatro cifras como texto (0001, 0002, ...).
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_cuatro_cifras(p_numero INTEGER)
RETURNS VARCHAR LANGUAGE plpgsql AS $$
BEGIN
    IF p_numero < 10 THEN RETURN '000' || p_numero;
    ELSIF p_numero < 100 THEN RETURN '00' || p_numero;
    ELSIF p_numero < 1000 THEN RETURN '0' || p_numero;
    END IF;
    RETURN '' || p_numero;
END $$;

-- Al cambiar el nombre de un territorio, ON UPDATE CASCADE actualiza las tablas
-- una por una y, por un momento, unas tienen el nombre nuevo y otras el viejo.
-- Estas funciones dicen si la clave anterior (OLD) ya no existe: en ese caso solo
-- cambió el nombre y los triggers no repiten su revisión. Al insertar, OLD es
-- nulo, devuelven FALSE y la revisión se hace.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_hito_renombrado(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR, p_nombre VARCHAR)
RETURNS BOOLEAN LANGUAGE plpgsql AS $$
BEGIN
    RETURN p_nombre IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM hito WHERE nombre_estado = p_estado AND nombre_municipio = p_municipio
                          AND nombre_parroquia = p_parroquia AND nombre = p_nombre);
END $$;

-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_ruta_renombrada(p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR)
RETURNS BOOLEAN LANGUAGE plpgsql AS $$
BEGIN
    RETURN p_nombre IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM ruta WHERE nombre_estado = p_estado AND nombre_municipio = p_municipio
                          AND nombre = p_nombre);
END $$;

-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_visitante_renombrado(p_tipo_doc VARCHAR, p_num_doc VARCHAR)
RETURNS BOOLEAN LANGUAGE plpgsql AS $$
BEGIN
    RETURN p_num_doc IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM visitante WHERE tipo_documento = p_tipo_doc AND numero_documento = p_num_doc);
END $$;

-- =============================================================================
-- 1. TERRITORIO · Autor: Mauricio
-- =============================================================================
-- RR-01: todo estado tiene al menos un municipio.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_t_municipio_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM estado WHERE nombre = OLD.nombre_estado)
       AND NOT EXISTS (SELECT 1 FROM municipio
                        WHERE nombre_estado = OLD.nombre_estado AND nombre <> OLD.nombre) THEN
        RAISE EXCEPTION 'RR-01: el estado % debe conservar al menos un municipio', OLD.nombre_estado;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_municipio_borrar BEFORE DELETE ON municipio
    FOR EACH ROW EXECUTE FUNCTION fn_t_municipio_borrar();

-- RR-02: todo municipio tiene al menos una parroquia.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_t_parroquia_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM municipio
                WHERE nombre_estado = OLD.nombre_estado AND nombre = OLD.nombre_municipio)
       AND NOT EXISTS (SELECT 1 FROM parroquia
                        WHERE nombre_estado = OLD.nombre_estado AND nombre_municipio = OLD.nombre_municipio
                          AND nombre <> OLD.nombre) THEN
        RAISE EXCEPTION 'RR-02: el municipio % debe conservar al menos una parroquia', OLD.nombre_municipio;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_parroquia_borrar BEFORE DELETE ON parroquia
    FOR EACH ROW EXECUTE FUNCTION fn_t_parroquia_borrar();

-- RR-01 y RR-02: el estado se registra con su primer municipio y su primera parroquia.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_registrar_estado(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO estado (nombre) VALUES (p_estado);
    INSERT INTO municipio (nombre_estado, nombre) VALUES (p_estado, p_municipio);
    INSERT INTO parroquia (nombre_estado, nombre_municipio, nombre) VALUES (p_estado, p_municipio, p_parroquia);
END $$;

-- RR-02: el municipio se registra con su primera parroquia.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_registrar_municipio(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO municipio (nombre_estado, nombre) VALUES (p_estado, p_municipio);
    INSERT INTO parroquia (nombre_estado, nombre_municipio, nombre) VALUES (p_estado, p_municipio, p_parroquia);
END $$;

-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_agregar_parroquia(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO parroquia (nombre_estado, nombre_municipio, nombre) VALUES (p_estado, p_municipio, p_parroquia);
END $$;

-- Cambia el nombre de un estado, municipio o parroquia (las FK lo propagan con ON UPDATE CASCADE).
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_renombrar_territorio(p_nivel VARCHAR, p_estado VARCHAR, p_municipio VARCHAR,
                                                    p_viejo VARCHAR, p_nuevo VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF p_nivel = 'estado' THEN
        UPDATE estado SET nombre = p_nuevo WHERE nombre = p_viejo;
    ELSIF p_nivel = 'municipio' THEN
        UPDATE municipio SET nombre = p_nuevo WHERE nombre_estado = p_estado AND nombre = p_viejo;
    ELSIF p_nivel = 'parroquia' THEN
        UPDATE parroquia SET nombre = p_nuevo
         WHERE nombre_estado = p_estado AND nombre_municipio = p_municipio AND nombre = p_viejo;
    ELSE
        RAISE EXCEPTION 'Nivel de territorio no válido: %', p_nivel;
    END IF;
END $$;

-- Borra un nivel del territorio. Sus niveles inferiores se van en cascada; si tiene
-- hitos, vías o rutas, las FK lo impiden. RR-01 y RR-02 impiden dejar un padre vacío.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_eliminar_territorio(p_nivel VARCHAR, p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF p_nivel = 'estado' THEN
        DELETE FROM estado WHERE nombre = p_nombre;
    ELSIF p_nivel = 'municipio' THEN
        DELETE FROM municipio WHERE nombre_estado = p_estado AND nombre = p_nombre;
    ELSIF p_nivel = 'parroquia' THEN
        DELETE FROM parroquia WHERE nombre_estado = p_estado AND nombre_municipio = p_municipio AND nombre = p_nombre;
    ELSE
        RAISE EXCEPTION 'Nivel de territorio no válido: %', p_nivel;
    END IF;
END $$;

-- =============================================================================
-- 2. PATRIMONIO Y REALIDAD AUMENTADA · Autor: Mauricio
-- =============================================================================
-- RR-07: todo hito pertenece a al menos una categoría.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_t_clasificado_en_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM hito
                WHERE nombre_estado = OLD.hito_estado AND nombre_municipio = OLD.hito_municipio
                  AND nombre_parroquia = OLD.hito_parroquia AND nombre = OLD.hito_nombre)
       AND NOT EXISTS (SELECT 1 FROM clasificado_en
                        WHERE hito_estado = OLD.hito_estado AND hito_municipio = OLD.hito_municipio
                          AND hito_parroquia = OLD.hito_parroquia AND hito_nombre = OLD.hito_nombre
                          AND nombre_categoria <> OLD.nombre_categoria) THEN
        RAISE EXCEPTION 'RR-07: el hito % debe conservar al menos una categoría', OLD.hito_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_clasificado_en_borrar BEFORE DELETE ON clasificado_en
    FOR EACH ROW EXECUTE FUNCTION fn_t_clasificado_en_borrar();

-- RR-08: todo evento se programa en al menos un hito.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_t_programa_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM evento WHERE nombre = OLD.nombre_evento)
       AND NOT EXISTS (SELECT 1 FROM programa
                        WHERE nombre_evento = OLD.nombre_evento
                          AND NOT (hito_estado = OLD.hito_estado AND hito_municipio = OLD.hito_municipio
                                   AND hito_parroquia = OLD.hito_parroquia AND hito_nombre = OLD.hito_nombre)) THEN
        RAISE EXCEPTION 'RR-08: el evento % debe programarse en al menos un hito', OLD.nombre_evento;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_programa_borrar BEFORE DELETE ON programa
    FOR EACH ROW EXECUTE FUNCTION fn_t_programa_borrar();

-- RR-09: todo paso registrado tiene al menos una fecha y hora.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_t_registra_fecha_hora_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM registra
                WHERE tipo_doc_visitante = OLD.tipo_doc_visitante AND num_doc_visitante = OLD.num_doc_visitante
                  AND hito_estado = OLD.hito_estado AND hito_municipio = OLD.hito_municipio
                  AND hito_parroquia = OLD.hito_parroquia AND hito_nombre = OLD.hito_nombre)
       AND NOT EXISTS (SELECT 1 FROM registra_fecha_hora
                        WHERE tipo_doc_visitante = OLD.tipo_doc_visitante AND num_doc_visitante = OLD.num_doc_visitante
                          AND hito_estado = OLD.hito_estado AND hito_municipio = OLD.hito_municipio
                          AND hito_parroquia = OLD.hito_parroquia AND hito_nombre = OLD.hito_nombre
                          AND fecha_hora <> OLD.fecha_hora) THEN
        RAISE EXCEPTION 'RR-09: el paso por el hito % debe conservar al menos una fecha y hora', OLD.hito_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_registra_fecha_hora_borrar BEFORE DELETE ON registra_fecha_hora
    FOR EACH ROW EXECUTE FUNCTION fn_t_registra_fecha_hora_borrar();

-- RR-07: el hito se registra con su primera categoría.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_registrar_hito(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR, p_nombre VARCHAR,
                                              p_latitud NUMERIC, p_longitud NUMERIC, p_elevacion NUMERIC,
                                              p_estado_operativo VARCHAR, p_libre_acceso BOOLEAN, p_categoria VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre, latitud, longitud,
                      elevacion, estado_operativo, libre_acceso)
    VALUES (p_estado, p_municipio, p_parroquia, p_nombre, p_latitud, p_longitud,
            p_elevacion, p_estado_operativo, p_libre_acceso);
    INSERT INTO clasificado_en (hito_estado, hito_municipio, hito_parroquia, hito_nombre, nombre_categoria)
    VALUES (p_estado, p_municipio, p_parroquia, p_nombre, p_categoria);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_registrar_hito falló: %', SQLERRM;
        RAISE;
END $$;

-- RR-08: el evento se registra con el primer hito donde se programa.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_registrar_evento(p_evento VARCHAR, p_fecha_inicio DATE, p_fecha_fin DATE,
                                                p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR, p_hito VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO evento (nombre, fecha_inicio, fecha_fin) VALUES (p_evento, p_fecha_inicio, p_fecha_fin);
    INSERT INTO programa (hito_estado, hito_municipio, hito_parroquia, hito_nombre, nombre_evento)
    VALUES (p_estado, p_municipio, p_parroquia, p_hito, p_evento);
END $$;

-- RR-09: registra el paso de un visitante por un hito con su fecha y hora.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_registrar_paso(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_estado VARCHAR, p_municipio VARCHAR,
                                              p_parroquia VARCHAR, p_hito VARCHAR, p_fecha_hora TIMESTAMP)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM registra
                    WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc
                      AND hito_estado = p_estado AND hito_municipio = p_municipio
                      AND hito_parroquia = p_parroquia AND hito_nombre = p_hito) THEN
        INSERT INTO registra (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_parroquia, p_hito);
    END IF;
    INSERT INTO registra_fecha_hora (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio,
                                     hito_parroquia, hito_nombre, fecha_hora)
    VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_parroquia, p_hito, p_fecha_hora);
END $$;

-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_modificar_paso(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_estado VARCHAR, p_municipio VARCHAR,
                                              p_parroquia VARCHAR, p_hito VARCHAR, p_fecha_vieja TIMESTAMP, p_fecha_nueva TIMESTAMP)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE registra_fecha_hora SET fecha_hora = p_fecha_nueva
     WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc
       AND hito_estado = p_estado AND hito_municipio = p_municipio
       AND hito_parroquia = p_parroquia AND hito_nombre = p_hito AND fecha_hora = p_fecha_vieja;
END $$;

-- RR-09: si el paso no tiene otras fechas, se borra el paso completo.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_eliminar_paso(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_estado VARCHAR, p_municipio VARCHAR,
                                             p_parroquia VARCHAR, p_hito VARCHAR, p_fecha_hora TIMESTAMP)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fechas INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_fechas FROM registra_fecha_hora
     WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc
       AND hito_estado = p_estado AND hito_municipio = p_municipio
       AND hito_parroquia = p_parroquia AND hito_nombre = p_hito AND fecha_hora <> p_fecha_hora;
    IF v_fechas = 0 THEN
        DELETE FROM registra
         WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc
           AND hito_estado = p_estado AND hito_municipio = p_municipio
           AND hito_parroquia = p_parroquia AND hito_nombre = p_hito;
    ELSE
        DELETE FROM registra_fecha_hora
         WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc
           AND hito_estado = p_estado AND hito_municipio = p_municipio
           AND hito_parroquia = p_parroquia AND hito_nombre = p_hito AND fecha_hora = p_fecha_hora;
    END IF;
END $$;

-- =============================================================================
-- 3. RED DE MOVILIDAD · Autor: Carlota
-- =============================================================================
-- RR-12: toda vía permite al menos una modalidad.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_permite_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM via
                WHERE nombre_estado = OLD.via_estado AND nombre_municipio = OLD.via_municipio AND nombre = OLD.via_nombre)
       AND NOT EXISTS (SELECT 1 FROM permite
                        WHERE via_estado = OLD.via_estado AND via_municipio = OLD.via_municipio
                          AND via_nombre = OLD.via_nombre AND nombre_modalidad <> OLD.nombre_modalidad) THEN
        RAISE EXCEPTION 'RR-12: la vía % debe permitir al menos una modalidad', OLD.via_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_permite_borrar BEFORE DELETE ON permite
    FOR EACH ROW EXECUTE FUNCTION fn_t_permite_borrar();

-- RR-13: toda parada es adyacente a al menos una vía.
-- RR-14: una parada activa conserva al menos una vía adyacente habilitada.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_adyacente_a_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM parada WHERE codigo_terminal = OLD.codigo_terminal) THEN
        IF NOT EXISTS (SELECT 1 FROM adyacente_a
                        WHERE codigo_terminal = OLD.codigo_terminal
                          AND NOT (via_estado = OLD.via_estado AND via_municipio = OLD.via_municipio
                                   AND via_nombre = OLD.via_nombre)) THEN
            RAISE EXCEPTION 'RR-13: la parada % debe ser adyacente a al menos una vía', OLD.codigo_terminal;
        END IF;
        IF EXISTS (SELECT 1 FROM parada WHERE codigo_terminal = OLD.codigo_terminal AND estado_operativo = 'activa')
           AND NOT EXISTS (SELECT 1 FROM adyacente_a a
                             JOIN via v ON v.nombre_estado = a.via_estado AND v.nombre_municipio = a.via_municipio
                                       AND v.nombre = a.via_nombre
                            WHERE a.codigo_terminal = OLD.codigo_terminal
                              AND v.estado_habilitacion = 'habilitada'
                              AND NOT (a.via_estado = OLD.via_estado AND a.via_municipio = OLD.via_municipio
                                       AND a.via_nombre = OLD.via_nombre)) THEN
            RAISE EXCEPTION 'RR-14: la parada activa % debe conservar una vía adyacente habilitada', OLD.codigo_terminal;
        END IF;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_adyacente_a_borrar BEFORE DELETE ON adyacente_a
    FOR EACH ROW EXECUTE FUNCTION fn_t_adyacente_a_borrar();

-- RR-15: una parada no es transbordo de una ruta si la vía que comparte con esa
-- ruta tiene cierre total. Se revisa al agregar la adyacencia.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_adyacente_a_insertar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM via v
                 JOIN transcurrido t ON t.via_estado = v.nombre_estado AND t.via_municipio = v.nombre_municipio
                                    AND t.via_nombre = v.nombre
                 JOIN incluye_parada ip ON ip.ruta_estado = t.ruta_estado AND ip.ruta_municipio = t.ruta_municipio
                                       AND ip.ruta_nombre = t.ruta_nombre
                WHERE v.nombre_estado = NEW.via_estado AND v.nombre_municipio = NEW.via_municipio
                  AND v.nombre = NEW.via_nombre AND ip.codigo_terminal = NEW.codigo_terminal
                  AND v.estado_habilitacion = 'cierre total por mantenimiento') THEN
        RAISE EXCEPTION 'RR-15: la parada % es transbordo de una ruta que recorre la vía cerrada %',
            NEW.codigo_terminal, NEW.via_nombre;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_adyacente_a_insertar BEFORE INSERT OR UPDATE ON adyacente_a
    FOR EACH ROW EXECUTE FUNCTION fn_t_adyacente_a_insertar();

-- RR-14: una parada solo puede quedar activa si tiene una vía adyacente habilitada.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_parada_modificar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.estado_operativo = 'activa'
       AND NOT EXISTS (SELECT 1 FROM adyacente_a a
                         JOIN via v ON v.nombre_estado = a.via_estado AND v.nombre_municipio = a.via_municipio
                                   AND v.nombre = a.via_nombre
                        WHERE a.codigo_terminal = OLD.codigo_terminal AND v.estado_habilitacion = 'habilitada') THEN
        RAISE EXCEPTION 'RR-14: la parada % no puede estar activa sin una vía adyacente habilitada', NEW.codigo_terminal;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_parada_modificar BEFORE UPDATE ON parada
    FOR EACH ROW EXECUTE FUNCTION fn_t_parada_modificar();

-- RR-14 y RR-15 al cerrar una vía: no puede dejar una parada activa sin vía
-- habilitada ni cerrar la vía que una ruta comparte con una de sus paradas.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_via_modificar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.estado_habilitacion <> 'habilitada' AND OLD.estado_habilitacion = 'habilitada' THEN
        IF EXISTS (SELECT 1 FROM adyacente_a a
                     JOIN parada p ON p.codigo_terminal = a.codigo_terminal
                    WHERE a.via_estado = OLD.nombre_estado AND a.via_municipio = OLD.nombre_municipio
                      AND a.via_nombre = OLD.nombre AND p.estado_operativo = 'activa'
                      AND NOT EXISTS (SELECT 1 FROM adyacente_a b
                                        JOIN via w ON w.nombre_estado = b.via_estado AND w.nombre_municipio = b.via_municipio
                                                  AND w.nombre = b.via_nombre
                                       WHERE b.codigo_terminal = a.codigo_terminal AND w.estado_habilitacion = 'habilitada'
                                         AND NOT (w.nombre_estado = OLD.nombre_estado AND w.nombre_municipio = OLD.nombre_municipio
                                                  AND w.nombre = OLD.nombre))) THEN
            RAISE EXCEPTION 'RR-14: cerrar la vía % deja una parada activa sin vía habilitada', OLD.nombre;
        END IF;
        IF EXISTS (SELECT 1 FROM adyacente_a a
                     JOIN incluye_parada ip ON ip.codigo_terminal = a.codigo_terminal
                     JOIN transcurrido t ON t.ruta_estado = ip.ruta_estado AND t.ruta_municipio = ip.ruta_municipio
                                        AND t.ruta_nombre = ip.ruta_nombre AND t.via_estado = a.via_estado
                                        AND t.via_municipio = a.via_municipio AND t.via_nombre = a.via_nombre
                    WHERE a.via_estado = OLD.nombre_estado AND a.via_municipio = OLD.nombre_municipio
                      AND a.via_nombre = OLD.nombre) THEN
            RAISE EXCEPTION 'RR-15: la vía % es la vía compartida de una parada de transbordo; no se puede cerrar', OLD.nombre;
        END IF;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_via_modificar BEFORE UPDATE ON via
    FOR EACH ROW EXECUTE FUNCTION fn_t_via_modificar();

-- RR-12: la vía se registra con su primera modalidad.
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_registrar_via(p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR, p_tipo VARCHAR,
                                             p_terreno VARCHAR, p_habilitacion VARCHAR, p_modalidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO via (nombre_estado, nombre_municipio, nombre, tipo_via, condicion_terreno, estado_habilitacion)
    VALUES (p_estado, p_municipio, p_nombre, p_tipo, p_terreno, p_habilitacion);
    INSERT INTO permite (via_estado, via_municipio, via_nombre, nombre_modalidad)
    VALUES (p_estado, p_municipio, p_nombre, p_modalidad);
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_modificar_via(p_estado_viejo VARCHAR, p_municipio_viejo VARCHAR, p_nombre_viejo VARCHAR,
                                             p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR,
                                             p_tipo VARCHAR, p_terreno VARCHAR, p_habilitacion VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE via SET nombre_estado = p_estado, nombre_municipio = p_municipio, nombre = p_nombre,
                   tipo_via = p_tipo, condicion_terreno = p_terreno, estado_habilitacion = p_habilitacion
     WHERE nombre_estado = p_estado_viejo AND nombre_municipio = p_municipio_viejo AND nombre = p_nombre_viejo;
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_eliminar_via(p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM via WHERE nombre_estado = p_estado AND nombre_municipio = p_municipio AND nombre = p_nombre;
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_agregar_modalidad_via(p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR, p_modalidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO permite (via_estado, via_municipio, via_nombre, nombre_modalidad)
    VALUES (p_estado, p_municipio, p_nombre, p_modalidad);
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_quitar_modalidad_via(p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR, p_modalidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM permite WHERE via_estado = p_estado AND via_municipio = p_municipio
                          AND via_nombre = p_nombre AND nombre_modalidad = p_modalidad;
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_agregar_tridimensionalidad(p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR, p_valor VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO via_tridimensionalidad (via_estado, via_municipio, via_nombre, tridimensionalidad)
    VALUES (p_estado, p_municipio, p_nombre, p_valor);
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_quitar_tridimensionalidad(p_estado VARCHAR, p_municipio VARCHAR, p_nombre VARCHAR, p_valor VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM via_tridimensionalidad WHERE via_estado = p_estado AND via_municipio = p_municipio
                                         AND via_nombre = p_nombre AND tridimensionalidad = p_valor;
END $$;

-- RR-13 y RR-14: la parada se registra con su primera vía adyacente; si queda
-- activa, esa vía debe estar habilitada.
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_registrar_parada(p_codigo VARCHAR, p_nombre VARCHAR, p_tarifa NUMERIC, p_discapacidad BOOLEAN,
                                                p_latitud NUMERIC, p_longitud NUMERIC, p_elevacion NUMERIC,
                                                p_apertura TIME, p_cierre TIME, p_estado_operativo VARCHAR,
                                                p_modalidad VARCHAR, p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_habilitacion via.estado_habilitacion%TYPE;
BEGIN
    INSERT INTO parada (codigo_terminal, nombre, tarifa_basica, adecuacion_discapacidad, latitud, longitud, elevacion,
                        hora_apertura, hora_cierre, estado_operativo, nombre_modalidad)
    VALUES (p_codigo, p_nombre, p_tarifa, p_discapacidad, p_latitud, p_longitud, p_elevacion,
            p_apertura, p_cierre, p_estado_operativo, p_modalidad);
    INSERT INTO adyacente_a (codigo_terminal, via_estado, via_municipio, via_nombre)
    VALUES (p_codigo, p_via_estado, p_via_municipio, p_via_nombre);
    SELECT estado_habilitacion INTO v_habilitacion FROM via
     WHERE nombre_estado = p_via_estado AND nombre_municipio = p_via_municipio AND nombre = p_via_nombre;
    IF p_estado_operativo = 'activa' AND v_habilitacion <> 'habilitada' THEN
        RAISE EXCEPTION 'RR-14: la parada activa % necesita una vía adyacente habilitada', p_codigo;
    END IF;
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_agregar_via_parada(p_codigo VARCHAR, p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO adyacente_a (codigo_terminal, via_estado, via_municipio, via_nombre)
    VALUES (p_codigo, p_via_estado, p_via_municipio, p_via_nombre);
END $$;

-- =============================================================================
-- 4. RUTAS · Autor: Carlota
-- =============================================================================
-- RR-17: una ruta es fija o dinámica, no ambas, y no puede quedar sin tipo.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_fija_insertar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM dinamica WHERE ruta_estado = NEW.ruta_estado
                  AND ruta_municipio = NEW.ruta_municipio AND ruta_nombre = NEW.ruta_nombre) THEN
        RAISE EXCEPTION 'RR-17: la ruta % ya es dinámica; no puede ser también fija', NEW.ruta_nombre;
    END IF;
    IF TG_OP = 'UPDATE'   -- excepción: TG_OP porque la función atiende INSERT y UPDATE
       AND (OLD.ruta_estado <> NEW.ruta_estado OR OLD.ruta_municipio <> NEW.ruta_municipio OR OLD.ruta_nombre <> NEW.ruta_nombre)
       AND NOT fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre) THEN
        RAISE EXCEPTION 'RR-17: la ruta % no puede quedar sin tipo (fija o dinámica)', OLD.ruta_nombre;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_fija_insertar BEFORE INSERT OR UPDATE ON fija
    FOR EACH ROW EXECUTE FUNCTION fn_t_fija_insertar();

-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_dinamica_insertar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM fija WHERE ruta_estado = NEW.ruta_estado
                  AND ruta_municipio = NEW.ruta_municipio AND ruta_nombre = NEW.ruta_nombre) THEN
        RAISE EXCEPTION 'RR-17: la ruta % ya es fija; no puede ser también dinámica', NEW.ruta_nombre;
    END IF;
    IF TG_OP = 'UPDATE'   -- excepción: TG_OP porque la función atiende INSERT y UPDATE
       AND (OLD.ruta_estado <> NEW.ruta_estado OR OLD.ruta_municipio <> NEW.ruta_municipio OR OLD.ruta_nombre <> NEW.ruta_nombre)
       AND NOT fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre) THEN
        RAISE EXCEPTION 'RR-17: la ruta % no puede quedar sin tipo (fija o dinámica)', OLD.ruta_nombre;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_dinamica_insertar BEFORE INSERT OR UPDATE ON dinamica
    FOR EACH ROW EXECUTE FUNCTION fn_t_dinamica_insertar();

-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_subtipo_ruta_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM ruta WHERE nombre_estado = OLD.ruta_estado
                  AND nombre_municipio = OLD.ruta_municipio AND nombre = OLD.ruta_nombre) THEN
        RAISE EXCEPTION 'RR-17: la ruta % no puede quedar sin tipo (fija o dinámica)', OLD.ruta_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_fija_borrar BEFORE DELETE ON fija
    FOR EACH ROW EXECUTE FUNCTION fn_t_subtipo_ruta_borrar();
CREATE TRIGGER trg_dinamica_borrar BEFORE DELETE ON dinamica
    FOR EACH ROW EXECUTE FUNCTION fn_t_subtipo_ruta_borrar();

-- RR-21: hitos y paradas de una ruta forman la secuencia 1..n sin huecos; cada
-- elemento nuevo toma el orden siguiente. Devuelve cuántos elementos tiene la ruta.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_elementos_ruta(p_estado VARCHAR, p_municipio VARCHAR, p_ruta VARCHAR)
RETURNS INTEGER LANGUAGE plpgsql AS $$
DECLARE
    v_hitos   INTEGER;
    v_paradas INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_hitos FROM incluye_hito
     WHERE ruta_estado = p_estado AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta;
    SELECT COUNT(*) INTO v_paradas FROM incluye_parada
     WHERE ruta_estado = p_estado AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta;
    RETURN v_hitos + v_paradas;
END $$;

-- RR-21 y RR-23 al agregar o modificar un hito: el de orden 1 está en el estado
-- y municipio de la ruta. RR-23 no es un CHECK porque impediría cambiar el nombre
-- de un territorio.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_incluye_hito_insertar() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_total INTEGER;
BEGIN
    IF TG_OP = 'INSERT' THEN   -- excepción: TG_OP porque la función atiende INSERT y UPDATE
        v_total := fn_elementos_ruta(NEW.ruta_estado, NEW.ruta_municipio, NEW.ruta_nombre);
        IF NEW.orden <> v_total + 1 THEN
            RAISE EXCEPTION 'RR-21: el siguiente orden de la ruta % es %', NEW.ruta_nombre, v_total + 1;
        END IF;
    ELSE
        IF OLD.orden <> NEW.orden THEN
            RAISE EXCEPTION 'RR-21: no se puede cambiar el orden de un elemento de la ruta %', NEW.ruta_nombre;
        END IF;
        IF (OLD.ruta_estado <> NEW.ruta_estado OR OLD.ruta_municipio <> NEW.ruta_municipio OR OLD.ruta_nombre <> NEW.ruta_nombre)
           AND NOT fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre) THEN
            RAISE EXCEPTION 'RR-21: no se puede mover un hito de la ruta % a otra ruta', OLD.ruta_nombre;
        END IF;
        IF (OLD.hito_estado <> NEW.hito_estado OR OLD.hito_municipio <> NEW.hito_municipio
            OR OLD.hito_parroquia <> NEW.hito_parroquia OR OLD.hito_nombre <> NEW.hito_nombre)
           AND NOT fn_hito_renombrado(OLD.hito_estado, OLD.hito_municipio, OLD.hito_parroquia, OLD.hito_nombre)
           AND EXISTS (SELECT 1 FROM incluye i
                         JOIN experiencia e ON e.titulo = i.exp_titulo AND e.fecha_activacion = i.exp_fecha_activacion
                        WHERE e.ruta_estado = OLD.ruta_estado AND e.ruta_municipio = OLD.ruta_municipio
                          AND e.ruta_nombre = OLD.ruta_nombre
                          AND i.hito_estado = OLD.hito_estado AND i.hito_municipio = OLD.hito_municipio
                          AND i.hito_parroquia = OLD.hito_parroquia AND i.hito_nombre = OLD.hito_nombre) THEN
            RAISE EXCEPTION 'RR-33: una experiencia de la ruta % incluye el hito %', OLD.ruta_nombre, OLD.hito_nombre;
        END IF;
    END IF;
    IF NEW.orden = 1
       AND NOT (TG_OP = 'UPDATE' AND (fn_hito_renombrado(OLD.hito_estado, OLD.hito_municipio, OLD.hito_parroquia, OLD.hito_nombre)
                                      OR fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre)))
       AND (NEW.hito_estado <> NEW.ruta_estado OR NEW.hito_municipio <> NEW.ruta_municipio) THEN
        RAISE EXCEPTION 'RR-23: el primer hito de la ruta % debe estar en el municipio de la ruta', NEW.ruta_nombre;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_incluye_hito_insertar BEFORE INSERT OR UPDATE ON incluye_hito
    FOR EACH ROW EXECUTE FUNCTION fn_t_incluye_hito_insertar();

-- RR-21 y RR-15 al agregar o modificar una parada en la ruta.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_incluye_parada_insertar() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_total INTEGER;
BEGIN
    IF TG_OP = 'INSERT' THEN   -- excepción: TG_OP porque la función atiende INSERT y UPDATE
        v_total := fn_elementos_ruta(NEW.ruta_estado, NEW.ruta_municipio, NEW.ruta_nombre);
        IF NEW.orden <> v_total + 1 THEN
            RAISE EXCEPTION 'RR-21: el siguiente orden de la ruta % es %', NEW.ruta_nombre, v_total + 1;
        END IF;
    ELSE
        IF OLD.orden <> NEW.orden THEN
            RAISE EXCEPTION 'RR-21: no se puede cambiar el orden de un elemento de la ruta %', NEW.ruta_nombre;
        END IF;
        IF (OLD.ruta_estado <> NEW.ruta_estado OR OLD.ruta_municipio <> NEW.ruta_municipio OR OLD.ruta_nombre <> NEW.ruta_nombre)
           AND NOT fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre) THEN
            RAISE EXCEPTION 'RR-21: no se puede mover una parada de la ruta % a otra ruta', OLD.ruta_nombre;
        END IF;
    END IF;
    IF EXISTS (SELECT 1 FROM adyacente_a a
                 JOIN transcurrido t ON t.via_estado = a.via_estado AND t.via_municipio = a.via_municipio
                                    AND t.via_nombre = a.via_nombre
                 JOIN via v ON v.nombre_estado = a.via_estado AND v.nombre_municipio = a.via_municipio
                           AND v.nombre = a.via_nombre
                WHERE a.codigo_terminal = NEW.codigo_terminal AND t.ruta_estado = NEW.ruta_estado
                  AND t.ruta_municipio = NEW.ruta_municipio AND t.ruta_nombre = NEW.ruta_nombre
                  AND v.estado_habilitacion = 'cierre total por mantenimiento') THEN
        RAISE EXCEPTION 'RR-15: la parada % comparte con la ruta % una vía con cierre total',
            NEW.codigo_terminal, NEW.ruta_nombre;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_incluye_parada_insertar BEFORE INSERT OR UPDATE ON incluye_parada
    FOR EACH ROW EXECUTE FUNCTION fn_t_incluye_parada_insertar();

-- RR-18, RR-21, RR-22 y RR-33 al quitar un hito: solo se quita el último
-- elemento, la ruta conserva dos elementos y un hito, y no se quita un hito que
-- incluye una experiencia de esa ruta.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_incluye_hito_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_total INTEGER;
BEGIN
    IF EXISTS (SELECT 1 FROM ruta WHERE nombre_estado = OLD.ruta_estado
                  AND nombre_municipio = OLD.ruta_municipio AND nombre = OLD.ruta_nombre) THEN
        v_total := fn_elementos_ruta(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre);
        IF OLD.orden <> v_total THEN
            RAISE EXCEPTION 'RR-21: solo se puede quitar el último elemento de la ruta % (orden %)', OLD.ruta_nombre, v_total;
        END IF;
        IF v_total <= 2 THEN
            RAISE EXCEPTION 'RR-22: la ruta % debe conservar al menos dos elementos', OLD.ruta_nombre;
        END IF;
        IF NOT EXISTS (SELECT 1 FROM incluye_hito
                        WHERE ruta_estado = OLD.ruta_estado AND ruta_municipio = OLD.ruta_municipio
                          AND ruta_nombre = OLD.ruta_nombre AND orden <> OLD.orden) THEN
            RAISE EXCEPTION 'RR-18: la ruta % debe conservar al menos un hito', OLD.ruta_nombre;
        END IF;
        IF EXISTS (SELECT 1 FROM incluye i
                     JOIN experiencia e ON e.titulo = i.exp_titulo AND e.fecha_activacion = i.exp_fecha_activacion
                    WHERE e.ruta_estado = OLD.ruta_estado AND e.ruta_municipio = OLD.ruta_municipio
                      AND e.ruta_nombre = OLD.ruta_nombre
                      AND i.hito_estado = OLD.hito_estado AND i.hito_municipio = OLD.hito_municipio
                      AND i.hito_parroquia = OLD.hito_parroquia AND i.hito_nombre = OLD.hito_nombre) THEN
            RAISE EXCEPTION 'RR-33: una experiencia de la ruta % incluye el hito %', OLD.ruta_nombre, OLD.hito_nombre;
        END IF;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_incluye_hito_borrar BEFORE DELETE ON incluye_hito
    FOR EACH ROW EXECUTE FUNCTION fn_t_incluye_hito_borrar();

-- RR-21 y RR-22 al quitar una parada.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_incluye_parada_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_total INTEGER;
BEGIN
    IF EXISTS (SELECT 1 FROM ruta WHERE nombre_estado = OLD.ruta_estado
                  AND nombre_municipio = OLD.ruta_municipio AND nombre = OLD.ruta_nombre) THEN
        v_total := fn_elementos_ruta(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre);
        IF OLD.orden <> v_total THEN
            RAISE EXCEPTION 'RR-21: solo se puede quitar el último elemento de la ruta % (orden %)', OLD.ruta_nombre, v_total;
        END IF;
        IF v_total <= 2 THEN
            RAISE EXCEPTION 'RR-22: la ruta % debe conservar al menos dos elementos', OLD.ruta_nombre;
        END IF;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_incluye_parada_borrar BEFORE DELETE ON incluye_parada
    FOR EACH ROW EXECUTE FUNCTION fn_t_incluye_parada_borrar();

-- RR-15 al agregar una vía a la ruta: si la vía está cerrada, ninguna parada de
-- la ruta puede ser adyacente a ella.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_transcurrido_insertar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM via v
                 JOIN adyacente_a a ON a.via_estado = v.nombre_estado AND a.via_municipio = v.nombre_municipio
                                   AND a.via_nombre = v.nombre
                 JOIN incluye_parada ip ON ip.codigo_terminal = a.codigo_terminal
                WHERE v.nombre_estado = NEW.via_estado AND v.nombre_municipio = NEW.via_municipio
                  AND v.nombre = NEW.via_nombre AND v.estado_habilitacion = 'cierre total por mantenimiento'
                  AND ip.ruta_estado = NEW.ruta_estado AND ip.ruta_municipio = NEW.ruta_municipio
                  AND ip.ruta_nombre = NEW.ruta_nombre) THEN
        RAISE EXCEPTION 'RR-15: la vía % está cerrada y es adyacente a una parada de la ruta %', NEW.via_nombre, NEW.ruta_nombre;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_transcurrido_insertar BEFORE INSERT OR UPDATE ON transcurrido
    FOR EACH ROW EXECUTE FUNCTION fn_t_transcurrido_insertar();

-- RR-19: toda ruta transcurre por al menos una vía.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_transcurrido_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM ruta WHERE nombre_estado = OLD.ruta_estado
                  AND nombre_municipio = OLD.ruta_municipio AND nombre = OLD.ruta_nombre)
       AND NOT EXISTS (SELECT 1 FROM transcurrido
                        WHERE ruta_estado = OLD.ruta_estado AND ruta_municipio = OLD.ruta_municipio
                          AND ruta_nombre = OLD.ruta_nombre
                          AND NOT (via_estado = OLD.via_estado AND via_municipio = OLD.via_municipio
                                   AND via_nombre = OLD.via_nombre)) THEN
        RAISE EXCEPTION 'RR-19: la ruta % debe transcurrir por al menos una vía', OLD.ruta_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_transcurrido_borrar BEFORE DELETE ON transcurrido
    FOR EACH ROW EXECUTE FUNCTION fn_t_transcurrido_borrar();

-- RR-20: toda ruta dinámica tiene al menos una modalidad preferida.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_prefiere_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM dinamica WHERE ruta_estado = OLD.ruta_estado
                  AND ruta_municipio = OLD.ruta_municipio AND ruta_nombre = OLD.ruta_nombre)
       AND NOT EXISTS (SELECT 1 FROM prefiere
                        WHERE ruta_estado = OLD.ruta_estado AND ruta_municipio = OLD.ruta_municipio
                          AND ruta_nombre = OLD.ruta_nombre AND nombre_modalidad <> OLD.nombre_modalidad) THEN
        RAISE EXCEPTION 'RR-20: la ruta dinámica % debe conservar al menos una modalidad preferida', OLD.ruta_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_prefiere_borrar BEFORE DELETE ON prefiere
    FOR EACH ROW EXECUTE FUNCTION fn_t_prefiere_borrar();

-- RR-24: todo recorrido realizado tiene al menos una fecha y hora.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_realiza_fecha_hora_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM realiza
                WHERE tipo_doc_visitante = OLD.tipo_doc_visitante AND num_doc_visitante = OLD.num_doc_visitante
                  AND ruta_estado = OLD.ruta_estado AND ruta_municipio = OLD.ruta_municipio
                  AND ruta_nombre = OLD.ruta_nombre)
       AND NOT EXISTS (SELECT 1 FROM realiza_fecha_hora
                        WHERE tipo_doc_visitante = OLD.tipo_doc_visitante AND num_doc_visitante = OLD.num_doc_visitante
                          AND ruta_estado = OLD.ruta_estado AND ruta_municipio = OLD.ruta_municipio
                          AND ruta_nombre = OLD.ruta_nombre AND fecha_hora <> OLD.fecha_hora) THEN
        RAISE EXCEPTION 'RR-24: el recorrido de la ruta % debe conservar al menos una fecha y hora', OLD.ruta_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_realiza_fecha_hora_borrar BEFORE DELETE ON realiza_fecha_hora
    FOR EACH ROW EXECUTE FUNCTION fn_t_realiza_fecha_hora_borrar();

-- RR-50: toda ruta pertenece a al menos una categoría.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_t_categoriza_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM ruta WHERE nombre_estado = OLD.ruta_estado
                  AND nombre_municipio = OLD.ruta_municipio AND nombre = OLD.ruta_nombre)
       AND NOT EXISTS (SELECT 1 FROM categoriza
                        WHERE ruta_estado = OLD.ruta_estado AND ruta_municipio = OLD.ruta_municipio
                          AND ruta_nombre = OLD.ruta_nombre AND nombre_categoria <> OLD.nombre_categoria) THEN
        RAISE EXCEPTION 'RR-50: la ruta % debe conservar al menos una categoría', OLD.ruta_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_categoriza_borrar BEFORE DELETE ON categoriza
    FOR EACH ROW EXECUTE FUNCTION fn_t_categoriza_borrar();

-- Parte común de las rutas fija y dinámica: la ruta, sus dos primeros hitos
-- (RR-18, RR-22), su primera vía (RR-19) y su primera categoría (RR-50). El
-- origen de la ruta es el estado y municipio del primer hito (RR-23).
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_insertar_ruta(p_nombre VARCHAR, p_duracion SMALLINT, p_horario TIME, p_dificultad VARCHAR,
                                             p_h1_estado VARCHAR, p_h1_municipio VARCHAR, p_h1_parroquia VARCHAR, p_h1_nombre VARCHAR,
                                             p_h2_estado VARCHAR, p_h2_municipio VARCHAR, p_h2_parroquia VARCHAR, p_h2_nombre VARCHAR,
                                             p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR,
                                             p_categoria VARCHAR)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO ruta (nombre_estado, nombre_municipio, nombre, duracion_estimada, mejor_horario_inicio, nivel_dificultad)
    VALUES (p_h1_estado, p_h1_municipio, p_nombre, p_duracion, p_horario, p_dificultad);
    INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden)
    VALUES (p_h1_estado, p_h1_municipio, p_nombre, p_h1_estado, p_h1_municipio, p_h1_parroquia, p_h1_nombre, 1);
    INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden)
    VALUES (p_h1_estado, p_h1_municipio, p_nombre, p_h2_estado, p_h2_municipio, p_h2_parroquia, p_h2_nombre, 2);
    INSERT INTO transcurrido (ruta_estado, ruta_municipio, ruta_nombre, via_estado, via_municipio, via_nombre)
    VALUES (p_h1_estado, p_h1_municipio, p_nombre, p_via_estado, p_via_municipio, p_via_nombre);
    INSERT INTO categoriza (ruta_estado, ruta_municipio, ruta_nombre, nombre_categoria)
    VALUES (p_h1_estado, p_h1_municipio, p_nombre, p_categoria);
END $$;

-- RR-17 a RR-22 y RR-50: ruta fija (curada por una institución).
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_crear_ruta_fija(p_nombre VARCHAR, p_duracion SMALLINT, p_horario TIME, p_dificultad VARCHAR,
                                               p_h1_estado VARCHAR, p_h1_municipio VARCHAR, p_h1_parroquia VARCHAR, p_h1_nombre VARCHAR,
                                               p_h2_estado VARCHAR, p_h2_municipio VARCHAR, p_h2_parroquia VARCHAR, p_h2_nombre VARCHAR,
                                               p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR,
                                               p_categoria VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_insertar_ruta(p_nombre, p_duracion, p_horario, p_dificultad,
                          p_h1_estado, p_h1_municipio, p_h1_parroquia, p_h1_nombre,
                          p_h2_estado, p_h2_municipio, p_h2_parroquia, p_h2_nombre,
                          p_via_estado, p_via_municipio, p_via_nombre, p_categoria);
    INSERT INTO fija (ruta_estado, ruta_municipio, ruta_nombre) VALUES (p_h1_estado, p_h1_municipio, p_nombre);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_crear_ruta_fija falló: %', SQLERRM;
        RAISE;
END $$;

-- RR-17 a RR-22 y RR-50: ruta dinámica armada por un visitante, con su primera
-- modalidad preferida.
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_crear_ruta_dinamica(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                   p_nombre VARCHAR, p_duracion SMALLINT, p_horario TIME, p_dificultad VARCHAR,
                                                   p_h1_estado VARCHAR, p_h1_municipio VARCHAR, p_h1_parroquia VARCHAR, p_h1_nombre VARCHAR,
                                                   p_h2_estado VARCHAR, p_h2_municipio VARCHAR, p_h2_parroquia VARCHAR, p_h2_nombre VARCHAR,
                                                   p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR,
                                                   p_categoria VARCHAR, p_modalidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_insertar_ruta(p_nombre, p_duracion, p_horario, p_dificultad,
                          p_h1_estado, p_h1_municipio, p_h1_parroquia, p_h1_nombre,
                          p_h2_estado, p_h2_municipio, p_h2_parroquia, p_h2_nombre,
                          p_via_estado, p_via_municipio, p_via_nombre, p_categoria);
    INSERT INTO dinamica (ruta_estado, ruta_municipio, ruta_nombre, tipo_doc_autor, num_doc_autor)
    VALUES (p_h1_estado, p_h1_municipio, p_nombre, p_tipo_doc, p_num_doc);
    INSERT INTO prefiere (ruta_estado, ruta_municipio, ruta_nombre, nombre_modalidad)
    VALUES (p_h1_estado, p_h1_municipio, p_nombre, p_modalidad);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_crear_ruta_dinamica falló: %', SQLERRM;
        RAISE;
END $$;

-- Revisa que la ruta sea una ruta dinámica del visitante que la modifica.
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_exigir_autor_ruta(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                 p_estado VARCHAR, p_municipio VARCHAR, p_ruta VARCHAR)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dinamica
                    WHERE ruta_estado = p_estado AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta
                      AND tipo_doc_autor = p_tipo_doc AND num_doc_autor = p_num_doc) THEN
        RAISE EXCEPTION 'Solo el autor de la ruta dinámica % puede modificarla', p_ruta;
    END IF;
END $$;

-- RR-21: agrega un hito al final de la ruta dinámica.
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_agregar_hito_ruta(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                 p_estado VARCHAR, p_municipio VARCHAR, p_ruta VARCHAR,
                                                 p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                 p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_autor_ruta(p_tipo_doc, p_num_doc, p_estado, p_municipio, p_ruta);
    INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden)
    VALUES (p_estado, p_municipio, p_ruta, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre,
            fn_elementos_ruta(p_estado, p_municipio, p_ruta) + 1);
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_agregar_modalidad_ruta(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                      p_estado VARCHAR, p_municipio VARCHAR, p_ruta VARCHAR, p_modalidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_autor_ruta(p_tipo_doc, p_num_doc, p_estado, p_municipio, p_ruta);
    INSERT INTO prefiere (ruta_estado, ruta_municipio, ruta_nombre, nombre_modalidad)
    VALUES (p_estado, p_municipio, p_ruta, p_modalidad);
END $$;

-- RR-21 y RR-15: agrega una parada al final de una ruta (uso administrativo).
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_agregar_parada_ruta(p_estado VARCHAR, p_municipio VARCHAR, p_ruta VARCHAR, p_codigo VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden)
    VALUES (p_estado, p_municipio, p_ruta, p_codigo, fn_elementos_ruta(p_estado, p_municipio, p_ruta) + 1);
END $$;

-- RR-24: registra que un visitante realizó una ruta, con su fecha y hora.
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_registrar_recorrido(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_estado VARCHAR,
                                                   p_municipio VARCHAR, p_ruta VARCHAR, p_fecha_hora TIMESTAMP)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM realiza
                    WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc
                      AND ruta_estado = p_estado AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta) THEN
        INSERT INTO realiza (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre)
        VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_ruta);
    END IF;
    INSERT INTO realiza_fecha_hora (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre, fecha_hora)
    VALUES (p_tipo_doc, p_num_doc, p_estado, p_municipio, p_ruta, p_fecha_hora);
END $$;

-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_modificar_recorrido(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_estado VARCHAR, p_municipio VARCHAR,
                                                   p_ruta VARCHAR, p_fecha_vieja TIMESTAMP, p_fecha_nueva TIMESTAMP)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE realiza_fecha_hora SET fecha_hora = p_fecha_nueva
     WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc AND ruta_estado = p_estado
       AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta AND fecha_hora = p_fecha_vieja;
END $$;

-- RR-24: si el recorrido no tiene otras fechas, se borra el recorrido completo.
-- Autor: Carlota
CREATE OR REPLACE PROCEDURE sp_eliminar_recorrido(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_estado VARCHAR,
                                                  p_municipio VARCHAR, p_ruta VARCHAR, p_fecha_hora TIMESTAMP)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fechas INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_fechas FROM realiza_fecha_hora
     WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc AND ruta_estado = p_estado
       AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta AND fecha_hora <> p_fecha_hora;
    IF v_fechas = 0 THEN
        DELETE FROM realiza
         WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc AND ruta_estado = p_estado
           AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta;
    ELSE
        DELETE FROM realiza_fecha_hora
         WHERE tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc AND ruta_estado = p_estado
           AND ruta_municipio = p_municipio AND ruta_nombre = p_ruta AND fecha_hora = p_fecha_hora;
    END IF;
END $$;

-- =============================================================================
-- 5. ACTORES · Autor: Luis
-- =============================================================================
-- RR-27: todo guía domina al menos un idioma.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_domina_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM guia WHERE num_registro_turistico = OLD.guia_registro AND codigo_licencia = OLD.guia_licencia)
       AND NOT EXISTS (SELECT 1 FROM domina
                        WHERE guia_registro = OLD.guia_registro AND guia_licencia = OLD.guia_licencia
                          AND nombre_idioma <> OLD.nombre_idioma) THEN
        RAISE EXCEPTION 'RR-27: el guía % debe dominar al menos un idioma', OLD.guia_registro;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_domina_borrar BEFORE DELETE ON domina
    FOR EACH ROW EXECUTE FUNCTION fn_t_domina_borrar();

-- RR-28: cada generador pertenece a un solo visitante, guía o institución.
-- RR-29: cada validador pertenece a un solo comercio o guía.
-- (El UNIQUE de cada tabla impide repetirlo dentro de la misma tabla.)
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_visitante_generador() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM guia WHERE id_generador = NEW.id_generador)
       OR EXISTS (SELECT 1 FROM institucion WHERE id_generador = NEW.id_generador) THEN
        RAISE EXCEPTION 'RR-28: el generador % ya pertenece a otro actor', NEW.id_generador;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_visitante_generador BEFORE INSERT OR UPDATE ON visitante
    FOR EACH ROW EXECUTE FUNCTION fn_t_visitante_generador();

-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_institucion_generador() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM visitante WHERE id_generador = NEW.id_generador)
       OR EXISTS (SELECT 1 FROM guia WHERE id_generador = NEW.id_generador) THEN
        RAISE EXCEPTION 'RR-28: el generador % ya pertenece a otro actor', NEW.id_generador;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_institucion_generador BEFORE INSERT OR UPDATE ON institucion
    FOR EACH ROW EXECUTE FUNCTION fn_t_institucion_generador();

-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_guia_categorias() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM visitante WHERE id_generador = NEW.id_generador)
       OR EXISTS (SELECT 1 FROM institucion WHERE id_generador = NEW.id_generador) THEN
        RAISE EXCEPTION 'RR-28: el generador % ya pertenece a otro actor', NEW.id_generador;
    END IF;
    IF EXISTS (SELECT 1 FROM comercio WHERE id_validador = NEW.id_validador) THEN
        RAISE EXCEPTION 'RR-29: el validador % ya pertenece a un comercio', NEW.id_validador;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_guia_categorias BEFORE INSERT OR UPDATE ON guia
    FOR EACH ROW EXECUTE FUNCTION fn_t_guia_categorias();

-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_comercio_validador() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM guia WHERE id_validador = NEW.id_validador) THEN
        RAISE EXCEPTION 'RR-29: el validador % ya pertenece a un guía', NEW.id_validador;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_comercio_validador BEFORE INSERT OR UPDATE ON comercio
    FOR EACH ROW EXECUTE FUNCTION fn_t_comercio_validador();

-- Siguiente clave de las categorías GENERADOR y VALIDADOR (máximo + 1).
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_nuevo_generador() RETURNS INTEGER LANGUAGE plpgsql AS $$
DECLARE
    v_id generador.id_generador%TYPE;
BEGIN
    SELECT MAX(id_generador) INTO v_id FROM generador;
    IF v_id IS NULL THEN v_id := 0; END IF;
    INSERT INTO generador (id_generador) VALUES (v_id + 1);
    RETURN v_id + 1;
END $$;

-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_nuevo_validador() RETURNS INTEGER LANGUAGE plpgsql AS $$
DECLARE
    v_id validador.id_validador%TYPE;
BEGIN
    SELECT MAX(id_validador) INTO v_id FROM validador;
    IF v_id IS NULL THEN v_id := 0; END IF;
    INSERT INTO validador (id_validador) VALUES (v_id + 1);
    RETURN v_id + 1;
END $$;

-- RR-28: el visitante se registra con su generador de alertas.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_registrar_visitante(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                   p_primer_nombre VARCHAR, p_segundo_nombre VARCHAR,
                                                   p_primer_apellido VARCHAR, p_segundo_apellido VARCHAR,
                                                   p_pais VARCHAR, p_telefono VARCHAR, p_grupo_sanguineo VARCHAR,
                                                   p_contrasena VARCHAR, p_idioma VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO visitante (tipo_documento, numero_documento, primer_nombre, segundo_nombre, primer_apellido,
                           segundo_apellido, pais_origen, telefono_emergencia, grupo_sanguineo, contrasena,
                           idioma_nativo, id_generador)
    VALUES (p_tipo_doc, p_num_doc, p_primer_nombre, p_segundo_nombre, p_primer_apellido,
            p_segundo_apellido, p_pais, p_telefono, p_grupo_sanguineo, p_contrasena,
            p_idioma, fn_nuevo_generador());
END $$;

-- RR-27, RR-28 y RR-29: el guía se registra con su primer idioma, su generador y su validador.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_registrar_guia(p_registro VARCHAR, p_licencia VARCHAR, p_acreditacion VARCHAR,
                                              p_anios SMALLINT, p_tarifa NUMERIC, p_zona VARCHAR,
                                              p_contrasena VARCHAR, p_idioma VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO guia (num_registro_turistico, codigo_licencia, acreditacion, anios_trayectoria, tarifa_horaria,
                      zona_asignada, contrasena, id_generador, id_validador)
    VALUES (p_registro, p_licencia, p_acreditacion, p_anios, p_tarifa, p_zona, p_contrasena,
            fn_nuevo_generador(), fn_nuevo_validador());
    INSERT INTO domina (guia_registro, guia_licencia, nombre_idioma) VALUES (p_registro, p_licencia, p_idioma);
END $$;

-- RR-29: el comercio se registra con su validador.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_registrar_comercio(p_rif VARCHAR, p_razon_social VARCHAR, p_categoria VARCHAR,
                                                  p_latitud NUMERIC, p_longitud NUMERIC, p_apertura TIME, p_cierre TIME,
                                                  p_contrasena VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO comercio (rif, razon_social, categoria_comercial, latitud, longitud, hora_apertura, hora_cierre,
                          contrasena, id_validador)
    VALUES (p_rif, p_razon_social, p_categoria, p_latitud, p_longitud, p_apertura, p_cierre,
            p_contrasena, fn_nuevo_validador());
END $$;

-- RR-28: la institución se registra con su generador de alertas.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_registrar_institucion(p_rif VARCHAR, p_denominacion VARCHAR, p_nivel VARCHAR, p_contrasena VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO institucion (rif_institucional, denominacion_oficial, nivel_territorial, contrasena, id_generador)
    VALUES (p_rif, p_denominacion, p_nivel, p_contrasena, fn_nuevo_generador());
END $$;

-- Inicio de sesión: compara el hash de la contraseña. El rol de la institución
-- en la aplicación se llama «ente». El visitante se identifica con su tipo y su
-- número de documento ('pasaporte X123') y el guía con su registro turístico y
-- su licencia ('RNT-2301 LG-9001'): ninguno de esos datos es clave por sí solo.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_login(p_rol VARCHAR, p_identificador VARCHAR, p_contrasena VARCHAR)
RETURNS BOOLEAN LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF p_rol = 'visitante' THEN
        RETURN EXISTS (SELECT 1 FROM visitante
                        WHERE tipo_documento || ' ' || numero_documento = p_identificador AND contrasena = p_contrasena);
    ELSIF p_rol = 'guia' THEN
        RETURN EXISTS (SELECT 1 FROM guia
                        WHERE num_registro_turistico || ' ' || codigo_licencia = p_identificador AND contrasena = p_contrasena);
    ELSIF p_rol = 'comercio' THEN
        RETURN EXISTS (SELECT 1 FROM comercio WHERE rif = p_identificador AND contrasena = p_contrasena);
    ELSIF p_rol = 'ente' THEN
        RETURN EXISTS (SELECT 1 FROM institucion WHERE rif_institucional = p_identificador AND contrasena = p_contrasena);
    END IF;
    RETURN FALSE;
END $$;

-- Perfil de cada actor. Si la contraseña llega vacía (NULL) se conserva la actual.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_guardar_perfil_visitante(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                        p_primer_nombre VARCHAR, p_segundo_nombre VARCHAR,
                                                        p_primer_apellido VARCHAR, p_segundo_apellido VARCHAR,
                                                        p_pais VARCHAR, p_telefono VARCHAR, p_grupo_sanguineo VARCHAR,
                                                        p_idioma VARCHAR, p_contrasena VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE visitante
       SET primer_nombre = p_primer_nombre, segundo_nombre = p_segundo_nombre,
           primer_apellido = p_primer_apellido, segundo_apellido = p_segundo_apellido,
           pais_origen = p_pais, telefono_emergencia = p_telefono, grupo_sanguineo = p_grupo_sanguineo,
           idioma_nativo = p_idioma
     WHERE tipo_documento = p_tipo_doc AND numero_documento = p_num_doc;
    IF p_contrasena IS NOT NULL THEN
        UPDATE visitante SET contrasena = p_contrasena
         WHERE tipo_documento = p_tipo_doc AND numero_documento = p_num_doc;
    END IF;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_quitar_accesibilidades(p_tipo_doc VARCHAR, p_num_doc VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM visitante_accesibilidad WHERE tipo_documento = p_tipo_doc AND numero_documento = p_num_doc;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_agregar_accesibilidad(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_accesibilidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO visitante_accesibilidad (tipo_documento, numero_documento, accesibilidad)
    VALUES (p_tipo_doc, p_num_doc, p_accesibilidad);
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_guardar_perfil_guia(p_registro VARCHAR, p_licencia VARCHAR, p_acreditacion VARCHAR,
                                                   p_anios SMALLINT, p_tarifa NUMERIC, p_zona VARCHAR, p_contrasena VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE guia SET acreditacion = p_acreditacion, anios_trayectoria = p_anios,
                    tarifa_horaria = p_tarifa, zona_asignada = p_zona
     WHERE num_registro_turistico = p_registro AND codigo_licencia = p_licencia;
    IF p_contrasena IS NOT NULL THEN
        UPDATE guia SET contrasena = p_contrasena
         WHERE num_registro_turistico = p_registro AND codigo_licencia = p_licencia;
    END IF;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_quitar_especialidades(p_registro VARCHAR, p_licencia VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM guia_especialidad WHERE guia_registro = p_registro AND guia_licencia = p_licencia;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_agregar_especialidad(p_registro VARCHAR, p_licencia VARCHAR, p_especialidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO guia_especialidad (guia_registro, guia_licencia, especialidad) VALUES (p_registro, p_licencia, p_especialidad);
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_agregar_idioma_guia(p_registro VARCHAR, p_licencia VARCHAR, p_idioma VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO domina (guia_registro, guia_licencia, nombre_idioma) VALUES (p_registro, p_licencia, p_idioma);
END $$;

-- RR-27 lo revisa el trigger de domina.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_quitar_idioma_guia(p_registro VARCHAR, p_licencia VARCHAR, p_idioma VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM domina WHERE guia_registro = p_registro AND guia_licencia = p_licencia AND nombre_idioma = p_idioma;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_guardar_perfil_comercio(p_rif VARCHAR, p_razon_social VARCHAR, p_categoria VARCHAR,
                                                       p_aforo INTEGER, p_permiso VARCHAR, p_apertura TIME, p_cierre TIME,
                                                       p_cuenta VARCHAR, p_contrasena VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE comercio SET razon_social = p_razon_social, categoria_comercial = p_categoria, aforo = p_aforo,
                        permiso_sanitario = p_permiso, hora_apertura = p_apertura, hora_cierre = p_cierre,
                        cuenta_bancaria = p_cuenta
     WHERE rif = p_rif;
    IF p_contrasena IS NOT NULL THEN
        UPDATE comercio SET contrasena = p_contrasena WHERE rif = p_rif;
    END IF;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_guardar_perfil_institucion(p_rif VARCHAR, p_denominacion VARCHAR, p_nivel VARCHAR,
                                                          p_decreto VARCHAR, p_enlace_primer_nombre VARCHAR,
                                                          p_enlace_segundo_nombre VARCHAR, p_enlace_primer_apellido VARCHAR,
                                                          p_enlace_segundo_apellido VARCHAR, p_contrasena VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE institucion SET denominacion_oficial = p_denominacion, nivel_territorial = p_nivel,
                           decreto_adscripcion = p_decreto, enlace_primer_nombre = p_enlace_primer_nombre,
                           enlace_segundo_nombre = p_enlace_segundo_nombre,
                           enlace_primer_apellido = p_enlace_primer_apellido,
                           enlace_segundo_apellido = p_enlace_segundo_apellido
     WHERE rif_institucional = p_rif;
    IF p_contrasena IS NOT NULL THEN
        UPDATE institucion SET contrasena = p_contrasena WHERE rif_institucional = p_rif;
    END IF;
END $$;

-- Catálogos de valores (modalidad, idioma y categoría).
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_agregar_catalogo(p_catalogo VARCHAR, p_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF p_catalogo = 'modalidad' THEN INSERT INTO modalidad (nombre) VALUES (p_nombre);
    ELSIF p_catalogo = 'idioma' THEN INSERT INTO idioma (nombre) VALUES (p_nombre);
    ELSIF p_catalogo = 'categoria' THEN INSERT INTO categoria (nombre) VALUES (p_nombre);
    ELSE RAISE EXCEPTION 'Catálogo no válido: %', p_catalogo;
    END IF;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_renombrar_catalogo(p_catalogo VARCHAR, p_viejo VARCHAR, p_nuevo VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF p_catalogo = 'modalidad' THEN UPDATE modalidad SET nombre = p_nuevo WHERE nombre = p_viejo;
    ELSIF p_catalogo = 'idioma' THEN UPDATE idioma SET nombre = p_nuevo WHERE nombre = p_viejo;
    ELSIF p_catalogo = 'categoria' THEN UPDATE categoria SET nombre = p_nuevo WHERE nombre = p_viejo;
    ELSE RAISE EXCEPTION 'Catálogo no válido: %', p_catalogo;
    END IF;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_eliminar_catalogo(p_catalogo VARCHAR, p_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF p_catalogo = 'modalidad' THEN DELETE FROM modalidad WHERE nombre = p_nombre;
    ELSIF p_catalogo = 'idioma' THEN DELETE FROM idioma WHERE nombre = p_nombre;
    ELSIF p_catalogo = 'categoria' THEN DELETE FROM categoria WHERE nombre = p_nombre;
    ELSE RAISE EXCEPTION 'Catálogo no válido: %', p_catalogo;
    END IF;
END $$;

-- =============================================================================
-- 6. OFERTA Y ACCESO · Autor: Luis
-- =============================================================================
-- RR-32: toda experiencia incluye al menos un hito o integra al menos un servicio.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_experiencia_vacia(p_titulo VARCHAR, p_fecha DATE)
RETURNS BOOLEAN LANGUAGE plpgsql AS $$
BEGIN
    RETURN EXISTS (SELECT 1 FROM experiencia WHERE titulo = p_titulo AND fecha_activacion = p_fecha)
       AND NOT EXISTS (SELECT 1 FROM incluye WHERE exp_titulo = p_titulo AND exp_fecha_activacion = p_fecha)
       AND NOT EXISTS (SELECT 1 FROM integra WHERE exp_titulo = p_titulo AND exp_fecha_activacion = p_fecha);
END $$;

-- Los triggers corren después de borrar la fila de incluye o integra, así ven
-- si la experiencia quedó vacía.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_contenido_experiencia_borrar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF fn_experiencia_vacia(OLD.exp_titulo, OLD.exp_fecha_activacion) THEN
        RAISE EXCEPTION 'RR-32: la experiencia % debe incluir al menos un hito o un servicio', OLD.exp_titulo;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_incluye_borrar AFTER DELETE ON incluye
    FOR EACH ROW EXECUTE FUNCTION fn_t_contenido_experiencia_borrar();
CREATE TRIGGER trg_integra_borrar AFTER DELETE ON integra
    FOR EACH ROW EXECUTE FUNCTION fn_t_contenido_experiencia_borrar();

-- RR-33: los hitos que incluye una experiencia forman parte de su ruta.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_incluye_insertar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'UPDATE'   -- excepción: TG_OP porque la función atiende INSERT y UPDATE
       AND fn_hito_renombrado(OLD.hito_estado, OLD.hito_municipio, OLD.hito_parroquia, OLD.hito_nombre) THEN
        RETURN NEW;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM experiencia e
                     JOIN incluye_hito ih ON ih.ruta_estado = e.ruta_estado AND ih.ruta_municipio = e.ruta_municipio
                                         AND ih.ruta_nombre = e.ruta_nombre
                    WHERE e.titulo = NEW.exp_titulo AND e.fecha_activacion = NEW.exp_fecha_activacion
                      AND ih.hito_estado = NEW.hito_estado AND ih.hito_municipio = NEW.hito_municipio
                      AND ih.hito_parroquia = NEW.hito_parroquia AND ih.hito_nombre = NEW.hito_nombre) THEN
        RAISE EXCEPTION 'RR-33: el hito % no forma parte de la ruta de la experiencia %', NEW.hito_nombre, NEW.exp_titulo;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_incluye_insertar BEFORE INSERT OR UPDATE ON incluye
    FOR EACH ROW EXECUTE FUNCTION fn_t_incluye_insertar();

-- RR-33 al cambiar la ruta de una experiencia: sus hitos incluidos deben seguir
-- formando parte de la nueva ruta.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_experiencia_ruta_modificar() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre) THEN
        RETURN NEW;
    END IF;
    IF EXISTS (SELECT 1 FROM incluye i
                WHERE i.exp_titulo = NEW.titulo AND i.exp_fecha_activacion = NEW.fecha_activacion
                  AND NOT EXISTS (SELECT 1 FROM incluye_hito ih
                                   WHERE ih.ruta_estado = NEW.ruta_estado AND ih.ruta_municipio = NEW.ruta_municipio
                                     AND ih.ruta_nombre = NEW.ruta_nombre
                                     AND ih.hito_estado = i.hito_estado AND ih.hito_municipio = i.hito_municipio
                                     AND ih.hito_parroquia = i.hito_parroquia AND ih.hito_nombre = i.hito_nombre)) THEN
        RAISE EXCEPTION 'RR-33: los hitos de la experiencia % deben formar parte de la nueva ruta %', NEW.titulo, NEW.ruta_nombre;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_experiencia_ruta_modificar BEFORE UPDATE OF ruta_estado, ruta_municipio, ruta_nombre ON experiencia
    FOR EACH ROW EXECUTE FUNCTION fn_t_experiencia_ruta_modificar();

-- RR-35: la credencial se canjea una única vez; una canjeada no cambia de estado.
-- RR-36 y RR-37: la hora del canje está dentro del horario de visita del hito
-- (según el día; los hitos de libre acceso admiten canje a cualquier hora) o del
-- horario de atención del comercio.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_credencial_canje() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'UPDATE' AND OLD.estado = 'canjeado' AND NEW.estado <> 'canjeado' THEN   -- excepción: TG_OP porque la función atiende INSERT y UPDATE
        RAISE EXCEPTION 'RR-35: la credencial % ya fue canjeada y no puede cambiar de estado', OLD.codigo_verificacion;
    END IF;
    IF NEW.fecha_hora_canje IS NOT NULL AND NEW.hito_nombre IS NOT NULL
       AND NOT (TG_OP = 'UPDATE' AND fn_hito_renombrado(OLD.hito_estado, OLD.hito_municipio, OLD.hito_parroquia, OLD.hito_nombre))
       AND NOT EXISTS (SELECT 1 FROM hito
                        WHERE nombre_estado = NEW.hito_estado AND nombre_municipio = NEW.hito_municipio
                          AND nombre_parroquia = NEW.hito_parroquia AND nombre = NEW.hito_nombre
                          AND libre_acceso = TRUE)
       AND NOT EXISTS (SELECT 1 FROM horario_visita
                        WHERE hito_estado = NEW.hito_estado AND hito_municipio = NEW.hito_municipio
                          AND hito_parroquia = NEW.hito_parroquia AND hito_nombre = NEW.hito_nombre
                          AND dia_semana = fn_dia_semana(NEW.fecha_hora_canje)
                          AND CAST(NEW.fecha_hora_canje AS TIME) BETWEEN hora_apertura AND hora_cierre) THEN   -- excepción: CAST a TIME para comparar la hora
        RAISE EXCEPTION 'RR-36: el canje (%) está fuera del horario de visita del hito', NEW.fecha_hora_canje;
    END IF;
    IF NEW.fecha_hora_canje IS NOT NULL AND NEW.nombre_servicio IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM comercio
                        WHERE rif = NEW.rif_comercio
                          AND CAST(NEW.fecha_hora_canje AS TIME) BETWEEN hora_apertura AND hora_cierre) THEN   -- excepción: CAST a TIME para comparar la hora
        RAISE EXCEPTION 'RR-37: el canje (%) está fuera del horario de atención del comercio', NEW.fecha_hora_canje;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_credencial_canje BEFORE INSERT OR UPDATE ON credencial
    FOR EACH ROW EXECUTE FUNCTION fn_t_credencial_canje();

-- Servicios del comercio.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_registrar_servicio(p_rif VARCHAR, p_nombre VARCHAR, p_tipologia VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    INSERT INTO servicio (rif_comercio, nombre, tipologia) VALUES (p_rif, p_nombre, p_tipologia);
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_modificar_servicio(p_rif VARCHAR, p_nombre_viejo VARCHAR, p_nombre VARCHAR, p_tipologia VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE servicio SET nombre = p_nombre, tipologia = p_tipologia WHERE rif_comercio = p_rif AND nombre = p_nombre_viejo;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_eliminar_servicio(p_rif VARCHAR, p_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM servicio WHERE rif_comercio = p_rif AND nombre = p_nombre;
END $$;

-- Revisa que quien modifica la experiencia sea su comercio o su guía.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_exigir_dueno_experiencia(p_rol VARCHAR, p_clave1 VARCHAR, p_clave2 VARCHAR,
                                                        p_titulo VARCHAR, p_fecha DATE)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM experiencia
                    WHERE titulo = p_titulo AND fecha_activacion = p_fecha
                      AND ((p_rol = 'comercio' AND rif_comercio = p_clave1)
                        OR (p_rol = 'guia' AND guia_registro = p_clave1 AND guia_licencia = p_clave2))) THEN
        RAISE EXCEPTION 'Solo el comercio o el guía de la experiencia % pueden modificarla', p_titulo;
    END IF;
END $$;

-- RR-32: la experiencia se crea con su primer hito o su primer servicio (uno de
-- los dos). Quien la publica queda como su comercio o su guía.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_crear_experiencia(p_rol VARCHAR, p_clave1 VARCHAR, p_clave2 VARCHAR,
                                                 p_titulo VARCHAR, p_fecha_activacion DATE, p_descripcion TEXT,
                                                 p_precio NUMERIC, p_cupo INTEGER, p_descuento NUMERIC,
                                                 p_fecha_vencimiento DATE, p_codigo_promocional VARCHAR,
                                                 p_rif_comercio VARCHAR, p_guia_registro VARCHAR, p_guia_licencia VARCHAR,
                                                 p_ruta_estado VARCHAR, p_ruta_municipio VARCHAR, p_ruta_nombre VARCHAR,
                                                 p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                 p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR,
                                                 p_servicio_rif VARCHAR, p_servicio_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_rif          experiencia.rif_comercio%TYPE;
    v_guia_reg     experiencia.guia_registro%TYPE;
    v_guia_lic     experiencia.guia_licencia%TYPE;
BEGIN
    v_rif := p_rif_comercio;
    v_guia_reg := p_guia_registro;
    v_guia_lic := p_guia_licencia;
    IF p_rol = 'comercio' THEN
        v_rif := p_clave1;
    ELSIF p_rol = 'guia' THEN
        v_guia_reg := p_clave1;
        v_guia_lic := p_clave2;
    END IF;
    IF (p_hito_nombre IS NULL AND p_servicio_nombre IS NULL)
       OR (p_hito_nombre IS NOT NULL AND p_servicio_nombre IS NOT NULL) THEN
        RAISE EXCEPTION 'RR-32: la experiencia se crea con un hito o con un servicio (uno de los dos)';
    END IF;
    INSERT INTO experiencia (titulo, fecha_activacion, descripcion, precio_total, cupo_maximo, porcentaje_descuento,
                             fecha_vencimiento, codigo_promocional, rif_comercio, guia_registro, guia_licencia,
                             ruta_estado, ruta_municipio, ruta_nombre)
    VALUES (p_titulo, p_fecha_activacion, p_descripcion, p_precio, p_cupo, p_descuento,
            p_fecha_vencimiento, p_codigo_promocional, v_rif, v_guia_reg, v_guia_lic,
            p_ruta_estado, p_ruta_municipio, p_ruta_nombre);
    IF p_hito_nombre IS NOT NULL THEN
        INSERT INTO incluye (exp_titulo, exp_fecha_activacion, hito_estado, hito_municipio, hito_parroquia, hito_nombre)
        VALUES (p_titulo, p_fecha_activacion, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre);
    ELSE
        INSERT INTO integra (exp_titulo, exp_fecha_activacion, rif_comercio, nombre_servicio)
        VALUES (p_titulo, p_fecha_activacion, p_servicio_rif, p_servicio_nombre);
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_crear_experiencia falló: %', SQLERRM;
        RAISE;
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_agregar_hito_experiencia(p_rol VARCHAR, p_clave1 VARCHAR, p_clave2 VARCHAR,
                                                        p_titulo VARCHAR, p_fecha DATE, p_hito_estado VARCHAR,
                                                        p_hito_municipio VARCHAR, p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_dueno_experiencia(p_rol, p_clave1, p_clave2, p_titulo, p_fecha);
    INSERT INTO incluye (exp_titulo, exp_fecha_activacion, hito_estado, hito_municipio, hito_parroquia, hito_nombre)
    VALUES (p_titulo, p_fecha, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre);
END $$;

-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_agregar_servicio_experiencia(p_rol VARCHAR, p_clave1 VARCHAR, p_clave2 VARCHAR,
                                                            p_titulo VARCHAR, p_fecha DATE, p_rif VARCHAR, p_servicio VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_dueno_experiencia(p_rol, p_clave1, p_clave2, p_titulo, p_fecha);
    INSERT INTO integra (exp_titulo, exp_fecha_activacion, rif_comercio, nombre_servicio)
    VALUES (p_titulo, p_fecha, p_rif, p_servicio);
END $$;

-- Emite una credencial con el código CRD-AAAA-nnnn (año de la visita y número
-- consecutivo de ese año). RR-34, RR-38 y RR-36/37 los revisan los CHECK y el trigger.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_emitir_credencial(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                 p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                 p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR,
                                                 p_rif VARCHAR, p_servicio VARCHAR, p_fecha_hora_visita TIMESTAMP,
                                                 p_beneficiarios SMALLINT, p_monto NUMERIC, p_id_validador INTEGER)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_anio    INTEGER;
    v_prefijo credencial.codigo_verificacion%TYPE;
    v_numero  INTEGER;
BEGIN
    v_anio := EXTRACT(YEAR FROM p_fecha_hora_visita);   -- excepción: EXTRACT para el año del código CRD-AAAA-nnnn
    v_prefijo := 'CRD-' || v_anio || '-';
    SELECT COUNT(*) + 1 INTO v_numero FROM credencial WHERE codigo_verificacion LIKE v_prefijo || '%';
    -- Si el número ya se usó (alguna credencial se borró), se prueba con el siguiente.
    WHILE EXISTS (SELECT 1 FROM credencial WHERE codigo_verificacion = v_prefijo || fn_cuatro_cifras(v_numero)) LOOP
        v_numero := v_numero + 1;
    END LOOP;
    INSERT INTO credencial (codigo_verificacion, fecha_hora_visita, monto_abonado, cantidad_beneficiarios, estado,
                            tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia,
                            hito_nombre, rif_comercio, nombre_servicio, id_validador)
    VALUES (v_prefijo || fn_cuatro_cifras(v_numero), p_fecha_hora_visita, p_monto, p_beneficiarios, 'emitido',
            p_tipo_doc, p_num_doc, p_hito_estado, p_hito_municipio, p_hito_parroquia,
            p_hito_nombre, p_rif, p_servicio, p_id_validador);
END $$;

-- Reserva de una experiencia: emite la credencial del primer hito (o del primer
-- servicio) de la experiencia, con monto = precio × (1 − descuento / 100) ×
-- beneficiarios. Valida el comercio de la experiencia o, si no valida, su guía.
-- El grupo no supera el cupo máximo y la visita cae dentro de la vigencia.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_emitir_credencial_experiencia(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                             p_titulo VARCHAR, p_fecha_activacion DATE,
                                                             p_fecha_visita DATE, p_beneficiarios SMALLINT)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_exp       experiencia%ROWTYPE;
    v_validador credencial.id_validador%TYPE;
    v_descuento experiencia.porcentaje_descuento%TYPE;
    v_monto     credencial.monto_abonado%TYPE;
    r           RECORD;
BEGIN
    SELECT * INTO v_exp FROM experiencia WHERE titulo = p_titulo AND fecha_activacion = p_fecha_activacion;
    IF v_exp.titulo IS NULL THEN
        RAISE EXCEPTION 'La experiencia % no existe', p_titulo;
    ELSIF p_beneficiarios > v_exp.cupo_maximo THEN
        RAISE EXCEPTION 'La experiencia % admite un máximo de % participantes por grupo', p_titulo, v_exp.cupo_maximo;
    ELSIF p_fecha_visita < v_exp.fecha_activacion OR p_fecha_visita > v_exp.fecha_vencimiento THEN
        RAISE EXCEPTION 'La visita (%) está fuera de la vigencia de la experiencia %', p_fecha_visita, p_titulo;
    END IF;
    SELECT id_validador INTO v_validador FROM comercio WHERE rif = v_exp.rif_comercio;
    IF v_validador IS NULL THEN
        SELECT id_validador INTO v_validador FROM guia
         WHERE num_registro_turistico = v_exp.guia_registro AND codigo_licencia = v_exp.guia_licencia;
    END IF;
    v_descuento := v_exp.porcentaje_descuento;
    IF v_descuento IS NULL THEN v_descuento := 0; END IF;
    v_monto := v_exp.precio_total * (1 - v_descuento / 100) * p_beneficiarios;
    FOR r IN (SELECT hito_estado, hito_municipio, hito_parroquia, hito_nombre FROM incluye
               WHERE exp_titulo = p_titulo AND exp_fecha_activacion = p_fecha_activacion
               ORDER BY hito_nombre) LOOP
        CALL sp_emitir_credencial(p_tipo_doc, p_num_doc, r.hito_estado, r.hito_municipio, r.hito_parroquia,
                                  r.hito_nombre, NULL, NULL, p_fecha_visita + TIME '10:00', p_beneficiarios,
                                  v_monto, v_validador);
        RETURN;
    END LOOP;
    FOR r IN (SELECT rif_comercio, nombre_servicio FROM integra
               WHERE exp_titulo = p_titulo AND exp_fecha_activacion = p_fecha_activacion
               ORDER BY nombre_servicio) LOOP
        CALL sp_emitir_credencial(p_tipo_doc, p_num_doc, NULL, NULL, NULL, NULL, r.rif_comercio, r.nombre_servicio,
                                  p_fecha_visita + TIME '10:00', p_beneficiarios, v_monto, v_validador);
        RETURN;
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_emitir_credencial_experiencia falló: %', SQLERRM;
        RAISE;
END $$;

-- Solo el titular cancela su credencial, y solo si está emitida.
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_cancelar_credencial(p_tipo_doc VARCHAR, p_num_doc VARCHAR, p_codigo VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_estado credencial.estado%TYPE;
BEGIN
    SELECT estado INTO v_estado FROM credencial
     WHERE codigo_verificacion = p_codigo AND tipo_doc_visitante = p_tipo_doc AND num_doc_visitante = p_num_doc;
    IF v_estado IS NULL THEN
        RAISE EXCEPTION 'La credencial % no existe o no es tuya', p_codigo;
    ELSIF v_estado <> 'emitido' THEN
        RAISE EXCEPTION 'Solo se cancela una credencial emitida (la credencial % está %)', p_codigo, v_estado;
    END IF;
    UPDATE credencial SET estado = 'cancelado' WHERE codigo_verificacion = p_codigo;
END $$;

-- C07: la credencial es canjeable si está emitida y la visita es hoy (RR-36:
-- el canje ocurre el día programado).
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_validar_credencial(p_codigo VARCHAR)
RETURNS BOOLEAN LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    RETURN EXISTS (SELECT 1 FROM credencial
                    WHERE codigo_verificacion = p_codigo AND estado = 'emitido'
                      AND CAST(fecha_hora_visita AS DATE) = CURRENT_DATE);   -- excepción: CAST y CURRENT_DATE para comparar con hoy
END $$;

-- Canje de la credencial por su validador (RR-35, RR-36 y RR-37).
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_canjear_credencial(p_id_validador INTEGER, p_codigo VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_cred credencial%ROWTYPE;
BEGIN
    SELECT * INTO v_cred FROM credencial WHERE codigo_verificacion = p_codigo;
    IF v_cred.codigo_verificacion IS NULL THEN
        RAISE EXCEPTION 'La credencial % no existe', p_codigo;
    ELSIF v_cred.id_validador <> p_id_validador THEN
        RAISE EXCEPTION 'La credencial % la valida otro aliado', p_codigo;
    ELSIF v_cred.estado <> 'emitido' THEN
        RAISE EXCEPTION 'La credencial % no se puede canjear: está %', p_codigo, v_cred.estado;
    END IF;
    UPDATE credencial SET estado = 'canjeado', fecha_hora_canje = CURRENT_TIMESTAMP   -- excepción: CURRENT_TIMESTAMP como hora del canje
     WHERE codigo_verificacion = p_codigo;
END $$;

-- Marca como vencidas las credenciales emitidas cuya visita ya pasó (cursor
-- explícito con FOR UPDATE y WHERE CURRENT OF).
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_vencer_credenciales_expiradas(p_fecha_corte DATE, OUT p_vencidas INTEGER)
LANGUAGE plpgsql AS $$
DECLARE
    c_credenciales CURSOR FOR
        SELECT codigo_verificacion FROM credencial
         WHERE estado = 'emitido' AND CAST(fecha_hora_visita AS DATE) < p_fecha_corte   -- excepción: CAST a DATE para comparar días
           FOR UPDATE;
    v_codigo credencial.codigo_verificacion%TYPE;
BEGIN
    p_vencidas := 0;
    OPEN c_credenciales;
    LOOP
        FETCH c_credenciales INTO v_codigo;
        EXIT WHEN NOT FOUND;
        UPDATE credencial SET estado = 'vencido' WHERE CURRENT OF c_credenciales;
        p_vencidas := p_vencidas + 1;
    END LOOP;
    CLOSE c_credenciales;
    RAISE NOTICE 'Credenciales vencidas: %', p_vencidas;
END $$;

-- =============================================================================
-- 7. INCIDENCIAS · Autor: Mauricio
-- =============================================================================
-- RR-42: la incidencia de un visitante o guía está preliminar si y solo si
-- ninguna institución la verificó.
-- RR-44: una incidencia solo está activa hasta su fecha estimada de resolución
-- o, si tiene prórroga, hasta la fecha de la prórroga. Se revisa al activarla y
-- al cambiar sus fechas.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_t_incidencia_estado() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_limite   incidencia.fecha_estimada_resolucion%TYPE;
    v_anterior incidencia.fecha_estimada_resolucion%TYPE;
BEGIN
    IF (EXISTS (SELECT 1 FROM visitante WHERE id_generador = NEW.id_generador)
        OR EXISTS (SELECT 1 FROM guia WHERE id_generador = NEW.id_generador))
       AND ((NEW.estado = 'preliminar' AND NEW.rif_verifica IS NOT NULL)
         OR (NEW.estado <> 'preliminar' AND NEW.rif_verifica IS NULL)) THEN
        RAISE EXCEPTION 'RR-42: la incidencia de un visitante o guía es preliminar si y solo si no la verificó una institución';
    END IF;
    IF NEW.estado = 'activo' THEN
        v_limite := NEW.fecha_prorroga;
        IF v_limite IS NULL THEN
            v_limite := NEW.fecha_estimada_resolucion;
        END IF;
        v_anterior := OLD.fecha_prorroga;
        IF v_anterior IS NULL THEN
            v_anterior := OLD.fecha_estimada_resolucion;
        END IF;
        IF OLD.estado = 'activo' AND v_limite = v_anterior THEN
            RETURN NEW;
        END IF;
        IF v_limite IS NULL OR v_limite < CURRENT_DATE THEN   -- excepción: CURRENT_DATE para comparar con hoy
            RAISE EXCEPTION 'RR-44: la incidencia % no puede estar activa: pasó su fecha de resolución sin prórroga vigente',
                NEW.numero_reporte;
        END IF;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_incidencia_estado BEFORE INSERT OR UPDATE ON incidencia
    FOR EACH ROW EXECUTE FUNCTION fn_t_incidencia_estado();

-- Reporta una incidencia por rol: cada rol solo tiene EXECUTE sobre su variante
-- (así un visitante o guía no puede invocar la variante de institución y saltarse
-- RR-42). sp_reportar_incidencia (SECURITY INVOKER) despacha según p_rol.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_reportar_incidencia_visitante(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                             p_fecha_deteccion TIMESTAMP, p_fecha_estimada DATE,
                                                             p_narrativa TEXT, p_severidad VARCHAR,
                                                             p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                             p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR,
                                                             p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR,
                                                             p_inicio_latitud NUMERIC, p_inicio_longitud NUMERIC,
                                                             p_fin_latitud NUMERIC, p_fin_longitud NUMERIC)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_generador incidencia.id_generador%TYPE;
    v_numero    incidencia.numero_reporte%TYPE;
BEGIN
    SELECT id_generador INTO v_generador FROM visitante
     WHERE tipo_documento = p_tipo_doc AND numero_documento = p_num_doc;
    IF v_generador IS NULL THEN
        RAISE EXCEPTION 'RR-28: quien reporta la incidencia debe ser un generador de alertas';
    END IF;
    SELECT MAX(numero_reporte) INTO v_numero FROM incidencia;
    IF v_numero IS NULL THEN v_numero := 0; END IF;
    INSERT INTO incidencia (numero_reporte, fecha_hora_deteccion, fecha_estimada_resolucion, narrativa, estado,
                            severidad, id_generador, hito_estado, hito_municipio, hito_parroquia, hito_nombre,
                            via_estado, via_municipio, via_nombre, tramo_inicio_latitud, tramo_inicio_longitud,
                            tramo_fin_latitud, tramo_fin_longitud, rif_verifica)
    VALUES (v_numero + 1, p_fecha_deteccion, p_fecha_estimada, p_narrativa, 'preliminar',
            p_severidad, v_generador, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre,
            p_via_estado, p_via_municipio, p_via_nombre, p_inicio_latitud, p_inicio_longitud,
            p_fin_latitud, p_fin_longitud, NULL);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_reportar_incidencia_visitante falló: %', SQLERRM;
        RAISE;
END $$;

-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_reportar_incidencia_guia(p_registro VARCHAR, p_licencia VARCHAR,
                                                        p_fecha_deteccion TIMESTAMP, p_fecha_estimada DATE,
                                                        p_narrativa TEXT, p_severidad VARCHAR,
                                                        p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                        p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR,
                                                        p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR,
                                                        p_inicio_latitud NUMERIC, p_inicio_longitud NUMERIC,
                                                        p_fin_latitud NUMERIC, p_fin_longitud NUMERIC)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_generador incidencia.id_generador%TYPE;
    v_numero    incidencia.numero_reporte%TYPE;
BEGIN
    SELECT id_generador INTO v_generador FROM guia
     WHERE num_registro_turistico = p_registro AND codigo_licencia = p_licencia;
    IF v_generador IS NULL THEN
        RAISE EXCEPTION 'RR-28: quien reporta la incidencia debe ser un generador de alertas';
    END IF;
    SELECT MAX(numero_reporte) INTO v_numero FROM incidencia;
    IF v_numero IS NULL THEN v_numero := 0; END IF;
    INSERT INTO incidencia (numero_reporte, fecha_hora_deteccion, fecha_estimada_resolucion, narrativa, estado,
                            severidad, id_generador, hito_estado, hito_municipio, hito_parroquia, hito_nombre,
                            via_estado, via_municipio, via_nombre, tramo_inicio_latitud, tramo_inicio_longitud,
                            tramo_fin_latitud, tramo_fin_longitud, rif_verifica)
    VALUES (v_numero + 1, p_fecha_deteccion, p_fecha_estimada, p_narrativa, 'preliminar',
            p_severidad, v_generador, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre,
            p_via_estado, p_via_municipio, p_via_nombre, p_inicio_latitud, p_inicio_longitud,
            p_fin_latitud, p_fin_longitud, NULL);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_reportar_incidencia_guia falló: %', SQLERRM;
        RAISE;
END $$;

-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_reportar_incidencia_ente(p_rif VARCHAR,
                                                        p_fecha_deteccion TIMESTAMP, p_fecha_estimada DATE,
                                                        p_narrativa TEXT, p_severidad VARCHAR,
                                                        p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                        p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR,
                                                        p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR,
                                                        p_inicio_latitud NUMERIC, p_inicio_longitud NUMERIC,
                                                        p_fin_latitud NUMERIC, p_fin_longitud NUMERIC)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_generador incidencia.id_generador%TYPE;
    v_numero    incidencia.numero_reporte%TYPE;
BEGIN
    SELECT id_generador INTO v_generador FROM institucion WHERE rif_institucional = p_rif;
    IF v_generador IS NULL THEN
        RAISE EXCEPTION 'RR-28: quien reporta la incidencia debe ser un generador de alertas';
    END IF;
    SELECT MAX(numero_reporte) INTO v_numero FROM incidencia;
    IF v_numero IS NULL THEN v_numero := 0; END IF;
    INSERT INTO incidencia (numero_reporte, fecha_hora_deteccion, fecha_estimada_resolucion, narrativa, estado,
                            severidad, id_generador, hito_estado, hito_municipio, hito_parroquia, hito_nombre,
                            via_estado, via_municipio, via_nombre, tramo_inicio_latitud, tramo_inicio_longitud,
                            tramo_fin_latitud, tramo_fin_longitud, rif_verifica)
    VALUES (v_numero + 1, p_fecha_deteccion, p_fecha_estimada, p_narrativa, 'activo',
            p_severidad, v_generador, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre,
            p_via_estado, p_via_municipio, p_via_nombre, p_inicio_latitud, p_inicio_longitud,
            p_fin_latitud, p_fin_longitud, p_rif);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_reportar_incidencia_ente falló: %', SQLERRM;
        RAISE;
END $$;

-- Despachador SECURITY INVOKER: conserva la firma usada por la aplicación y las
-- pruebas, pero aplica los permisos del rol invocador sobre cada variante.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_reportar_incidencia(p_rol VARCHAR, p_clave1 VARCHAR, p_clave2 VARCHAR,
                                                   p_fecha_deteccion TIMESTAMP, p_fecha_estimada DATE,
                                                   p_narrativa TEXT, p_severidad VARCHAR,
                                                   p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                   p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR,
                                                   p_via_estado VARCHAR, p_via_municipio VARCHAR, p_via_nombre VARCHAR,
                                                   p_inicio_latitud NUMERIC, p_inicio_longitud NUMERIC,
                                                   p_fin_latitud NUMERIC, p_fin_longitud NUMERIC)
LANGUAGE plpgsql SET search_path = public AS $$
BEGIN
    IF p_rol = 'visitante' THEN
        CALL sp_reportar_incidencia_visitante(p_clave1, p_clave2, p_fecha_deteccion, p_fecha_estimada, p_narrativa,
                                              p_severidad, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre,
                                              p_via_estado, p_via_municipio, p_via_nombre, p_inicio_latitud, p_inicio_longitud,
                                              p_fin_latitud, p_fin_longitud);
    ELSIF p_rol = 'guia' THEN
        CALL sp_reportar_incidencia_guia(p_clave1, p_clave2, p_fecha_deteccion, p_fecha_estimada, p_narrativa,
                                         p_severidad, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre,
                                         p_via_estado, p_via_municipio, p_via_nombre, p_inicio_latitud, p_inicio_longitud,
                                         p_fin_latitud, p_fin_longitud);
    ELSIF p_rol = 'ente' THEN
        CALL sp_reportar_incidencia_ente(p_clave1, p_fecha_deteccion, p_fecha_estimada, p_narrativa,
                                         p_severidad, p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre,
                                         p_via_estado, p_via_municipio, p_via_nombre, p_inicio_latitud, p_inicio_longitud,
                                         p_fin_latitud, p_fin_longitud);
    ELSE
        RAISE EXCEPTION 'RR-28: quien reporta la incidencia debe ser un generador de alertas';
    END IF;
END $$;

-- Lee el estado de una incidencia y exige el estado esperado.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_exigir_estado_incidencia(p_numero INTEGER, p_esperado VARCHAR)
LANGUAGE plpgsql AS $$
DECLARE
    v_estado incidencia.estado%TYPE;
BEGIN
    SELECT estado INTO v_estado FROM incidencia WHERE numero_reporte = p_numero;
    IF v_estado IS NULL THEN
        RAISE EXCEPTION 'La incidencia % no existe', p_numero;
    ELSIF v_estado <> p_esperado THEN
        RAISE EXCEPTION 'La incidencia % está %; esta acción es solo para incidencias en estado %', p_numero, v_estado, p_esperado;
    END IF;
END $$;

-- La institución verifica una incidencia preliminar: pasa a activa (RR-42).
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_verificar_incidencia(p_rif VARCHAR, p_numero INTEGER, p_severidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_estado_incidencia(p_numero, 'preliminar');
    UPDATE incidencia SET estado = 'activo', rif_verifica = p_rif, severidad = p_severidad
     WHERE numero_reporte = p_numero;
END $$;

-- Descarta (borra) un reporte que todavía es preliminar.
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_descartar_incidencia(p_numero INTEGER)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_estado_incidencia(p_numero, 'preliminar');
    DELETE FROM incidencia WHERE numero_reporte = p_numero;
END $$;

-- Prórroga de una incidencia activa (RR-41: posterior a la fecha estimada y con justificación).
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_prorrogar_incidencia(p_numero INTEGER, p_fecha_prorroga DATE,
                                                    p_justificacion TEXT, p_severidad VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_estado_incidencia(p_numero, 'activo');
    UPDATE incidencia SET fecha_prorroga = p_fecha_prorroga, justificacion = p_justificacion, severidad = p_severidad
     WHERE numero_reporte = p_numero;
END $$;

-- La autoridad responsable cierra una incidencia activa (RR-43).
-- Autor: Mauricio
CREATE OR REPLACE PROCEDURE sp_resolver_incidencia(p_rif VARCHAR, p_numero INTEGER)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    CALL sp_exigir_estado_incidencia(p_numero, 'activo');
    UPDATE incidencia SET estado = 'resuelto', rif_cierra = p_rif WHERE numero_reporte = p_numero;
END $$;

-- =============================================================================
-- 8. EVALUACIONES · Autor: Luis
-- =============================================================================
-- RR-47: la evaluación de una ruta exige que el visitante la haya realizado
-- antes de emitirla; RR-48: la de un hito, que haya registrado su paso por él.
-- RR-49: verificacion_recorrido es derivado y lo calcula este trigger.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_evaluacion_respaldo() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_fecha evaluacion.fecha_emision%TYPE;
BEGIN
    v_fecha := NEW.fecha_emision;
    IF v_fecha IS NULL THEN
        v_fecha := CURRENT_DATE;   -- excepción: CURRENT_DATE si no se indica la fecha de emisión
    END IF;
    IF fn_hito_renombrado(OLD.hito_estado, OLD.hito_municipio, OLD.hito_parroquia, OLD.hito_nombre)
       OR fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre)
       OR fn_visitante_renombrado(OLD.tipo_doc_visitante, OLD.num_doc_visitante) THEN
        RETURN NEW;
    END IF;
    IF NEW.ruta_nombre IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM realiza_fecha_hora
                        WHERE tipo_doc_visitante = NEW.tipo_doc_visitante AND num_doc_visitante = NEW.num_doc_visitante
                          AND ruta_estado = NEW.ruta_estado AND ruta_municipio = NEW.ruta_municipio
                          AND ruta_nombre = NEW.ruta_nombre
                          AND CAST(fecha_hora AS DATE) <= v_fecha) THEN   -- excepción: CAST a DATE para comparar días
        RAISE EXCEPTION 'RR-47: el visitante no ha realizado la ruta % antes de evaluarla', NEW.ruta_nombre;
    END IF;
    IF NEW.hito_nombre IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM registra_fecha_hora
                        WHERE tipo_doc_visitante = NEW.tipo_doc_visitante AND num_doc_visitante = NEW.num_doc_visitante
                          AND hito_estado = NEW.hito_estado AND hito_municipio = NEW.hito_municipio
                          AND hito_parroquia = NEW.hito_parroquia AND hito_nombre = NEW.hito_nombre
                          AND CAST(fecha_hora AS DATE) <= v_fecha) THEN   -- excepción: CAST a DATE para comparar días
        RAISE EXCEPTION 'RR-48: el visitante no registró su paso por el hito % antes de evaluarlo', NEW.hito_nombre;
    END IF;
    NEW.verificacion_recorrido := TRUE;   -- RR-49
    RETURN NEW;
END $$;
CREATE TRIGGER trg_evaluacion_respaldo BEFORE INSERT OR UPDATE ON evaluacion
    FOR EACH ROW EXECUTE FUNCTION fn_t_evaluacion_respaldo();

-- RR-47 y RR-48 del otro lado: no se borra ni se cambia de fecha el recorrido (o
-- el paso) que respalda una evaluación ya emitida.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_realiza_fecha_hora_respaldo() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NOT fn_ruta_renombrada(OLD.ruta_estado, OLD.ruta_municipio, OLD.ruta_nombre)
       AND NOT fn_visitante_renombrado(OLD.tipo_doc_visitante, OLD.num_doc_visitante)
       AND EXISTS (SELECT 1 FROM evaluacion e
                    WHERE e.tipo_doc_visitante = OLD.tipo_doc_visitante
                      AND e.num_doc_visitante = OLD.num_doc_visitante
                      AND e.ruta_estado = OLD.ruta_estado
                      AND e.ruta_municipio = OLD.ruta_municipio
                      AND e.ruta_nombre = OLD.ruta_nombre
                      AND NOT EXISTS (SELECT 1 FROM realiza_fecha_hora f
                                       WHERE f.tipo_doc_visitante = OLD.tipo_doc_visitante
                                         AND f.num_doc_visitante = OLD.num_doc_visitante
                                         AND f.ruta_estado = OLD.ruta_estado
                                         AND f.ruta_municipio = OLD.ruta_municipio
                                         AND f.ruta_nombre = OLD.ruta_nombre
                                         AND (e.fecha_emision IS NULL
                                              OR CAST(f.fecha_hora AS DATE) <= e.fecha_emision))) THEN   -- excepción: CAST a DATE para comparar días
        RAISE EXCEPTION 'RR-47: este recorrido respalda una evaluación de la ruta %', OLD.ruta_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_realiza_fecha_hora_respaldo AFTER DELETE OR UPDATE ON realiza_fecha_hora
    FOR EACH ROW EXECUTE FUNCTION fn_t_realiza_fecha_hora_respaldo();

-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_t_registra_fecha_hora_respaldo() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NOT fn_hito_renombrado(OLD.hito_estado, OLD.hito_municipio, OLD.hito_parroquia, OLD.hito_nombre)
       AND NOT fn_visitante_renombrado(OLD.tipo_doc_visitante, OLD.num_doc_visitante)
       AND EXISTS (SELECT 1 FROM evaluacion e
                    WHERE e.tipo_doc_visitante = OLD.tipo_doc_visitante
                      AND e.num_doc_visitante = OLD.num_doc_visitante
                      AND e.hito_estado = OLD.hito_estado
                      AND e.hito_municipio = OLD.hito_municipio
                      AND e.hito_parroquia = OLD.hito_parroquia
                      AND e.hito_nombre = OLD.hito_nombre
                      AND NOT EXISTS (SELECT 1 FROM registra_fecha_hora f
                                       WHERE f.tipo_doc_visitante = OLD.tipo_doc_visitante
                                         AND f.num_doc_visitante = OLD.num_doc_visitante
                                         AND f.hito_estado = OLD.hito_estado
                                         AND f.hito_municipio = OLD.hito_municipio
                                         AND f.hito_parroquia = OLD.hito_parroquia
                                         AND f.hito_nombre = OLD.hito_nombre
                                         AND (e.fecha_emision IS NULL
                                              OR CAST(f.fecha_hora AS DATE) <= e.fecha_emision))) THEN   -- excepción: CAST a DATE para comparar días
        RAISE EXCEPTION 'RR-48: este paso respalda una evaluación del hito %', OLD.hito_nombre;
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER trg_registra_fecha_hora_respaldo AFTER DELETE OR UPDATE ON registra_fecha_hora
    FOR EACH ROW EXECUTE FUNCTION fn_t_registra_fecha_hora_respaldo();

-- El visitante evalúa una ruta o un hito. Código RES-nnnn (consecutivo).
-- Autor: Luis
CREATE OR REPLACE PROCEDURE sp_registrar_evaluacion(p_tipo_doc VARCHAR, p_num_doc VARCHAR,
                                                    p_calificacion SMALLINT, p_seguridad SMALLINT, p_opinion TEXT,
                                                    p_ruta_estado VARCHAR, p_ruta_municipio VARCHAR, p_ruta_nombre VARCHAR,
                                                    p_hito_estado VARCHAR, p_hito_municipio VARCHAR,
                                                    p_hito_parroquia VARCHAR, p_hito_nombre VARCHAR)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_numero INTEGER;
BEGIN
    SELECT COUNT(*) + 1 INTO v_numero FROM evaluacion;
    -- Si el número ya se usó (alguna reseña se borró), se prueba con el siguiente.
    WHILE EXISTS (SELECT 1 FROM evaluacion WHERE codigo_resena = 'RES-' || fn_cuatro_cifras(v_numero)) LOOP
        v_numero := v_numero + 1;
    END LOOP;
    INSERT INTO evaluacion (codigo_resena, calificacion, indice_seguridad, fecha_emision, opinion,
                            tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre,
                            hito_estado, hito_municipio, hito_parroquia, hito_nombre)
    VALUES ('RES-' || fn_cuatro_cifras(v_numero), p_calificacion, p_seguridad, CURRENT_DATE, p_opinion,   -- excepción: CURRENT_DATE como fecha de emisión
            p_tipo_doc, p_num_doc, p_ruta_estado, p_ruta_municipio, p_ruta_nombre,
            p_hito_estado, p_hito_municipio, p_hito_parroquia, p_hito_nombre);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'sp_registrar_evaluacion falló: %', SQLERRM;
        RAISE;
END $$;

-- =============================================================================
-- 9. APOYO DE CONSULTAS Y REPORTES
--    Las funciones que leen tablas son SECURITY DEFINER: las llaman las vistas de
--    07 y 08, y quien consulta una vista no tiene permisos sobre las tablas.
-- =============================================================================

-- RF-VA-03: minutos de traslado para una distancia en km. Supuesto: velocidad
-- media de 30 km/h (2 minutos por km). Es el único lugar donde está ese valor.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_minutos_traslado(p_km NUMERIC)
RETURNS NUMERIC LANGUAGE plpgsql AS $$
DECLARE
    v_velocidad_kmh NUMERIC := 30;
BEGIN
    RETURN p_km * 60 / v_velocidad_kmh;
END $$;

-- RF-VA-06: una parada está habilitada para transbordo si está activa
-- y tiene al menos una vía adyacente habilitada y sin incidencias vigentes (RR-14,
-- RR-15 y RR-44). v_parada_via se crea en 07_consultas.sql.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_parada_habilitada(p_codigo VARCHAR)
RETURNS BOOLEAN LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    RETURN EXISTS (SELECT 1 FROM parada p
                     JOIN v_parada_via v ON v.codigo_terminal = p.codigo_terminal
                    WHERE p.codigo_terminal = p_codigo AND p.estado_operativo = 'activa'
                      AND v.estado_habilitacion = 'habilitada' AND v.incidencias_vigentes = 0);
END $$;

-- Agrega un texto al final de una lista separada por punto y coma.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_agregar_a_lista(p_lista VARCHAR, p_texto VARCHAR)
RETURNS VARCHAR LANGUAGE plpgsql AS $$
BEGIN
    IF p_lista IS NULL THEN RETURN p_texto; END IF;
    RETURN p_lista || '; ' || p_texto;
END $$;

-- RF-REP-01 y RF-REP-02: categorías de un hito.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_categorias_hito(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR, p_hito VARCHAR)
RETURNS VARCHAR LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fila  RECORD;
    v_lista VARCHAR;
BEGIN
    FOR v_fila IN SELECT nombre_categoria AS texto FROM clasificado_en
                   WHERE hito_estado = p_estado AND hito_municipio = p_municipio
                     AND hito_parroquia = p_parroquia AND hito_nombre = p_hito
                   ORDER BY nombre_categoria LOOP
        v_lista := fn_agregar_a_lista(v_lista, v_fila.texto);
    END LOOP;
    RETURN v_lista;
END $$;

-- RF-REP-02: eventos del hito que no han terminado y que están afectados porque el
-- hito tiene una incidencia vigente o no está disponible.
-- Autor: Mauricio
CREATE OR REPLACE FUNCTION fn_eventos_afectados(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR, p_hito VARCHAR)
RETURNS VARCHAR LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fila  RECORD;
    v_lista VARCHAR;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM hito
                    WHERE nombre_estado = p_estado AND nombre_municipio = p_municipio
                      AND nombre_parroquia = p_parroquia AND nombre = p_hito
                      AND estado_operativo <> 'disponible')
       AND NOT EXISTS (SELECT 1 FROM v_incidencia_vigente
                        WHERE hito_estado = p_estado AND hito_municipio = p_municipio
                          AND hito_parroquia = p_parroquia AND hito_nombre = p_hito) THEN
        RETURN NULL;
    END IF;
    FOR v_fila IN SELECT e.nombre AS texto
                    FROM programa p
                    JOIN evento e ON e.nombre = p.nombre_evento
                   WHERE p.hito_estado = p_estado AND p.hito_municipio = p_municipio
                     AND p.hito_parroquia = p_parroquia AND p.hito_nombre = p_hito
                     AND e.fecha_fin >= CURRENT_DATE   -- excepción: CURRENT_DATE para comparar con hoy
                   ORDER BY e.fecha_inicio, e.nombre LOOP
        v_lista := fn_agregar_a_lista(v_lista, v_fila.texto);
    END LOOP;
    RETURN v_lista;
END $$;

-- RF-REP-03: rutas que incluyen un hito.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_rutas_hito(p_estado VARCHAR, p_municipio VARCHAR, p_parroquia VARCHAR, p_hito VARCHAR)
RETURNS VARCHAR LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fila  RECORD;
    v_lista VARCHAR;
BEGIN
    FOR v_fila IN SELECT ruta_nombre || ' (' || ruta_municipio || ', ' || ruta_estado || ')' AS texto
                    FROM incluye_hito
                   WHERE hito_estado = p_estado AND hito_municipio = p_municipio
                     AND hito_parroquia = p_parroquia AND hito_nombre = p_hito
                   ORDER BY ruta_nombre, ruta_estado, ruta_municipio LOOP
        v_lista := fn_agregar_a_lista(v_lista, v_fila.texto);
    END LOOP;
    RETURN v_lista;
END $$;

-- RF-REP-03: rutas de las experiencias que integran un servicio.
-- Autor: Luis
CREATE OR REPLACE FUNCTION fn_rutas_servicio(p_rif VARCHAR, p_servicio VARCHAR)
RETURNS VARCHAR LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fila  RECORD;
    v_lista VARCHAR;
BEGIN
    FOR v_fila IN SELECT DISTINCT e.ruta_nombre || ' (' || e.ruta_municipio || ', ' || e.ruta_estado || ')' AS texto
                    FROM integra i
                    JOIN experiencia e ON e.titulo = i.exp_titulo AND e.fecha_activacion = i.exp_fecha_activacion
                   WHERE i.rif_comercio = p_rif AND i.nombre_servicio = p_servicio
                   ORDER BY texto LOOP
        v_lista := fn_agregar_a_lista(v_lista, v_fila.texto);
    END LOOP;
    RETURN v_lista;
END $$;

-- RF-REP-01: día de la semana con más visitas de un hito o de una ruta entre dos
-- fechas (NULL = sin límite). Si hay empate, los devuelve todos. vr01_afluencia se
-- crea en 08_reportes.sql.
-- Autor: Carlota
CREATE OR REPLACE FUNCTION fn_dia_mayor_afluencia(p_tipo VARCHAR, p_estado VARCHAR, p_municipio VARCHAR,
    p_parroquia VARCHAR, p_nombre VARCHAR, p_desde DATE, p_hasta DATE)
RETURNS VARCHAR LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_fila  RECORD;
    v_mayor INTEGER := 0;
    v_lista VARCHAR;
BEGIN
    FOR v_fila IN SELECT dia_semana, COUNT(*) AS visitas
                    FROM vr01_afluencia
                   WHERE tipo = p_tipo AND estado = p_estado AND municipio = p_municipio AND nombre = p_nombre
                     AND (parroquia = p_parroquia OR p_parroquia IS NULL)
                     AND (fecha >= p_desde OR p_desde IS NULL) AND (fecha <= p_hasta OR p_hasta IS NULL)
                   GROUP BY dia_semana
                   ORDER BY visitas DESC, dia_semana LOOP
        IF v_fila.visitas >= v_mayor THEN
            v_mayor := v_fila.visitas;
            v_lista := fn_agregar_a_lista(v_lista, v_fila.dia_semana);
        END IF;
    END LOOP;
    RETURN v_lista;
END $$;

-- >>>>> 06_insert.sql

-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  06_insert.sql · Datos de prueba.
--  Orden de dependencias:
--    1. Territorio (Mauricio)
--    2. Actores y servicios (Luis)
--    3. Patrimonio y realidad aumentada (Mauricio)
--    4. Red de movilidad y rutas (Carlota)
--    5. Oferta y acceso (Luis)
--    6. Historial de recorridos (Carlota), pasos e incidencias (Mauricio)
--    7. Evaluaciones (Luis)
--  Los identificadores de generador, validador e incidencia se escriben a mano.
--  Las incidencias activas vencen entre febrero y abril de 2027 (contando su
--  prórroga), porque RR-44 no admite una activa con la fecha límite pasada.
--  El guía inicia sesión con su registro y su licencia (RNT-2301 LG-9001).
--  Contraseña de todas las cuentas de prueba: Prueba2026. Se guarda como
--  'sha256$' seguido del SHA-256 en hexadecimal de esa contraseña.
--  Los elementos de cada ruta (hitos y paradas) se insertan uno por uno en el
--  orden del recorrido, porque el trigger de RR-21 exige orden = cantidad + 1.
-- =============================================================================

-- =============================================================================
-- 1. TERRITORIO · Autor: Mauricio
-- =============================================================================
BEGIN;

-- Autor: Mauricio · RR-01
INSERT INTO estado (nombre) VALUES
    ('Distrito Capital'),
    ('Miranda'),
    ('Mérida'),
    ('Falcón'),
    ('Bolívar'),
    ('Sucre'),
    ('Zulia'),
    ('Nueva Esparta'),
    ('Lara'),
    ('Carabobo'),
    ('Aragua'),
    ('Trujillo');

-- Autor: Mauricio · RR-01, RR-02
INSERT INTO municipio (nombre_estado, nombre) VALUES
    ('Distrito Capital', 'Libertador'),
    ('Miranda', 'Chacao'),
    ('Miranda', 'El Hatillo'),
    ('Miranda', 'Sucre'),
    ('Miranda', 'Baruta'),
    ('Mérida', 'Libertador'),
    ('Mérida', 'Rangel'),
    ('Mérida', 'Santos Marquina'),
    ('Falcón', 'Miranda'),
    ('Falcón', 'Silva'),
    ('Falcón', 'Colina'),
    ('Bolívar', 'Heres'),
    ('Bolívar', 'Gran Sabana'),
    ('Bolívar', 'Caroní'),
    ('Sucre', 'Sucre'),
    ('Sucre', 'Cruz Salmerón Acosta'),
    ('Sucre', 'Bermúdez'),
    ('Sucre', 'Arismendi'),
    ('Zulia', 'Maracaibo'),
    ('Zulia', 'San Francisco'),
    ('Zulia', 'Lagunillas'),
    ('Nueva Esparta', 'Arismendi'),
    ('Nueva Esparta', 'Maneiro'),
    ('Nueva Esparta', 'García'),
    ('Lara', 'Iribarren'),
    ('Carabobo', 'Valencia'),
    ('Carabobo', 'Libertador'),
    ('Carabobo', 'Puerto Cabello'),
    ('Aragua', 'Girardot'),
    ('Aragua', 'Tovar'),
    ('Trujillo', 'Trujillo');

-- Autor: Mauricio · RR-02
INSERT INTO parroquia (nombre_estado, nombre_municipio, nombre) VALUES
    ('Distrito Capital', 'Libertador', 'Catedral'),
    ('Distrito Capital', 'Libertador', 'Altagracia'),
    ('Distrito Capital', 'Libertador', 'Santa Teresa'),
    ('Distrito Capital', 'Libertador', 'San Bernardino'),
    ('Distrito Capital', 'Libertador', 'San José'),
    ('Distrito Capital', 'Libertador', 'La Pastora'),
    ('Miranda', 'Chacao', 'Chacao'),
    ('Miranda', 'El Hatillo', 'El Hatillo'),
    ('Miranda', 'Sucre', 'Petare'),
    ('Miranda', 'Sucre', 'Leoncio Martínez'),
    ('Miranda', 'Baruta', 'Baruta'),
    ('Miranda', 'Baruta', 'El Cafetal'),
    ('Mérida', 'Libertador', 'Sagrario'),
    ('Mérida', 'Libertador', 'Milla'),
    ('Mérida', 'Rangel', 'Apartaderos'),
    ('Mérida', 'Rangel', 'San Rafael'),
    ('Mérida', 'Rangel', 'Mucuchíes'),
    ('Mérida', 'Santos Marquina', 'Tabay'),
    ('Falcón', 'Miranda', 'Santa Ana'),
    ('Falcón', 'Miranda', 'San Antonio'),
    ('Falcón', 'Miranda', 'San Gabriel'),
    ('Falcón', 'Silva', 'Tucacas'),
    ('Falcón', 'Silva', 'Boca de Aroa'),
    ('Falcón', 'Colina', 'La Vela'),
    ('Bolívar', 'Heres', 'Catedral'),
    ('Bolívar', 'Heres', 'Vista Hermosa'),
    ('Bolívar', 'Heres', 'Agua Salada'),
    ('Bolívar', 'Gran Sabana', 'Santa Elena de Uairén'),
    ('Bolívar', 'Gran Sabana', 'Ikabarú'),
    ('Bolívar', 'Caroní', 'Cachamay'),
    ('Bolívar', 'Caroní', 'Unare'),
    ('Sucre', 'Sucre', 'Altagracia'),
    ('Sucre', 'Sucre', 'Santa Inés'),
    ('Sucre', 'Sucre', 'Ayacucho'),
    ('Sucre', 'Cruz Salmerón Acosta', 'Araya'),
    ('Sucre', 'Bermúdez', 'Santa Rosa'),
    ('Sucre', 'Bermúdez', 'Santa Catalina'),
    ('Sucre', 'Arismendi', 'Río Caribe'),
    ('Zulia', 'Maracaibo', 'Bolívar'),
    ('Zulia', 'Maracaibo', 'Chiquinquirá'),
    ('Zulia', 'Maracaibo', 'Santa Lucía'),
    ('Zulia', 'San Francisco', 'San Francisco'),
    ('Zulia', 'Lagunillas', 'Alonso de Ojeda'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción'),
    ('Nueva Esparta', 'Maneiro', 'Pampatar'),
    ('Nueva Esparta', 'García', 'El Valle del Espíritu Santo'),
    ('Lara', 'Iribarren', 'Catedral'),
    ('Lara', 'Iribarren', 'Concepción'),
    ('Lara', 'Iribarren', 'Santa Rosa'),
    ('Carabobo', 'Valencia', 'Catedral'),
    ('Carabobo', 'Valencia', 'San José'),
    ('Carabobo', 'Libertador', 'Tocuyito'),
    ('Carabobo', 'Puerto Cabello', 'Fraternidad'),
    ('Aragua', 'Girardot', 'Las Delicias'),
    ('Aragua', 'Tovar', 'Colonia Tovar'),
    ('Trujillo', 'Trujillo', 'Matriz'),
    ('Trujillo', 'Trujillo', 'Cristóbal Mendoza');

COMMIT;

-- =============================================================================
-- 2. ACTORES Y SERVICIOS · Autor: Luis
-- =============================================================================
BEGIN;

-- Autor: Luis
INSERT INTO idioma (nombre) VALUES
    ('español'),
    ('inglés'),
    ('portugués'),
    ('francés'),
    ('italiano'),
    ('alemán'),
    ('japonés'),
    ('pemón'),
    ('wayuunaiki'),
    ('mandarín'),
    ('neerlandés');

-- Autor: Luis · RR-28
INSERT INTO generador (id_generador) VALUES
    (1), (2), (3), (4), (5), (6), (7), (8), (9), (10),
    (11), (12), (13), (14), (15), (16), (17), (18), (19), (20),
    (21), (22), (23), (24), (25), (26), (27), (28), (29), (30),
    (31), (32), (33), (34), (35), (36), (37), (38), (39), (40);

-- Autor: Luis · RR-29
INSERT INTO validador (id_validador) VALUES
    (1), (2), (3), (4), (5), (6), (7), (8), (9), (10),
    (11), (12), (13), (14), (15), (16), (17), (18), (19), (20),
    (21), (22), (23), (24), (25), (26), (27);

-- Autor: Luis · RR-28, RR-51 (contraseña guardada como hash)
INSERT INTO visitante (tipo_documento, numero_documento, primer_nombre, segundo_nombre, primer_apellido, segundo_apellido, pais_origen, telefono_emergencia, grupo_sanguineo, contrasena, idioma_nativo, id_generador) VALUES
    ('cédula de identidad', 'V-18234567', 'María', 'Gabriela', 'Rodríguez', 'Pérez', 'Venezuela', '+58 412 5550101', 'O+', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'español', 1),
    ('cédula de identidad', 'V-20111222', 'José', 'Luis', 'Fernández', 'Díaz', 'Venezuela', '+58 414 5550102', 'A+', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'español', 2),
    ('cédula de identidad', 'V-25678901', 'Andrea', NULL, 'Salazar', 'Mora', 'Venezuela', '+58 424 5550103', 'B+', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'español', 3),
    ('cédula de identidad', 'V-14789456', 'Carlos', 'Eduardo', 'Márquez', NULL, 'Venezuela', '+58 416 5550104', 'O-', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'español', 4),
    ('cédula de identidad', 'V-27345123', 'Valentina', NULL, 'Ramírez', 'Silva', 'Venezuela', '+58 412 5550105', 'AB+', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'español', 5),
    ('cédula de identidad', 'V-22456789', 'Luis', 'Alberto', 'Contreras', 'Ríos', 'Venezuela', '+58 414 5550106', 'A-', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'español', 6),
    ('cédula de identidad', 'V-19876543', 'Daniela', 'Carolina', 'Mendoza', 'Lara', 'Venezuela', '+58 424 5550107', 'O+', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'español', 7),
    ('cédula de identidad', 'V-24012345', 'Miguel', 'Ángel', 'Torres', 'Navas', 'Venezuela', '+58 416 5550108', 'B-', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'español', 8),
    ('cédula de identidad', 'V-26543210', 'Sofía', NULL, 'Hernández', 'Quintero', 'Venezuela', '+58 412 5550109', 'A+', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'español', 9),
    ('cédula de identidad', 'V-17321098', 'Ricardo', NULL, 'Pinto', 'Bravo', 'Venezuela', '+58 414 5550110', 'O+', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'español', 10),
    ('cédula de identidad', 'V-23890123', 'Gabriela', 'Alejandra', 'Villalobos', NULL, 'Venezuela', '+58 424 5550111', 'AB-', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'español', 11),
    ('cédula de identidad', 'V-21654987', 'Jesús', 'David', 'Montilla', 'Rojas', 'Venezuela', '+58 416 5550112', 'O+', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'español', 12),
    ('pasaporte', 'P-AR4567123', 'Lucas', NULL, 'Gómez', 'Ferrer', 'Argentina', '+54 11 55501113', 'A+', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'español', 13),
    ('pasaporte', 'P-BR8821345', 'Beatriz', NULL, 'Oliveira', 'Santos', 'Brasil', '+55 11 55501114', 'B+', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'portugués', 14),
    ('pasaporte', 'P-US5512398', 'Emily', 'Anne', 'Carter', NULL, 'Estados Unidos', '+1 305 5550115', 'O+', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'inglés', 15),
    ('pasaporte', 'P-FR2209876', 'Camille', NULL, 'Dubois', 'Laurent', 'Francia', '+33 1 55501116', 'A-', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'francés', 16),
    ('pasaporte', 'P-IT7743210', 'Giulia', NULL, 'Rossi', 'Bianchi', 'Italia', '+39 06 55501117', 'B+', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'italiano', 17),
    ('pasaporte', 'P-DE3390876', 'Jonas', NULL, 'Becker', 'Wagner', 'Alemania', '+49 30 55501118', 'O-', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 'alemán', 18);

-- Autor: Luis
INSERT INTO visitante_accesibilidad (tipo_documento, numero_documento, accesibilidad) VALUES
    ('cédula de identidad', 'V-25678901', 'movilidad reducida'),
    ('cédula de identidad', 'V-27345123', 'discapacidad visual'),
    ('cédula de identidad', 'V-26543210', 'discapacidad auditiva'),
    ('cédula de identidad', 'V-25678901', 'silla de ruedas'),
    ('cédula de identidad', 'V-14789456', 'movilidad reducida'),
    ('cédula de identidad', 'V-19876543', 'dieta sin gluten'),
    ('cédula de identidad', 'V-24012345', 'discapacidad auditiva'),
    ('cédula de identidad', 'V-17321098', 'movilidad reducida'),
    ('pasaporte', 'P-BR8821345', 'discapacidad visual'),
    ('pasaporte', 'P-US5512398', 'dieta vegetariana'),
    ('pasaporte', 'P-FR2209876', 'alergia alimentaria'),
    ('pasaporte', 'P-DE3390876', 'movilidad reducida');

-- Autor: Luis · RR-28, RR-29
INSERT INTO guia (num_registro_turistico, codigo_licencia, acreditacion, anios_trayectoria, tarifa_horaria, zona_asignada, contrasena, id_generador, id_validador) VALUES
    ('RNT-2301', 'LG-9001', 'Guía de turismo patrimonial', 12, 750.0, 'Distrito Capital', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 19, 1),
    ('RNT-2302', 'LG-9002', 'Guía de turismo cultural', 8, 700.0, 'Distrito Capital', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 20, 2),
    ('RNT-2410', 'LG-9010', 'Baquiano de montaña', 15, 900.0, 'Mérida', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 21, 3),
    ('RNT-2411', 'LG-9011', 'Baquiano de páramo', 10, 850.0, 'Mérida', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 22, 4),
    ('RNT-2520', 'LG-9020', 'Guía de turismo patrimonial', 9, 650.0, 'Falcón', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 23, 5),
    ('RNT-2630', 'LG-9030', 'Guía de turismo histórico', 11, 700.0, 'Bolívar', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 24, 6),
    ('RNT-2740', 'LG-9040', 'Guía de turismo histórico', 7, 650.0, 'Sucre', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 25, 7),
    ('RNT-2850', 'LG-9050', 'Guía de turismo urbano', 6, 600.0, 'Zulia', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 26, 8),
    ('RNT-2960', 'LG-9060', 'Guía de turismo religioso', 9, 600.0, 'Lara', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 33, 19),
    ('RNT-3070', 'LG-9070', 'Guía de turismo histórico', 13, 700.0, 'Carabobo', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 34, 20),
    ('RNT-3180', 'LG-9080', 'Guía de ecoturismo', 5, 650.0, 'Aragua', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 35, 21),
    ('RNT-3290', 'LG-9090', 'Guía de turismo patrimonial', 16, 600.0, 'Trujillo', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 36, 22);

-- Autor: Luis
INSERT INTO guia_especialidad (guia_registro, guia_licencia, especialidad) VALUES
    ('RNT-2301', 'LG-9001', 'historia colonial'),
    ('RNT-2301', 'LG-9001', 'patrimonio religioso'),
    ('RNT-2302', 'LG-9002', 'artes escénicas'),
    ('RNT-2302', 'LG-9002', 'museos'),
    ('RNT-2410', 'LG-9010', 'alta montaña'),
    ('RNT-2410', 'LG-9010', 'primeros auxilios'),
    ('RNT-2411', 'LG-9011', 'flora de páramo'),
    ('RNT-2411', 'LG-9011', 'senderismo'),
    ('RNT-2520', 'LG-9020', 'arquitectura colonial'),
    ('RNT-2520', 'LG-9020', 'ecoturismo'),
    ('RNT-2630', 'LG-9030', 'historia de la independencia'),
    ('RNT-2740', 'LG-9040', 'fortificaciones coloniales'),
    ('RNT-2850', 'LG-9050', 'historia del Zulia'),
    ('RNT-2850', 'LG-9050', 'gastronomía'),
    ('RNT-2960', 'LG-9060', 'patrimonio religioso'),
    ('RNT-2960', 'LG-9060', 'música larense'),
    ('RNT-3070', 'LG-9070', 'historia de la independencia'),
    ('RNT-3180', 'LG-9080', 'senderismo'),
    ('RNT-3180', 'LG-9080', 'herencia alemana'),
    ('RNT-3290', 'LG-9090', 'arquitectura colonial');

-- Autor: Luis · RR-27
INSERT INTO domina (guia_registro, guia_licencia, nombre_idioma) VALUES
    ('RNT-2301', 'LG-9001', 'español'),
    ('RNT-2301', 'LG-9001', 'inglés'),
    ('RNT-2302', 'LG-9002', 'español'),
    ('RNT-2302', 'LG-9002', 'francés'),
    ('RNT-2410', 'LG-9010', 'español'),
    ('RNT-2410', 'LG-9010', 'inglés'),
    ('RNT-2410', 'LG-9010', 'alemán'),
    ('RNT-2411', 'LG-9011', 'español'),
    ('RNT-2411', 'LG-9011', 'inglés'),
    ('RNT-2520', 'LG-9020', 'español'),
    ('RNT-2520', 'LG-9020', 'portugués'),
    ('RNT-2630', 'LG-9030', 'español'),
    ('RNT-2630', 'LG-9030', 'inglés'),
    ('RNT-2740', 'LG-9040', 'español'),
    ('RNT-2740', 'LG-9040', 'italiano'),
    ('RNT-2850', 'LG-9050', 'español'),
    ('RNT-2850', 'LG-9050', 'inglés'),
    ('RNT-2850', 'LG-9050', 'wayuunaiki'),
    ('RNT-2960', 'LG-9060', 'español'),
    ('RNT-2960', 'LG-9060', 'italiano'),
    ('RNT-3070', 'LG-9070', 'español'),
    ('RNT-3070', 'LG-9070', 'inglés'),
    ('RNT-3180', 'LG-9080', 'español'),
    ('RNT-3180', 'LG-9080', 'alemán'),
    ('RNT-3290', 'LG-9090', 'español'),
    ('RNT-3290', 'LG-9090', 'mandarín');

-- Autor: Luis · RR-05, RR-25, RR-29, RR-37
INSERT INTO comercio (rif, razon_social, categoria_comercial, aforo, permiso_sanitario, latitud, longitud, elevacion, hora_apertura, hora_cierre, cuenta_bancaria, contrasena, id_validador) VALUES
    ('J-30456721-0', 'Posada Los Médanos de Coro, C.A.', 'alojamiento', 40, 'PS-FAL-0451', 11.4045, -69.672, 15, '00:00', '23:59', '01340123450012345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 9),
    ('J-30567832-1', 'Restaurante El Tizón Andino, C.A.', 'restaurante', 80, 'PS-MER-0782', 8.5911, -71.1558, 1630, '11:00', '22:00', '01340123450022345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 10),
    ('J-30678943-2', 'Mukumbarí Aventura, C.A.', 'operador turístico', 120, 'PS-MER-0913', 8.5953, -71.1467, 1577, '07:00', '17:00', '01340123450032345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 11),
    ('J-30789054-3', 'Chocolates de Río Caribe, C.A.', 'artesanía y gastronomía', 30, 'PS-SUC-1024', 10.7011, -63.1074, 15, '08:00', '18:00', '01340123450042345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 12),
    ('J-30890165-4', 'Café Ávila Caracas, C.A.', 'cafetería', 50, 'PS-DC-1135', 10.5063, -66.9136, 915, '07:00', '20:00', '01340123450052345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 13),
    ('J-30901276-5', 'Cacao Paria Experiencias, C.A.', 'operador turístico', 25, 'PS-SUC-1246', 10.67, -63.24, 30, '08:00', '17:00', '01340123450062345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 14),
    ('J-31012387-6', 'Lancha Taxi Morrocoy, C.A.', 'transporte acuático', 60, 'PS-FAL-1357', 10.793, -68.317, 1, '07:00', '17:00', '01340123450072345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 15),
    ('J-31123498-7', 'Casa del Maracucho, C.A.', 'restaurante', 70, 'PS-ZUL-1468', 10.641, -71.6125, 6, '10:00', '22:00', '01340123450082345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 16),
    ('J-31234509-8', 'Margarita Patrimonio Tours, C.A.', 'operador turístico', 45, 'PS-NES-1579', 11.03, -63.862, 100, '08:00', '18:00', '01340123450092345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 17),
    ('J-31345610-9', 'Gran Sabana Expediciones, C.A.', 'operador turístico', 35, 'PS-BOL-1680', 4.6, -61.11, 910, '06:00', '18:00', '01340123450102345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 18),
    ('J-31456721-0', 'Posada Jardines de la Colonia, C.A.', 'alojamiento', 36, 'PS-ARA-1791', 10.4101, -67.2886, 1790, '00:00', '23:59', '01340123450112345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 23),
    ('J-31567832-1', 'Sabores de Lara, C.A.', 'restaurante', 90, 'PS-LAR-1802', 10.0668, -69.3179, 565, '10:00', '22:00', '01340123450122345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 24),
    ('J-31678943-2', 'Valencia Histórica Tours, C.A.', 'operador turístico', 40, 'PS-CAR-1913', 10.1801, -68.0035, 480, '08:00', '18:00', '01340123450132345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 25),
    ('J-31789054-3', 'Dulcería Trujillana, C.A.', 'artesanía y gastronomía', 20, 'PS-TRU-2024', 9.3665, -70.4336, 800, '08:00', '18:00', '01340123450142345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 26),
    ('J-31890165-4', 'Choroní Aventura, C.A.', 'operador turístico', 30, 'PS-ARA-2135', 10.2905, -67.6028, 460, '06:00', '18:00', '01340123450152345678', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 27);

-- Autor: Luis · RR-26, RR-28
INSERT INTO institucion (rif_institucional, denominacion_oficial, nivel_territorial, enlace_primer_nombre, enlace_segundo_nombre, enlace_primer_apellido, enlace_segundo_apellido, decreto_adscripcion, contrasena, id_generador) VALUES
    ('G-20000101-0', 'Instituto del Patrimonio Cultural', 'nacional', 'Raquel', NULL, 'Domínguez', 'Peña', 'Decreto 1.234 G.O. 38.500', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 27),
    ('G-20000202-1', 'Ministerio del Poder Popular para el Turismo', 'nacional', 'Héctor', 'Manuel', 'Linares', 'Soto', 'Decreto 2.345 G.O. 39.101', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 28),
    ('G-20000303-2', 'Instituto Nacional de Parques', 'nacional', 'Ana', 'Lucía', 'Barrios', NULL, 'Decreto 3.456 G.O. 36.292', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 29),
    ('G-20000404-3', 'Alcaldía del Municipio Libertador (Mérida)', 'municipal', 'Pedro', NULL, 'Ramos', 'Uzcátegui', 'Gaceta Municipal 2024-17', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 30),
    ('G-20000505-4', 'Gobernación del Estado Falcón', 'estadal', 'Marisol', NULL, 'Medina', 'Chirino', 'Gaceta del Estado 2025-03', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 31),
    ('G-20000606-5', 'Instituto de Vialidad y Mantenimiento del Zulia', 'estadal', 'Oswaldo', 'José', 'Parra', 'Finol', 'Gaceta del Estado 2024-41', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 32),
    ('G-20000707-6', 'Alcaldía del Municipio Iribarren', 'municipal', 'Carmen', 'Elena', 'Yépez', 'Colmenárez', 'Gaceta Municipal 2025-08', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 37),
    ('G-20000808-7', 'Gobernación del Estado Carabobo', 'estadal', 'Rafael', NULL, 'Guevara', 'Lugo', 'Gaceta del Estado 2024-22', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 38),
    ('G-20000909-8', 'Alcaldía del Municipio Tovar', 'municipal', 'Klaus', NULL, 'Breidenbach', NULL, 'Gaceta Municipal 2025-02', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 39),
    ('G-20001010-9', 'Corporación Trujillana de Turismo', 'estadal', 'Nelly', 'Josefina', 'Briceño', 'Araujo', 'Gaceta del Estado 2023-35', 'sha256$8f37836237d66daff7fdcab37a715c88f2050c271da675c8265f76c703a13b9d', 40);

-- Autor: Luis
INSERT INTO servicio (rif_comercio, nombre, tipologia) VALUES
    ('J-30456721-0', 'Alojamiento con desayuno', 'alojamiento'),
    ('J-30456721-0', 'Traslado a Los Médanos', 'transporte especializado'),
    ('J-30567832-1', 'Menú andino', 'gastronomía'),
    ('J-30567832-1', 'Taller de cocina andina', 'actividad'),
    ('J-30678943-2', 'Entrada al Teleférico Mukumbarí', 'entrada a recinto pagado'),
    ('J-30678943-2', 'Equipo de montaña', 'alquiler'),
    ('J-30789054-3', 'Visita guiada a la fábrica', 'actividad'),
    ('J-30789054-3', 'Degustación de cacao', 'gastronomía'),
    ('J-30890165-4', 'Desayuno criollo', 'gastronomía'),
    ('J-30901276-5', 'Ruta de la hacienda', 'actividad'),
    ('J-30901276-5', 'Taller de chocolatería', 'actividad'),
    ('J-31012387-6', 'Traslado en lancha a cayos', 'transporte especializado'),
    ('J-31123498-7', 'Menú zuliano', 'gastronomía'),
    ('J-31234509-8', 'Traslado entre castillos', 'transporte especializado'),
    ('J-31234509-8', 'Entrada a recinto del Castillo', 'entrada a recinto pagado'),
    ('J-31345610-9', 'Expedición a Quebrada de Jaspe', 'actividad'),
    ('J-31345610-9', 'Traslado en 4x4', 'transporte especializado'),
    ('J-31456721-0', 'Alojamiento con desayuno', 'alojamiento'),
    ('J-31456721-0', 'Paseo a caballo', 'actividad'),
    ('J-31567832-1', 'Menú larense', 'gastronomía'),
    ('J-31567832-1', 'Degustación de cocuy', 'gastronomía'),
    ('J-31678943-2', 'Traslado al Campo de Carabobo', 'transporte especializado'),
    ('J-31678943-2', 'Recorrido nocturno por Valencia', 'actividad'),
    ('J-31789054-3', 'Taller de dulcería criolla', 'actividad'),
    ('J-31890165-4', 'Traslado a Choroní', 'transporte especializado'),
    ('J-31890165-4', 'Equipo de senderismo', 'alquiler');

COMMIT;

-- =============================================================================
-- 3. PATRIMONIO Y REALIDAD AUMENTADA · Autor: Mauricio
-- =============================================================================
BEGIN;

-- Autor: Mauricio
INSERT INTO categoria (nombre) VALUES
    ('histórico'),
    ('religioso'),
    ('cultural'),
    ('museo'),
    ('naturaleza'),
    ('aventura'),
    ('arquitectura'),
    ('urbano'),
    ('gastronómico'),
    ('monumento'),
    ('playa');

-- Autor: Mauricio · RR-03, RR-05, RR-07
INSERT INTO hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre, latitud, longitud, elevacion, estado_operativo, libre_acceso) VALUES
    ('Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas', 10.5061, -66.9146, 920, 'disponible', TRUE),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 10.5063, -66.9144, 920, 'disponible', FALSE),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 10.5059, -66.9152, 920, 'disponible', FALSE),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Capitolio Nacional', 10.5064, -66.9137, 920, 'disponible', FALSE),
    ('Distrito Capital', 'Libertador', 'Altagracia', 'Panteón Nacional', 10.5124, -66.9109, 940, 'disponible', FALSE),
    ('Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', 10.5005, -66.9023, 900, 'disponible', FALSE),
    ('Distrito Capital', 'Libertador', 'San Bernardino', 'Quinta de Anauco', 10.519, -66.896, 960, 'disponible', FALSE),
    ('Miranda', 'Chacao', 'Chacao', 'Plaza Altamira', 10.4975, -66.8484, 920, 'disponible', TRUE),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Casco Histórico de El Hatillo', 10.427, -66.8256, 1000, 'disponible', TRUE),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Iglesia Santa Rosa de Lima de El Hatillo', 10.4268, -66.8254, 1000, 'disponible', FALSE),
    ('Miranda', 'Sucre', 'Petare', 'Casco Histórico de Petare', 10.479, -66.807, 880, 'disponible', TRUE),
    ('Mérida', 'Libertador', 'Sagrario', 'Plaza Bolívar de Mérida', 8.5896, -71.1561, 1630, 'disponible', TRUE),
    ('Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', 8.5897, -71.1552, 1630, 'disponible', FALSE),
    ('Mérida', 'Libertador', 'Milla', 'Teleférico de Mérida (Estación Barinitas)', 8.5953, -71.1467, 1577, 'disponible', FALSE),
    ('Mérida', 'Libertador', 'Milla', 'Parque Los Chorros de Milla', 8.6137, -71.1658, 1700, 'disponible', TRUE),
    ('Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají', 8.7944, -70.8317, 3600, 'disponible', FALSE),
    ('Mérida', 'Rangel', 'San Rafael', 'Capilla de Piedra de San Rafael de Mucuchíes', 8.8213, -70.9498, 3140, 'disponible', FALSE),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 11.4044, -69.673, 15, 'disponible', FALSE),
    ('Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro', 11.4048, -69.6727, 15, 'clausurado temporalmente', FALSE),
    ('Falcón', 'Miranda', 'Santa Ana', 'Museo de Arte de Coro', 11.4041, -69.6741, 15, 'disponible', FALSE),
    ('Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro', 11.4369, -69.6783, 10, 'disponible', FALSE),
    ('Falcón', 'Silva', 'Tucacas', 'Parque Nacional Morrocoy', 10.8083, -68.233, 2, 'disponible', FALSE),
    ('Bolívar', 'Heres', 'Catedral', 'Catedral de Ciudad Bolívar', 8.1281, -63.548, 55, 'disponible', FALSE),
    ('Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura', 8.1273, -63.549, 55, 'disponible', FALSE),
    ('Bolívar', 'Heres', 'Catedral', 'Paseo Orinoco', 8.1275, -63.5462, 40, 'disponible', TRUE),
    ('Bolívar', 'Heres', 'Vista Hermosa', 'Museo de Arte Moderno Jesús Soto', 8.1292, -63.547, 60, 'clausurado temporalmente', FALSE),
    ('Bolívar', 'Caroní', 'Cachamay', 'Parque Cachamay', 8.2972, -62.7542, 130, 'disponible', FALSE),
    ('Bolívar', 'Caroní', 'Unare', 'Parque La Llovizna', 8.2778, -62.7589, 120, 'disponible', FALSE),
    ('Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Salto Ángel', 5.9676, -62.5361, 979, 'disponible', FALSE),
    ('Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Quebrada de Jaspe', 4.7, -61.05, 900, 'disponible', TRUE),
    ('Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia', 10.462, -64.183, 45, 'disponible', FALSE),
    ('Sucre', 'Sucre', 'Santa Inés', 'Castillo de Santa María de la Cabeza', 10.46, -64.178, 30, 'en restauración', FALSE),
    ('Sucre', 'Sucre', 'Altagracia', 'Plaza Bolívar de Cumaná', 10.4575, -64.1749, 10, 'disponible', TRUE),
    ('Sucre', 'Sucre', 'Altagracia', 'Casa Natal del Mariscal Sucre', 10.4561, -64.1752, 10, 'disponible', FALSE),
    ('Sucre', 'Cruz Salmerón Acosta', 'Araya', 'Castillo de Santiago de León de Araya', 10.5755, -64.2594, 5, 'disponible', FALSE),
    ('Sucre', 'Bermúdez', 'Santa Rosa', 'Catedral de Santa Rosa de Lima de Carúpano', 10.6683, -63.249, 5, 'disponible', FALSE),
    ('Sucre', 'Arismendi', 'Río Caribe', 'Hacienda Bukare', 10.718, -63.095, 60, 'disponible', FALSE),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Plaza Bolívar de Maracaibo', 10.6409, -71.6123, 6, 'disponible', TRUE),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', 10.6411, -71.6129, 6, 'disponible', FALSE),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', 10.6409, -71.611, 6, 'en restauración', FALSE),
    ('Zulia', 'Maracaibo', 'Chiquinquirá', 'Basílica de Nuestra Señora de Chiquinquirá', 10.6657, -71.6227, 8, 'disponible', FALSE),
    ('Zulia', 'Maracaibo', 'Santa Lucía', 'Barrio Santa Lucía', 10.6384, -71.617, 6, 'disponible', TRUE),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Castillo de Santa Rosa de la Eminencia', 11.0319, -63.8632, 100, 'disponible', FALSE),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Catedral de La Asunción', 11.0308, -63.8625, 100, 'disponible', FALSE),
    ('Nueva Esparta', 'Maneiro', 'Pampatar', 'Castillo San Carlos de Borromeo', 10.996, -63.796, 3, 'disponible', FALSE),
    ('Nueva Esparta', 'García', 'El Valle del Espíritu Santo', 'Basílica Menor Nuestra Señora del Valle', 11.0045, -63.88, 40, 'disponible', FALSE),
    ('Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', 10.0671, -69.3183, 566, 'disponible', FALSE),
    ('Lara', 'Iribarren', 'Concepción', 'Obelisco de Barquisimeto', 10.0716, -69.3477, 590, 'disponible', TRUE),
    ('Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora', 10.0868, -69.2812, 540, 'disponible', FALSE),
    ('Carabobo', 'Valencia', 'Catedral', 'Plaza Bolívar de Valencia', 10.1806, -68.0039, 480, 'disponible', TRUE),
    ('Carabobo', 'Valencia', 'Catedral', 'Casa Páez', 10.1794, -68.0031, 480, 'disponible', FALSE),
    ('Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', 10.0037, -68.1661, 430, 'disponible', FALSE),
    ('Carabobo', 'Puerto Cabello', 'Fraternidad', 'Fortín Solano', 10.4639, -68.0182, 160, 'en restauración', FALSE),
    ('Aragua', 'Girardot', 'Las Delicias', 'Parque Nacional Henri Pittier', 10.3492, -67.6846, 1130, 'disponible', FALSE),
    ('Aragua', 'Tovar', 'Colonia Tovar', 'Casco de la Colonia Tovar', 10.4097, -67.2892, 1800, 'disponible', TRUE),
    ('Aragua', 'Tovar', 'Colonia Tovar', 'Iglesia San Martín de Tours', 10.4094, -67.2896, 1800, 'disponible', FALSE),
    ('Trujillo', 'Trujillo', 'Matriz', 'Catedral de Trujillo', 9.3667, -70.4331, 800, 'disponible', FALSE),
    ('Trujillo', 'Trujillo', 'Cristóbal Mendoza', 'Monumento a la Virgen de la Paz', 9.3131, -70.4747, 1700, 'disponible', FALSE);

-- Autor: Mauricio · RR-04
INSERT INTO horario_visita (hito_estado, hito_municipio, hito_parroquia, hito_nombre, dia_semana, hora_apertura, hora_cierre) VALUES
    ('Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 'lunes', '07:00', '18:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 'martes', '07:00', '18:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 'miércoles', '07:00', '18:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 'jueves', '07:00', '18:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 'viernes', '07:00', '18:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 'sábado', '07:00', '18:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 'domingo', '07:00', '18:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 'martes', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 'miércoles', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 'jueves', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 'viernes', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 'sábado', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 'domingo', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Capitolio Nacional', 'martes', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Capitolio Nacional', 'miércoles', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Capitolio Nacional', 'jueves', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Capitolio Nacional', 'viernes', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Altagracia', 'Panteón Nacional', 'martes', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Altagracia', 'Panteón Nacional', 'miércoles', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Altagracia', 'Panteón Nacional', 'jueves', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Altagracia', 'Panteón Nacional', 'viernes', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Altagracia', 'Panteón Nacional', 'sábado', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Altagracia', 'Panteón Nacional', 'domingo', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', 'lunes', '10:00', '18:00'),
    ('Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', 'martes', '10:00', '18:00'),
    ('Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', 'miércoles', '10:00', '18:00'),
    ('Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', 'jueves', '10:00', '18:00'),
    ('Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', 'viernes', '10:00', '18:00'),
    ('Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', 'sábado', '10:00', '18:00'),
    ('Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', 'domingo', '10:00', '18:00'),
    ('Distrito Capital', 'Libertador', 'San Bernardino', 'Quinta de Anauco', 'martes', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'San Bernardino', 'Quinta de Anauco', 'miércoles', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'San Bernardino', 'Quinta de Anauco', 'jueves', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'San Bernardino', 'Quinta de Anauco', 'viernes', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'San Bernardino', 'Quinta de Anauco', 'sábado', '09:00', '16:00'),
    ('Distrito Capital', 'Libertador', 'San Bernardino', 'Quinta de Anauco', 'domingo', '09:00', '16:00'),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Iglesia Santa Rosa de Lima de El Hatillo', 'lunes', '08:00', '17:00'),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Iglesia Santa Rosa de Lima de El Hatillo', 'martes', '08:00', '17:00'),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Iglesia Santa Rosa de Lima de El Hatillo', 'miércoles', '08:00', '17:00'),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Iglesia Santa Rosa de Lima de El Hatillo', 'jueves', '08:00', '17:00'),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Iglesia Santa Rosa de Lima de El Hatillo', 'viernes', '08:00', '17:00'),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Iglesia Santa Rosa de Lima de El Hatillo', 'sábado', '08:00', '17:00'),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Iglesia Santa Rosa de Lima de El Hatillo', 'domingo', '08:00', '17:00'),
    ('Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', 'lunes', '07:00', '19:00'),
    ('Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', 'martes', '07:00', '19:00'),
    ('Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', 'miércoles', '07:00', '19:00'),
    ('Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', 'jueves', '07:00', '19:00'),
    ('Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', 'viernes', '07:00', '19:00'),
    ('Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', 'sábado', '07:00', '19:00'),
    ('Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', 'domingo', '07:00', '19:00'),
    ('Mérida', 'Libertador', 'Milla', 'Teleférico de Mérida (Estación Barinitas)', 'miércoles', '08:00', '14:00'),
    ('Mérida', 'Libertador', 'Milla', 'Teleférico de Mérida (Estación Barinitas)', 'jueves', '08:00', '14:00'),
    ('Mérida', 'Libertador', 'Milla', 'Teleférico de Mérida (Estación Barinitas)', 'viernes', '08:00', '14:00'),
    ('Mérida', 'Libertador', 'Milla', 'Teleférico de Mérida (Estación Barinitas)', 'sábado', '08:00', '14:00'),
    ('Mérida', 'Libertador', 'Milla', 'Teleférico de Mérida (Estación Barinitas)', 'domingo', '08:00', '14:00'),
    ('Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají', 'lunes', '08:00', '16:00'),
    ('Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají', 'martes', '08:00', '16:00'),
    ('Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají', 'miércoles', '08:00', '16:00'),
    ('Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají', 'jueves', '08:00', '16:00'),
    ('Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají', 'viernes', '08:00', '16:00'),
    ('Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají', 'sábado', '08:00', '16:00'),
    ('Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají', 'domingo', '08:00', '16:00'),
    ('Mérida', 'Rangel', 'San Rafael', 'Capilla de Piedra de San Rafael de Mucuchíes', 'lunes', '09:00', '17:00'),
    ('Mérida', 'Rangel', 'San Rafael', 'Capilla de Piedra de San Rafael de Mucuchíes', 'martes', '09:00', '17:00'),
    ('Mérida', 'Rangel', 'San Rafael', 'Capilla de Piedra de San Rafael de Mucuchíes', 'miércoles', '09:00', '17:00'),
    ('Mérida', 'Rangel', 'San Rafael', 'Capilla de Piedra de San Rafael de Mucuchíes', 'jueves', '09:00', '17:00'),
    ('Mérida', 'Rangel', 'San Rafael', 'Capilla de Piedra de San Rafael de Mucuchíes', 'viernes', '09:00', '17:00'),
    ('Mérida', 'Rangel', 'San Rafael', 'Capilla de Piedra de San Rafael de Mucuchíes', 'sábado', '09:00', '17:00'),
    ('Mérida', 'Rangel', 'San Rafael', 'Capilla de Piedra de San Rafael de Mucuchíes', 'domingo', '09:00', '17:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'lunes', '08:00', '12:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'martes', '08:00', '12:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'miércoles', '08:00', '12:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'jueves', '08:00', '12:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'viernes', '08:00', '12:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'sábado', '08:00', '12:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'domingo', '08:00', '12:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'lunes', '14:00', '18:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'martes', '14:00', '18:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'miércoles', '14:00', '18:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'jueves', '14:00', '18:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'viernes', '14:00', '18:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'sábado', '14:00', '18:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'domingo', '14:00', '18:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro', 'martes', '09:00', '16:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro', 'miércoles', '09:00', '16:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro', 'jueves', '09:00', '16:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro', 'viernes', '09:00', '16:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro', 'sábado', '09:00', '16:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro', 'domingo', '09:00', '16:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Museo de Arte de Coro', 'martes', '09:00', '16:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Museo de Arte de Coro', 'miércoles', '09:00', '16:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Museo de Arte de Coro', 'jueves', '09:00', '16:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Museo de Arte de Coro', 'viernes', '09:00', '16:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Museo de Arte de Coro', 'sábado', '09:00', '16:00'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Museo de Arte de Coro', 'domingo', '09:00', '16:00'),
    ('Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro', 'lunes', '08:00', '17:00'),
    ('Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro', 'martes', '08:00', '17:00'),
    ('Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro', 'miércoles', '08:00', '17:00'),
    ('Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro', 'jueves', '08:00', '17:00'),
    ('Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro', 'viernes', '08:00', '17:00'),
    ('Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro', 'sábado', '08:00', '17:00'),
    ('Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro', 'domingo', '08:00', '17:00'),
    ('Falcón', 'Silva', 'Tucacas', 'Parque Nacional Morrocoy', 'lunes', '07:00', '18:00'),
    ('Falcón', 'Silva', 'Tucacas', 'Parque Nacional Morrocoy', 'martes', '07:00', '18:00'),
    ('Falcón', 'Silva', 'Tucacas', 'Parque Nacional Morrocoy', 'miércoles', '07:00', '18:00'),
    ('Falcón', 'Silva', 'Tucacas', 'Parque Nacional Morrocoy', 'jueves', '07:00', '18:00'),
    ('Falcón', 'Silva', 'Tucacas', 'Parque Nacional Morrocoy', 'viernes', '07:00', '18:00'),
    ('Falcón', 'Silva', 'Tucacas', 'Parque Nacional Morrocoy', 'sábado', '07:00', '18:00'),
    ('Falcón', 'Silva', 'Tucacas', 'Parque Nacional Morrocoy', 'domingo', '07:00', '18:00'),
    ('Bolívar', 'Heres', 'Catedral', 'Catedral de Ciudad Bolívar', 'lunes', '07:00', '12:00'),
    ('Bolívar', 'Heres', 'Catedral', 'Catedral de Ciudad Bolívar', 'martes', '07:00', '12:00'),
    ('Bolívar', 'Heres', 'Catedral', 'Catedral de Ciudad Bolívar', 'miércoles', '07:00', '12:00'),
    ('Bolívar', 'Heres', 'Catedral', 'Catedral de Ciudad Bolívar', 'jueves', '07:00', '12:00'),
    ('Bolívar', 'Heres', 'Catedral', 'Catedral de Ciudad Bolívar', 'viernes', '07:00', '12:00'),
    ('Bolívar', 'Heres', 'Catedral', 'Catedral de Ciudad Bolívar', 'sábado', '07:00', '12:00'),
    ('Bolívar', 'Heres', 'Catedral', 'Catedral de Ciudad Bolívar', 'domingo', '07:00', '12:00'),
    ('Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura', 'martes', '09:00', '16:00'),
    ('Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura', 'miércoles', '09:00', '16:00'),
    ('Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura', 'jueves', '09:00', '16:00'),
    ('Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura', 'viernes', '09:00', '16:00'),
    ('Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura', 'sábado', '09:00', '16:00'),
    ('Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura', 'domingo', '09:00', '16:00'),
    ('Bolívar', 'Heres', 'Vista Hermosa', 'Museo de Arte Moderno Jesús Soto', 'martes', '09:00', '17:00'),
    ('Bolívar', 'Heres', 'Vista Hermosa', 'Museo de Arte Moderno Jesús Soto', 'miércoles', '09:00', '17:00'),
    ('Bolívar', 'Heres', 'Vista Hermosa', 'Museo de Arte Moderno Jesús Soto', 'jueves', '09:00', '17:00'),
    ('Bolívar', 'Heres', 'Vista Hermosa', 'Museo de Arte Moderno Jesús Soto', 'viernes', '09:00', '17:00'),
    ('Bolívar', 'Heres', 'Vista Hermosa', 'Museo de Arte Moderno Jesús Soto', 'sábado', '09:00', '17:00'),
    ('Bolívar', 'Heres', 'Vista Hermosa', 'Museo de Arte Moderno Jesús Soto', 'domingo', '09:00', '17:00'),
    ('Bolívar', 'Caroní', 'Cachamay', 'Parque Cachamay', 'lunes', '08:00', '18:00'),
    ('Bolívar', 'Caroní', 'Cachamay', 'Parque Cachamay', 'martes', '08:00', '18:00'),
    ('Bolívar', 'Caroní', 'Cachamay', 'Parque Cachamay', 'miércoles', '08:00', '18:00'),
    ('Bolívar', 'Caroní', 'Cachamay', 'Parque Cachamay', 'jueves', '08:00', '18:00'),
    ('Bolívar', 'Caroní', 'Cachamay', 'Parque Cachamay', 'viernes', '08:00', '18:00'),
    ('Bolívar', 'Caroní', 'Cachamay', 'Parque Cachamay', 'sábado', '08:00', '18:00'),
    ('Bolívar', 'Caroní', 'Cachamay', 'Parque Cachamay', 'domingo', '08:00', '18:00'),
    ('Bolívar', 'Caroní', 'Unare', 'Parque La Llovizna', 'lunes', '08:00', '17:00'),
    ('Bolívar', 'Caroní', 'Unare', 'Parque La Llovizna', 'martes', '08:00', '17:00'),
    ('Bolívar', 'Caroní', 'Unare', 'Parque La Llovizna', 'miércoles', '08:00', '17:00'),
    ('Bolívar', 'Caroní', 'Unare', 'Parque La Llovizna', 'jueves', '08:00', '17:00'),
    ('Bolívar', 'Caroní', 'Unare', 'Parque La Llovizna', 'viernes', '08:00', '17:00'),
    ('Bolívar', 'Caroní', 'Unare', 'Parque La Llovizna', 'sábado', '08:00', '17:00'),
    ('Bolívar', 'Caroní', 'Unare', 'Parque La Llovizna', 'domingo', '08:00', '17:00'),
    ('Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Salto Ángel', 'lunes', '06:00', '18:00'),
    ('Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Salto Ángel', 'martes', '06:00', '18:00'),
    ('Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Salto Ángel', 'miércoles', '06:00', '18:00'),
    ('Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Salto Ángel', 'jueves', '06:00', '18:00'),
    ('Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Salto Ángel', 'viernes', '06:00', '18:00'),
    ('Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Salto Ángel', 'sábado', '06:00', '18:00'),
    ('Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Salto Ángel', 'domingo', '06:00', '18:00'),
    ('Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia', 'martes', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia', 'miércoles', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia', 'jueves', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia', 'viernes', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia', 'sábado', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia', 'domingo', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Santa Inés', 'Castillo de Santa María de la Cabeza', 'martes', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Santa Inés', 'Castillo de Santa María de la Cabeza', 'miércoles', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Santa Inés', 'Castillo de Santa María de la Cabeza', 'jueves', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Santa Inés', 'Castillo de Santa María de la Cabeza', 'viernes', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Santa Inés', 'Castillo de Santa María de la Cabeza', 'sábado', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Santa Inés', 'Castillo de Santa María de la Cabeza', 'domingo', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Altagracia', 'Casa Natal del Mariscal Sucre', 'martes', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Altagracia', 'Casa Natal del Mariscal Sucre', 'miércoles', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Altagracia', 'Casa Natal del Mariscal Sucre', 'jueves', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Altagracia', 'Casa Natal del Mariscal Sucre', 'viernes', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Altagracia', 'Casa Natal del Mariscal Sucre', 'sábado', '09:00', '16:00'),
    ('Sucre', 'Sucre', 'Altagracia', 'Casa Natal del Mariscal Sucre', 'domingo', '09:00', '16:00'),
    ('Sucre', 'Cruz Salmerón Acosta', 'Araya', 'Castillo de Santiago de León de Araya', 'lunes', '08:00', '16:00'),
    ('Sucre', 'Cruz Salmerón Acosta', 'Araya', 'Castillo de Santiago de León de Araya', 'martes', '08:00', '16:00'),
    ('Sucre', 'Cruz Salmerón Acosta', 'Araya', 'Castillo de Santiago de León de Araya', 'miércoles', '08:00', '16:00'),
    ('Sucre', 'Cruz Salmerón Acosta', 'Araya', 'Castillo de Santiago de León de Araya', 'jueves', '08:00', '16:00'),
    ('Sucre', 'Cruz Salmerón Acosta', 'Araya', 'Castillo de Santiago de León de Araya', 'viernes', '08:00', '16:00'),
    ('Sucre', 'Cruz Salmerón Acosta', 'Araya', 'Castillo de Santiago de León de Araya', 'sábado', '08:00', '16:00'),
    ('Sucre', 'Cruz Salmerón Acosta', 'Araya', 'Castillo de Santiago de León de Araya', 'domingo', '08:00', '16:00'),
    ('Sucre', 'Bermúdez', 'Santa Rosa', 'Catedral de Santa Rosa de Lima de Carúpano', 'lunes', '07:00', '12:00'),
    ('Sucre', 'Bermúdez', 'Santa Rosa', 'Catedral de Santa Rosa de Lima de Carúpano', 'martes', '07:00', '12:00'),
    ('Sucre', 'Bermúdez', 'Santa Rosa', 'Catedral de Santa Rosa de Lima de Carúpano', 'miércoles', '07:00', '12:00'),
    ('Sucre', 'Bermúdez', 'Santa Rosa', 'Catedral de Santa Rosa de Lima de Carúpano', 'jueves', '07:00', '12:00'),
    ('Sucre', 'Bermúdez', 'Santa Rosa', 'Catedral de Santa Rosa de Lima de Carúpano', 'viernes', '07:00', '12:00'),
    ('Sucre', 'Bermúdez', 'Santa Rosa', 'Catedral de Santa Rosa de Lima de Carúpano', 'sábado', '07:00', '12:00'),
    ('Sucre', 'Bermúdez', 'Santa Rosa', 'Catedral de Santa Rosa de Lima de Carúpano', 'domingo', '07:00', '12:00'),
    ('Sucre', 'Arismendi', 'Río Caribe', 'Hacienda Bukare', 'martes', '09:00', '16:00'),
    ('Sucre', 'Arismendi', 'Río Caribe', 'Hacienda Bukare', 'miércoles', '09:00', '16:00'),
    ('Sucre', 'Arismendi', 'Río Caribe', 'Hacienda Bukare', 'jueves', '09:00', '16:00'),
    ('Sucre', 'Arismendi', 'Río Caribe', 'Hacienda Bukare', 'viernes', '09:00', '16:00'),
    ('Sucre', 'Arismendi', 'Río Caribe', 'Hacienda Bukare', 'sábado', '09:00', '16:00'),
    ('Sucre', 'Arismendi', 'Río Caribe', 'Hacienda Bukare', 'domingo', '09:00', '16:00'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', 'lunes', '07:00', '12:00'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', 'martes', '07:00', '12:00'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', 'miércoles', '07:00', '12:00'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', 'jueves', '07:00', '12:00'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', 'viernes', '07:00', '12:00'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', 'sábado', '07:00', '12:00'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', 'domingo', '07:00', '12:00'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', 'martes', '10:00', '17:00'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', 'miércoles', '10:00', '17:00'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', 'jueves', '10:00', '17:00'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', 'viernes', '10:00', '17:00'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', 'sábado', '10:00', '17:00'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', 'domingo', '10:00', '17:00'),
    ('Zulia', 'Maracaibo', 'Chiquinquirá', 'Basílica de Nuestra Señora de Chiquinquirá', 'lunes', '06:00', '18:00'),
    ('Zulia', 'Maracaibo', 'Chiquinquirá', 'Basílica de Nuestra Señora de Chiquinquirá', 'martes', '06:00', '18:00'),
    ('Zulia', 'Maracaibo', 'Chiquinquirá', 'Basílica de Nuestra Señora de Chiquinquirá', 'miércoles', '06:00', '18:00'),
    ('Zulia', 'Maracaibo', 'Chiquinquirá', 'Basílica de Nuestra Señora de Chiquinquirá', 'jueves', '06:00', '18:00'),
    ('Zulia', 'Maracaibo', 'Chiquinquirá', 'Basílica de Nuestra Señora de Chiquinquirá', 'viernes', '06:00', '18:00'),
    ('Zulia', 'Maracaibo', 'Chiquinquirá', 'Basílica de Nuestra Señora de Chiquinquirá', 'sábado', '06:00', '18:00'),
    ('Zulia', 'Maracaibo', 'Chiquinquirá', 'Basílica de Nuestra Señora de Chiquinquirá', 'domingo', '06:00', '18:00'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Castillo de Santa Rosa de la Eminencia', 'martes', '09:00', '16:00'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Castillo de Santa Rosa de la Eminencia', 'miércoles', '09:00', '16:00'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Castillo de Santa Rosa de la Eminencia', 'jueves', '09:00', '16:00'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Castillo de Santa Rosa de la Eminencia', 'viernes', '09:00', '16:00'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Castillo de Santa Rosa de la Eminencia', 'sábado', '09:00', '16:00'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Castillo de Santa Rosa de la Eminencia', 'domingo', '09:00', '16:00'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Catedral de La Asunción', 'lunes', '07:00', '12:00'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Catedral de La Asunción', 'martes', '07:00', '12:00'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Catedral de La Asunción', 'miércoles', '07:00', '12:00'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Catedral de La Asunción', 'jueves', '07:00', '12:00'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Catedral de La Asunción', 'viernes', '07:00', '12:00'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Catedral de La Asunción', 'sábado', '07:00', '12:00'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Catedral de La Asunción', 'domingo', '07:00', '12:00'),
    ('Nueva Esparta', 'Maneiro', 'Pampatar', 'Castillo San Carlos de Borromeo', 'martes', '09:00', '16:00'),
    ('Nueva Esparta', 'Maneiro', 'Pampatar', 'Castillo San Carlos de Borromeo', 'miércoles', '09:00', '16:00'),
    ('Nueva Esparta', 'Maneiro', 'Pampatar', 'Castillo San Carlos de Borromeo', 'jueves', '09:00', '16:00'),
    ('Nueva Esparta', 'Maneiro', 'Pampatar', 'Castillo San Carlos de Borromeo', 'viernes', '09:00', '16:00'),
    ('Nueva Esparta', 'Maneiro', 'Pampatar', 'Castillo San Carlos de Borromeo', 'sábado', '09:00', '16:00'),
    ('Nueva Esparta', 'Maneiro', 'Pampatar', 'Castillo San Carlos de Borromeo', 'domingo', '09:00', '16:00'),
    ('Nueva Esparta', 'García', 'El Valle del Espíritu Santo', 'Basílica Menor Nuestra Señora del Valle', 'lunes', '07:00', '18:00'),
    ('Nueva Esparta', 'García', 'El Valle del Espíritu Santo', 'Basílica Menor Nuestra Señora del Valle', 'martes', '07:00', '18:00'),
    ('Nueva Esparta', 'García', 'El Valle del Espíritu Santo', 'Basílica Menor Nuestra Señora del Valle', 'miércoles', '07:00', '18:00'),
    ('Nueva Esparta', 'García', 'El Valle del Espíritu Santo', 'Basílica Menor Nuestra Señora del Valle', 'jueves', '07:00', '18:00'),
    ('Nueva Esparta', 'García', 'El Valle del Espíritu Santo', 'Basílica Menor Nuestra Señora del Valle', 'viernes', '07:00', '18:00'),
    ('Nueva Esparta', 'García', 'El Valle del Espíritu Santo', 'Basílica Menor Nuestra Señora del Valle', 'sábado', '07:00', '18:00'),
    ('Nueva Esparta', 'García', 'El Valle del Espíritu Santo', 'Basílica Menor Nuestra Señora del Valle', 'domingo', '07:00', '18:00'),
    ('Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', 'lunes', '07:00', '18:00'),
    ('Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', 'martes', '07:00', '18:00'),
    ('Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', 'miércoles', '07:00', '18:00'),
    ('Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', 'jueves', '07:00', '18:00'),
    ('Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', 'viernes', '07:00', '18:00'),
    ('Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', 'sábado', '07:00', '18:00'),
    ('Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', 'domingo', '07:00', '18:00'),
    ('Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora', 'lunes', '06:00', '18:00'),
    ('Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora', 'martes', '06:00', '18:00'),
    ('Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora', 'miércoles', '06:00', '18:00'),
    ('Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora', 'jueves', '06:00', '18:00'),
    ('Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora', 'viernes', '06:00', '18:00'),
    ('Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora', 'sábado', '06:00', '18:00'),
    ('Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora', 'domingo', '06:00', '18:00'),
    ('Carabobo', 'Valencia', 'Catedral', 'Casa Páez', 'martes', '09:00', '16:00'),
    ('Carabobo', 'Valencia', 'Catedral', 'Casa Páez', 'miércoles', '09:00', '16:00'),
    ('Carabobo', 'Valencia', 'Catedral', 'Casa Páez', 'jueves', '09:00', '16:00'),
    ('Carabobo', 'Valencia', 'Catedral', 'Casa Páez', 'viernes', '09:00', '16:00'),
    ('Carabobo', 'Valencia', 'Catedral', 'Casa Páez', 'sábado', '09:00', '16:00'),
    ('Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', 'lunes', '08:00', '17:00'),
    ('Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', 'martes', '08:00', '17:00'),
    ('Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', 'miércoles', '08:00', '17:00'),
    ('Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', 'jueves', '08:00', '17:00'),
    ('Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', 'viernes', '08:00', '17:00'),
    ('Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', 'sábado', '08:00', '17:00'),
    ('Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', 'domingo', '08:00', '17:00'),
    ('Aragua', 'Girardot', 'Las Delicias', 'Parque Nacional Henri Pittier', 'lunes', '07:00', '16:00'),
    ('Aragua', 'Girardot', 'Las Delicias', 'Parque Nacional Henri Pittier', 'martes', '07:00', '16:00'),
    ('Aragua', 'Girardot', 'Las Delicias', 'Parque Nacional Henri Pittier', 'miércoles', '07:00', '16:00'),
    ('Aragua', 'Girardot', 'Las Delicias', 'Parque Nacional Henri Pittier', 'jueves', '07:00', '16:00'),
    ('Aragua', 'Girardot', 'Las Delicias', 'Parque Nacional Henri Pittier', 'viernes', '07:00', '16:00'),
    ('Aragua', 'Girardot', 'Las Delicias', 'Parque Nacional Henri Pittier', 'sábado', '07:00', '16:00'),
    ('Aragua', 'Girardot', 'Las Delicias', 'Parque Nacional Henri Pittier', 'domingo', '07:00', '16:00'),
    ('Aragua', 'Tovar', 'Colonia Tovar', 'Iglesia San Martín de Tours', 'martes', '09:00', '17:00'),
    ('Aragua', 'Tovar', 'Colonia Tovar', 'Iglesia San Martín de Tours', 'miércoles', '09:00', '17:00'),
    ('Aragua', 'Tovar', 'Colonia Tovar', 'Iglesia San Martín de Tours', 'jueves', '09:00', '17:00'),
    ('Aragua', 'Tovar', 'Colonia Tovar', 'Iglesia San Martín de Tours', 'viernes', '09:00', '17:00'),
    ('Aragua', 'Tovar', 'Colonia Tovar', 'Iglesia San Martín de Tours', 'sábado', '09:00', '17:00'),
    ('Aragua', 'Tovar', 'Colonia Tovar', 'Iglesia San Martín de Tours', 'domingo', '09:00', '17:00'),
    ('Trujillo', 'Trujillo', 'Matriz', 'Catedral de Trujillo', 'lunes', '07:00', '18:00'),
    ('Trujillo', 'Trujillo', 'Matriz', 'Catedral de Trujillo', 'martes', '07:00', '18:00'),
    ('Trujillo', 'Trujillo', 'Matriz', 'Catedral de Trujillo', 'miércoles', '07:00', '18:00'),
    ('Trujillo', 'Trujillo', 'Matriz', 'Catedral de Trujillo', 'jueves', '07:00', '18:00'),
    ('Trujillo', 'Trujillo', 'Matriz', 'Catedral de Trujillo', 'viernes', '07:00', '18:00'),
    ('Trujillo', 'Trujillo', 'Matriz', 'Catedral de Trujillo', 'sábado', '07:00', '18:00'),
    ('Trujillo', 'Trujillo', 'Matriz', 'Catedral de Trujillo', 'domingo', '07:00', '18:00'),
    ('Trujillo', 'Trujillo', 'Cristóbal Mendoza', 'Monumento a la Virgen de la Paz', 'martes', '09:00', '17:00'),
    ('Trujillo', 'Trujillo', 'Cristóbal Mendoza', 'Monumento a la Virgen de la Paz', 'miércoles', '09:00', '17:00'),
    ('Trujillo', 'Trujillo', 'Cristóbal Mendoza', 'Monumento a la Virgen de la Paz', 'jueves', '09:00', '17:00'),
    ('Trujillo', 'Trujillo', 'Cristóbal Mendoza', 'Monumento a la Virgen de la Paz', 'viernes', '09:00', '17:00'),
    ('Trujillo', 'Trujillo', 'Cristóbal Mendoza', 'Monumento a la Virgen de la Paz', 'sábado', '09:00', '17:00'),
    ('Trujillo', 'Trujillo', 'Cristóbal Mendoza', 'Monumento a la Virgen de la Paz', 'domingo', '09:00', '17:00');

-- Autor: Mauricio · RR-07
INSERT INTO clasificado_en (hito_estado, hito_municipio, hito_parroquia, hito_nombre, nombre_categoria) VALUES
    ('Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas', 'histórico'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas', 'urbano'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 'religioso'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 'histórico'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 'arquitectura'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 'histórico'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 'museo'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Capitolio Nacional', 'histórico'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Capitolio Nacional', 'arquitectura'),
    ('Distrito Capital', 'Libertador', 'Altagracia', 'Panteón Nacional', 'histórico'),
    ('Distrito Capital', 'Libertador', 'Altagracia', 'Panteón Nacional', 'museo'),
    ('Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', 'cultural'),
    ('Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', 'arquitectura'),
    ('Distrito Capital', 'Libertador', 'San Bernardino', 'Quinta de Anauco', 'museo'),
    ('Distrito Capital', 'Libertador', 'San Bernardino', 'Quinta de Anauco', 'histórico'),
    ('Distrito Capital', 'Libertador', 'San Bernardino', 'Quinta de Anauco', 'cultural'),
    ('Miranda', 'Chacao', 'Chacao', 'Plaza Altamira', 'urbano'),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Casco Histórico de El Hatillo', 'histórico'),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Casco Histórico de El Hatillo', 'urbano'),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Casco Histórico de El Hatillo', 'gastronómico'),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Iglesia Santa Rosa de Lima de El Hatillo', 'religioso'),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Iglesia Santa Rosa de Lima de El Hatillo', 'arquitectura'),
    ('Miranda', 'Sucre', 'Petare', 'Casco Histórico de Petare', 'histórico'),
    ('Miranda', 'Sucre', 'Petare', 'Casco Histórico de Petare', 'urbano'),
    ('Mérida', 'Libertador', 'Sagrario', 'Plaza Bolívar de Mérida', 'histórico'),
    ('Mérida', 'Libertador', 'Sagrario', 'Plaza Bolívar de Mérida', 'urbano'),
    ('Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', 'religioso'),
    ('Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', 'arquitectura'),
    ('Mérida', 'Libertador', 'Milla', 'Teleférico de Mérida (Estación Barinitas)', 'aventura'),
    ('Mérida', 'Libertador', 'Milla', 'Teleférico de Mérida (Estación Barinitas)', 'naturaleza'),
    ('Mérida', 'Libertador', 'Milla', 'Parque Los Chorros de Milla', 'naturaleza'),
    ('Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají', 'naturaleza'),
    ('Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají', 'aventura'),
    ('Mérida', 'Rangel', 'San Rafael', 'Capilla de Piedra de San Rafael de Mucuchíes', 'religioso'),
    ('Mérida', 'Rangel', 'San Rafael', 'Capilla de Piedra de San Rafael de Mucuchíes', 'arquitectura'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'religioso'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'histórico'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'arquitectura'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro', 'histórico'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro', 'arquitectura'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Museo de Arte de Coro', 'museo'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Museo de Arte de Coro', 'cultural'),
    ('Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro', 'naturaleza'),
    ('Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro', 'aventura'),
    ('Falcón', 'Silva', 'Tucacas', 'Parque Nacional Morrocoy', 'naturaleza'),
    ('Falcón', 'Silva', 'Tucacas', 'Parque Nacional Morrocoy', 'aventura'),
    ('Bolívar', 'Heres', 'Catedral', 'Catedral de Ciudad Bolívar', 'religioso'),
    ('Bolívar', 'Heres', 'Catedral', 'Catedral de Ciudad Bolívar', 'histórico'),
    ('Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura', 'museo'),
    ('Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura', 'histórico'),
    ('Bolívar', 'Heres', 'Catedral', 'Paseo Orinoco', 'urbano'),
    ('Bolívar', 'Heres', 'Catedral', 'Paseo Orinoco', 'histórico'),
    ('Bolívar', 'Heres', 'Vista Hermosa', 'Museo de Arte Moderno Jesús Soto', 'cultural'),
    ('Bolívar', 'Heres', 'Vista Hermosa', 'Museo de Arte Moderno Jesús Soto', 'museo'),
    ('Bolívar', 'Caroní', 'Cachamay', 'Parque Cachamay', 'naturaleza'),
    ('Bolívar', 'Caroní', 'Unare', 'Parque La Llovizna', 'naturaleza'),
    ('Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Salto Ángel', 'naturaleza'),
    ('Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Salto Ángel', 'aventura'),
    ('Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Quebrada de Jaspe', 'naturaleza'),
    ('Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia', 'histórico'),
    ('Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia', 'arquitectura'),
    ('Sucre', 'Sucre', 'Santa Inés', 'Castillo de Santa María de la Cabeza', 'histórico'),
    ('Sucre', 'Sucre', 'Santa Inés', 'Castillo de Santa María de la Cabeza', 'arquitectura'),
    ('Sucre', 'Sucre', 'Altagracia', 'Plaza Bolívar de Cumaná', 'histórico'),
    ('Sucre', 'Sucre', 'Altagracia', 'Plaza Bolívar de Cumaná', 'urbano'),
    ('Sucre', 'Sucre', 'Altagracia', 'Casa Natal del Mariscal Sucre', 'museo'),
    ('Sucre', 'Sucre', 'Altagracia', 'Casa Natal del Mariscal Sucre', 'histórico'),
    ('Sucre', 'Cruz Salmerón Acosta', 'Araya', 'Castillo de Santiago de León de Araya', 'histórico'),
    ('Sucre', 'Cruz Salmerón Acosta', 'Araya', 'Castillo de Santiago de León de Araya', 'arquitectura'),
    ('Sucre', 'Bermúdez', 'Santa Rosa', 'Catedral de Santa Rosa de Lima de Carúpano', 'religioso'),
    ('Sucre', 'Bermúdez', 'Santa Rosa', 'Catedral de Santa Rosa de Lima de Carúpano', 'arquitectura'),
    ('Sucre', 'Arismendi', 'Río Caribe', 'Hacienda Bukare', 'gastronómico'),
    ('Sucre', 'Arismendi', 'Río Caribe', 'Hacienda Bukare', 'cultural'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Plaza Bolívar de Maracaibo', 'histórico'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Plaza Bolívar de Maracaibo', 'urbano'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', 'religioso'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', 'histórico'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', 'cultural'),
    ('Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', 'arquitectura'),
    ('Zulia', 'Maracaibo', 'Chiquinquirá', 'Basílica de Nuestra Señora de Chiquinquirá', 'religioso'),
    ('Zulia', 'Maracaibo', 'Chiquinquirá', 'Basílica de Nuestra Señora de Chiquinquirá', 'arquitectura'),
    ('Zulia', 'Maracaibo', 'Santa Lucía', 'Barrio Santa Lucía', 'histórico'),
    ('Zulia', 'Maracaibo', 'Santa Lucía', 'Barrio Santa Lucía', 'urbano'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Castillo de Santa Rosa de la Eminencia', 'histórico'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Castillo de Santa Rosa de la Eminencia', 'arquitectura'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Catedral de La Asunción', 'religioso'),
    ('Nueva Esparta', 'Arismendi', 'La Asunción', 'Catedral de La Asunción', 'histórico'),
    ('Nueva Esparta', 'Maneiro', 'Pampatar', 'Castillo San Carlos de Borromeo', 'histórico'),
    ('Nueva Esparta', 'Maneiro', 'Pampatar', 'Castillo San Carlos de Borromeo', 'arquitectura'),
    ('Nueva Esparta', 'García', 'El Valle del Espíritu Santo', 'Basílica Menor Nuestra Señora del Valle', 'religioso'),
    ('Nueva Esparta', 'García', 'El Valle del Espíritu Santo', 'Basílica Menor Nuestra Señora del Valle', 'arquitectura'),
    ('Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', 'religioso'),
    ('Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', 'arquitectura'),
    ('Lara', 'Iribarren', 'Concepción', 'Obelisco de Barquisimeto', 'monumento'),
    ('Lara', 'Iribarren', 'Concepción', 'Obelisco de Barquisimeto', 'urbano'),
    ('Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora', 'religioso'),
    ('Carabobo', 'Valencia', 'Catedral', 'Plaza Bolívar de Valencia', 'histórico'),
    ('Carabobo', 'Valencia', 'Catedral', 'Plaza Bolívar de Valencia', 'urbano'),
    ('Carabobo', 'Valencia', 'Catedral', 'Casa Páez', 'museo'),
    ('Carabobo', 'Valencia', 'Catedral', 'Casa Páez', 'histórico'),
    ('Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', 'histórico'),
    ('Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', 'monumento'),
    ('Carabobo', 'Puerto Cabello', 'Fraternidad', 'Fortín Solano', 'histórico'),
    ('Carabobo', 'Puerto Cabello', 'Fraternidad', 'Fortín Solano', 'arquitectura'),
    ('Aragua', 'Girardot', 'Las Delicias', 'Parque Nacional Henri Pittier', 'naturaleza'),
    ('Aragua', 'Girardot', 'Las Delicias', 'Parque Nacional Henri Pittier', 'aventura'),
    ('Aragua', 'Tovar', 'Colonia Tovar', 'Casco de la Colonia Tovar', 'cultural'),
    ('Aragua', 'Tovar', 'Colonia Tovar', 'Casco de la Colonia Tovar', 'gastronómico'),
    ('Aragua', 'Tovar', 'Colonia Tovar', 'Iglesia San Martín de Tours', 'religioso'),
    ('Aragua', 'Tovar', 'Colonia Tovar', 'Iglesia San Martín de Tours', 'arquitectura'),
    ('Trujillo', 'Trujillo', 'Matriz', 'Catedral de Trujillo', 'religioso'),
    ('Trujillo', 'Trujillo', 'Matriz', 'Catedral de Trujillo', 'histórico'),
    ('Trujillo', 'Trujillo', 'Cristóbal Mendoza', 'Monumento a la Virgen de la Paz', 'monumento'),
    ('Trujillo', 'Trujillo', 'Cristóbal Mendoza', 'Monumento a la Virgen de la Paz', 'religioso'),
    ('Falcón', 'Silva', 'Tucacas', 'Parque Nacional Morrocoy', 'playa');

-- Autor: Mauricio · RR-06
INSERT INTO evento (nombre, fecha_inicio, fecha_fin) VALUES
    ('Aniversario de la Fundación de Caracas', '2027-07-25', '2027-07-26'),
    ('Festival de Música en el Teresa Carreño', '2026-12-10', '2026-12-20'),
    ('Feria del Sol de Mérida', '2027-02-21', '2027-02-28'),
    ('Semana Santa en Coro', '2027-03-21', '2027-03-28'),
    ('Carnaval de Carúpano', '2027-02-06', '2027-02-09'),
    ('Feria de la Chinita', '2026-11-11', '2026-11-18'),
    ('Fiestas de la Virgen del Valle', '2027-09-08', '2027-09-09'),
    ('Navidad en El Hatillo', '2026-12-01', '2027-01-06'),
    ('Festival de la Cultura Orinoquense', '2026-12-04', '2026-12-13'),
    ('Noche de Museos de Cumaná', '2026-12-18', '2026-12-18'),
    ('Procesión de la Divina Pastora', '2027-01-14', '2027-01-14'),
    ('Aniversario de la Batalla de Carabobo', '2027-06-24', '2027-06-24');

-- Autor: Mauricio · RR-08
INSERT INTO programa (hito_estado, hito_municipio, hito_parroquia, hito_nombre, nombre_evento) VALUES
    ('Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas', 'Aniversario de la Fundación de Caracas'),
    ('Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 'Aniversario de la Fundación de Caracas'),
    ('Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', 'Festival de Música en el Teresa Carreño'),
    ('Mérida', 'Libertador', 'Sagrario', 'Plaza Bolívar de Mérida', 'Feria del Sol de Mérida'),
    ('Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', 'Feria del Sol de Mérida'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 'Semana Santa en Coro'),
    ('Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro', 'Semana Santa en Coro'),
    ('Sucre', 'Bermúdez', 'Santa Rosa', 'Catedral de Santa Rosa de Lima de Carúpano', 'Carnaval de Carúpano'),
    ('Zulia', 'Maracaibo', 'Chiquinquirá', 'Basílica de Nuestra Señora de Chiquinquirá', 'Feria de la Chinita'),
    ('Nueva Esparta', 'García', 'El Valle del Espíritu Santo', 'Basílica Menor Nuestra Señora del Valle', 'Fiestas de la Virgen del Valle'),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Casco Histórico de El Hatillo', 'Navidad en El Hatillo'),
    ('Miranda', 'El Hatillo', 'El Hatillo', 'Iglesia Santa Rosa de Lima de El Hatillo', 'Navidad en El Hatillo'),
    ('Bolívar', 'Heres', 'Catedral', 'Paseo Orinoco', 'Festival de la Cultura Orinoquense'),
    ('Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura', 'Festival de la Cultura Orinoquense'),
    ('Sucre', 'Sucre', 'Altagracia', 'Casa Natal del Mariscal Sucre', 'Noche de Museos de Cumaná'),
    ('Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora', 'Procesión de la Divina Pastora'),
    ('Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', 'Procesión de la Divina Pastora'),
    ('Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', 'Aniversario de la Batalla de Carabobo');

-- Autor: Mauricio · RR-05
INSERT INTO anclaje (id_recurso_3d, latitud, longitud, altitud_suelo, azimut, inclinacion, rotacion, radio_activacion, escala, hito_estado, hito_municipio, hito_parroquia, hito_nombre) VALUES
    ('RA-CCS-PLZ-001', 10.50615, -66.91457, 920, 90.0, 0.0, 0.0, 25.0, 1.0, 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas'),
    ('RA-CCS-CAT-001', 10.50632, -66.91436, 920, 180.0, 5.0, 0.0, 30.0, 1.2, 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas'),
    ('RA-CCS-NAT-001', 10.50587, -66.91518, 920, 270.0, 0.0, 0.0, 20.0, 1.0, 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador'),
    ('RA-CCS-PAN-001', 10.51244, -66.91092, 940, 45.0, 3.0, 2.0, 35.0, 1.5, 'Distrito Capital', 'Libertador', 'Altagracia', 'Panteón Nacional'),
    ('RA-CCS-ANA-001', 10.51902, -66.89598, 960, 120.0, 0.0, 0.0, 25.0, 1.0, 'Distrito Capital', 'Libertador', 'San Bernardino', 'Quinta de Anauco'),
    ('RA-MER-CAT-001', 8.58973, -71.15522, 1630, 200.0, 4.0, 0.0, 30.0, 1.1, 'Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida'),
    ('RA-COR-CAT-001', 11.40442, -69.67297, 15, 150.0, 0.0, 0.0, 30.0, 1.0, 'Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro'),
    ('RA-COR-VEN-001', 11.40478, -69.67268, 15, 80.0, 0.0, 0.0, 20.0, 1.0, 'Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro'),
    ('RA-CBO-CON-001', 8.12733, -63.54899, 55, 310.0, 0.0, 0.0, 25.0, 1.0, 'Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura'),
    ('RA-CUM-SAE-001', 10.46204, -64.18303, 45, 60.0, 8.0, 0.0, 40.0, 2.0, 'Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia'),
    ('RA-ARA-CAS-001', 10.57555, -64.25935, 5, 20.0, 6.0, 0.0, 50.0, 2.5, 'Sucre', 'Cruz Salmerón Acosta', 'Araya', 'Castillo de Santiago de León de Araya'),
    ('RA-MCB-BAR-001', 10.64092, -71.61099, 6, 100.0, 0.0, 0.0, 20.0, 1.0, 'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt'),
    ('RA-NES-SRE-001', 11.03193, -63.86316, 100, 220.0, 5.0, 1.0, 40.0, 1.8, 'Nueva Esparta', 'Arismendi', 'La Asunción', 'Castillo de Santa Rosa de la Eminencia'),
    ('RA-NES-SCB-001', 10.99602, -63.79602, 3, 330.0, 4.0, 0.0, 45.0, 1.8, 'Nueva Esparta', 'Maneiro', 'Pampatar', 'Castillo San Carlos de Borromeo');

-- Autor: Mauricio
INSERT INTO anclaje_hipervinculo (id_recurso_3d, hipervinculo) VALUES
    ('RA-CCS-PLZ-001', 'https://rutasvenezuela.example/ra/plaza-bolivar-caracas'),
    ('RA-CCS-PLZ-001', 'https://rutasvenezuela.example/ra/plaza-bolivar-caracas/historia'),
    ('RA-CCS-CAT-001', 'https://rutasvenezuela.example/ra/catedral-caracas'),
    ('RA-CCS-NAT-001', 'https://rutasvenezuela.example/ra/casa-natal'),
    ('RA-CCS-NAT-001', 'https://rutasvenezuela.example/ra/casa-natal/linea-de-tiempo'),
    ('RA-CCS-PAN-001', 'https://rutasvenezuela.example/ra/panteon-nacional'),
    ('RA-CCS-ANA-001', 'https://rutasvenezuela.example/ra/quinta-anauco'),
    ('RA-MER-CAT-001', 'https://rutasvenezuela.example/ra/catedral-merida'),
    ('RA-COR-CAT-001', 'https://rutasvenezuela.example/ra/catedral-coro'),
    ('RA-COR-CAT-001', 'https://rutasvenezuela.example/ra/catedral-coro/reconstruccion-1583'),
    ('RA-COR-VEN-001', 'https://rutasvenezuela.example/ra/ventanas-de-hierro'),
    ('RA-CBO-CON-001', 'https://rutasvenezuela.example/ra/congreso-angostura'),
    ('RA-CUM-SAE-001', 'https://rutasvenezuela.example/ra/castillo-san-antonio'),
    ('RA-ARA-CAS-001', 'https://rutasvenezuela.example/ra/castillo-araya'),
    ('RA-ARA-CAS-001', 'https://rutasvenezuela.example/ra/castillo-araya/salinas'),
    ('RA-MCB-BAR-001', 'https://rutasvenezuela.example/ra/teatro-baralt'),
    ('RA-NES-SRE-001', 'https://rutasvenezuela.example/ra/castillo-santa-rosa'),
    ('RA-NES-SCB-001', 'https://rutasvenezuela.example/ra/castillo-san-carlos');

COMMIT;

-- =============================================================================
-- 4. RED DE MOVILIDAD Y RUTAS · Autor: Carlota
-- =============================================================================
BEGIN;

-- Autor: Carlota
INSERT INTO modalidad (nombre) VALUES
    ('a pie'),
    ('bicicleta'),
    ('metro'),
    ('autobús'),
    ('teleférico'),
    ('lancha'),
    ('taxi'),
    ('vehículo adaptado'),
    ('caballo'),
    ('vehículo 4x4');

-- Autor: Carlota · RR-10, RR-12
INSERT INTO via (nombre_estado, nombre_municipio, nombre, tipo_via, condicion_terreno, estado_habilitacion) VALUES
    ('Distrito Capital', 'Libertador', 'Av. Urdaneta', 'avenida', 'asfalto', 'habilitada'),
    ('Distrito Capital', 'Libertador', 'Av. Universidad', 'avenida', 'asfalto', 'habilitada'),
    ('Distrito Capital', 'Libertador', 'Av. Bolívar', 'avenida', 'asfalto', 'habilitada'),
    ('Distrito Capital', 'Libertador', 'Bulevar de Sabana Grande', 'bulevar', 'adoquín', 'habilitada'),
    ('Distrito Capital', 'Libertador', 'Av. Lecuna', 'avenida', 'asfalto', 'habilitada'),
    ('Distrito Capital', 'Libertador', 'Línea 1 del Metro de Caracas', 'línea de metro', 'subterráneo', 'habilitada'),
    ('Miranda', 'Chacao', 'Av. Francisco de Miranda', 'avenida', 'asfalto', 'habilitada'),
    ('Miranda', 'El Hatillo', 'Calle Bolívar de El Hatillo', 'calle', 'empedrado', 'habilitada'),
    ('Miranda', 'Sucre', 'Calle Real de Petare', 'calle', 'asfalto', 'habilitada'),
    ('Mérida', 'Libertador', 'Av. Las Américas', 'avenida', 'asfalto', 'habilitada'),
    ('Mérida', 'Libertador', 'Av. 4 Bolívar', 'avenida', 'asfalto', 'habilitada'),
    ('Mérida', 'Libertador', 'Calle 23 Vargas', 'calle', 'adoquín', 'cierre total por mantenimiento'),
    ('Mérida', 'Libertador', 'Sendero Sierra Nevada', 'sendero', 'tierra', 'habilitada'),
    ('Mérida', 'Libertador', 'Línea del Teleférico Mukumbarí', 'línea de cable', 'aérea', 'habilitada'),
    ('Mérida', 'Rangel', 'Carretera Trasandina', 'carretera', 'asfalto', 'habilitada'),
    ('Falcón', 'Miranda', 'Calle Zamora', 'calle', 'adoquín', 'habilitada'),
    ('Falcón', 'Miranda', 'Calle Colón', 'calle', 'adoquín', 'habilitada'),
    ('Falcón', 'Miranda', 'Av. Los Médanos', 'avenida', 'asfalto', 'habilitada'),
    ('Falcón', 'Silva', 'Muelle de Tucacas', 'muelle', 'concreto', 'habilitada'),
    ('Bolívar', 'Heres', 'Paseo Orinoco', 'paseo', 'concreto', 'habilitada'),
    ('Bolívar', 'Heres', 'Av. Germania', 'avenida', 'asfalto', 'habilitada'),
    ('Bolívar', 'Gran Sabana', 'Carretera Troncal 10', 'carretera', 'asfalto', 'habilitada'),
    ('Sucre', 'Sucre', 'Av. Perimetral', 'avenida', 'asfalto', 'cierre total por mantenimiento'),
    ('Sucre', 'Sucre', 'Av. Humboldt', 'avenida', 'asfalto', 'habilitada'),
    ('Sucre', 'Bermúdez', 'Carretera Carúpano - Río Caribe', 'carretera', 'asfalto', 'habilitada'),
    ('Zulia', 'Maracaibo', 'Av. 5 de Julio', 'avenida', 'asfalto', 'habilitada'),
    ('Zulia', 'Maracaibo', 'Calle Carabobo', 'calle', 'adoquín', 'habilitada'),
    ('Nueva Esparta', 'Arismendi', 'Av. Principal de La Asunción', 'avenida', 'asfalto', 'habilitada'),
    ('Nueva Esparta', 'Maneiro', 'Av. Principal de Pampatar', 'avenida', 'asfalto', 'habilitada'),
    ('Lara', 'Iribarren', 'Av. 20 de Barquisimeto', 'avenida', 'asfalto', 'habilitada'),
    ('Lara', 'Iribarren', 'Av. Venezuela', 'avenida', 'asfalto', 'habilitada'),
    ('Carabobo', 'Valencia', 'Av. Bolívar Norte', 'avenida', 'asfalto', 'habilitada'),
    ('Carabobo', 'Valencia', 'Línea 1 del Metro de Valencia', 'línea de metro', 'subterráneo', 'habilitada'),
    ('Carabobo', 'Libertador', 'Autopista Campo de Carabobo', 'autopista', 'asfalto', 'habilitada'),
    ('Carabobo', 'Puerto Cabello', 'Autopista Valencia - Puerto Cabello', 'autopista', 'asfalto', 'habilitada'),
    ('Aragua', 'Tovar', 'Calle Bolívar de la Colonia Tovar', 'calle', 'adoquín', 'habilitada'),
    ('Aragua', 'Girardot', 'Carretera Maracay - Choroní', 'carretera', 'asfalto', 'habilitada'),
    ('Trujillo', 'Trujillo', 'Av. Independencia de Trujillo', 'avenida', 'asfalto', 'habilitada');

-- Autor: Carlota
INSERT INTO via_tridimensionalidad (via_estado, via_municipio, via_nombre, tridimensionalidad) VALUES
    ('Distrito Capital', 'Libertador', 'Av. Universidad', 'paso elevado'),
    ('Distrito Capital', 'Libertador', 'Av. Bolívar', 'túnel'),
    ('Distrito Capital', 'Libertador', 'Bulevar de Sabana Grande', 'pasarela peatonal'),
    ('Distrito Capital', 'Libertador', 'Av. Lecuna', 'puente'),
    ('Distrito Capital', 'Libertador', 'Línea 1 del Metro de Caracas', 'túnel'),
    ('Miranda', 'Chacao', 'Av. Francisco de Miranda', 'paso elevado'),
    ('Miranda', 'Sucre', 'Calle Real de Petare', 'escalinata'),
    ('Mérida', 'Libertador', 'Av. Las Américas', 'puente'),
    ('Mérida', 'Libertador', 'Sendero Sierra Nevada', 'desnivel pronunciado'),
    ('Mérida', 'Libertador', 'Sendero Sierra Nevada', 'escalinata'),
    ('Mérida', 'Rangel', 'Carretera Trasandina', 'paso de montaña'),
    ('Sucre', 'Sucre', 'Av. Humboldt', 'puente'),
    ('Lara', 'Iribarren', 'Av. Venezuela', 'paso elevado'),
    ('Carabobo', 'Valencia', 'Línea 1 del Metro de Valencia', 'túnel'),
    ('Carabobo', 'Puerto Cabello', 'Autopista Valencia - Puerto Cabello', 'túnel');

-- Autor: Carlota · RR-12
INSERT INTO permite (via_estado, via_municipio, via_nombre, nombre_modalidad) VALUES
    ('Distrito Capital', 'Libertador', 'Av. Urdaneta', 'a pie'),
    ('Distrito Capital', 'Libertador', 'Av. Urdaneta', 'autobús'),
    ('Distrito Capital', 'Libertador', 'Av. Urdaneta', 'taxi'),
    ('Distrito Capital', 'Libertador', 'Av. Universidad', 'a pie'),
    ('Distrito Capital', 'Libertador', 'Av. Universidad', 'autobús'),
    ('Distrito Capital', 'Libertador', 'Av. Universidad', 'taxi'),
    ('Distrito Capital', 'Libertador', 'Av. Bolívar', 'a pie'),
    ('Distrito Capital', 'Libertador', 'Av. Bolívar', 'autobús'),
    ('Distrito Capital', 'Libertador', 'Av. Bolívar', 'taxi'),
    ('Distrito Capital', 'Libertador', 'Av. Bolívar', 'vehículo adaptado'),
    ('Distrito Capital', 'Libertador', 'Bulevar de Sabana Grande', 'a pie'),
    ('Distrito Capital', 'Libertador', 'Bulevar de Sabana Grande', 'bicicleta'),
    ('Distrito Capital', 'Libertador', 'Bulevar de Sabana Grande', 'vehículo adaptado'),
    ('Distrito Capital', 'Libertador', 'Av. Lecuna', 'a pie'),
    ('Distrito Capital', 'Libertador', 'Av. Lecuna', 'autobús'),
    ('Distrito Capital', 'Libertador', 'Av. Lecuna', 'taxi'),
    ('Distrito Capital', 'Libertador', 'Línea 1 del Metro de Caracas', 'metro'),
    ('Miranda', 'Chacao', 'Av. Francisco de Miranda', 'a pie'),
    ('Miranda', 'Chacao', 'Av. Francisco de Miranda', 'bicicleta'),
    ('Miranda', 'Chacao', 'Av. Francisco de Miranda', 'autobús'),
    ('Miranda', 'Chacao', 'Av. Francisco de Miranda', 'taxi'),
    ('Miranda', 'El Hatillo', 'Calle Bolívar de El Hatillo', 'a pie'),
    ('Miranda', 'El Hatillo', 'Calle Bolívar de El Hatillo', 'bicicleta'),
    ('Miranda', 'Sucre', 'Calle Real de Petare', 'a pie'),
    ('Miranda', 'Sucre', 'Calle Real de Petare', 'autobús'),
    ('Mérida', 'Libertador', 'Av. Las Américas', 'a pie'),
    ('Mérida', 'Libertador', 'Av. Las Américas', 'bicicleta'),
    ('Mérida', 'Libertador', 'Av. Las Américas', 'autobús'),
    ('Mérida', 'Libertador', 'Av. Las Américas', 'taxi'),
    ('Mérida', 'Libertador', 'Av. 4 Bolívar', 'a pie'),
    ('Mérida', 'Libertador', 'Av. 4 Bolívar', 'autobús'),
    ('Mérida', 'Libertador', 'Av. 4 Bolívar', 'taxi'),
    ('Mérida', 'Libertador', 'Calle 23 Vargas', 'a pie'),
    ('Mérida', 'Libertador', 'Sendero Sierra Nevada', 'a pie'),
    ('Mérida', 'Libertador', 'Línea del Teleférico Mukumbarí', 'teleférico'),
    ('Mérida', 'Rangel', 'Carretera Trasandina', 'bicicleta'),
    ('Mérida', 'Rangel', 'Carretera Trasandina', 'autobús'),
    ('Mérida', 'Rangel', 'Carretera Trasandina', 'taxi'),
    ('Falcón', 'Miranda', 'Calle Zamora', 'a pie'),
    ('Falcón', 'Miranda', 'Calle Zamora', 'bicicleta'),
    ('Falcón', 'Miranda', 'Calle Zamora', 'taxi'),
    ('Falcón', 'Miranda', 'Calle Colón', 'a pie'),
    ('Falcón', 'Miranda', 'Calle Colón', 'taxi'),
    ('Falcón', 'Miranda', 'Av. Los Médanos', 'a pie'),
    ('Falcón', 'Miranda', 'Av. Los Médanos', 'bicicleta'),
    ('Falcón', 'Miranda', 'Av. Los Médanos', 'autobús'),
    ('Falcón', 'Miranda', 'Av. Los Médanos', 'taxi'),
    ('Falcón', 'Silva', 'Muelle de Tucacas', 'a pie'),
    ('Falcón', 'Silva', 'Muelle de Tucacas', 'lancha'),
    ('Bolívar', 'Heres', 'Paseo Orinoco', 'a pie'),
    ('Bolívar', 'Heres', 'Paseo Orinoco', 'bicicleta'),
    ('Bolívar', 'Heres', 'Paseo Orinoco', 'vehículo adaptado'),
    ('Bolívar', 'Heres', 'Av. Germania', 'autobús'),
    ('Bolívar', 'Heres', 'Av. Germania', 'taxi'),
    ('Bolívar', 'Gran Sabana', 'Carretera Troncal 10', 'a pie'),
    ('Bolívar', 'Gran Sabana', 'Carretera Troncal 10', 'autobús'),
    ('Bolívar', 'Gran Sabana', 'Carretera Troncal 10', 'taxi'),
    ('Sucre', 'Sucre', 'Av. Perimetral', 'autobús'),
    ('Sucre', 'Sucre', 'Av. Perimetral', 'taxi'),
    ('Sucre', 'Sucre', 'Av. Humboldt', 'a pie'),
    ('Sucre', 'Sucre', 'Av. Humboldt', 'autobús'),
    ('Sucre', 'Sucre', 'Av. Humboldt', 'taxi'),
    ('Sucre', 'Bermúdez', 'Carretera Carúpano - Río Caribe', 'autobús'),
    ('Sucre', 'Bermúdez', 'Carretera Carúpano - Río Caribe', 'taxi'),
    ('Zulia', 'Maracaibo', 'Av. 5 de Julio', 'a pie'),
    ('Zulia', 'Maracaibo', 'Av. 5 de Julio', 'autobús'),
    ('Zulia', 'Maracaibo', 'Av. 5 de Julio', 'taxi'),
    ('Zulia', 'Maracaibo', 'Calle Carabobo', 'a pie'),
    ('Zulia', 'Maracaibo', 'Calle Carabobo', 'bicicleta'),
    ('Nueva Esparta', 'Arismendi', 'Av. Principal de La Asunción', 'a pie'),
    ('Nueva Esparta', 'Arismendi', 'Av. Principal de La Asunción', 'autobús'),
    ('Nueva Esparta', 'Arismendi', 'Av. Principal de La Asunción', 'taxi'),
    ('Nueva Esparta', 'Maneiro', 'Av. Principal de Pampatar', 'a pie'),
    ('Nueva Esparta', 'Maneiro', 'Av. Principal de Pampatar', 'autobús'),
    ('Nueva Esparta', 'Maneiro', 'Av. Principal de Pampatar', 'taxi'),
    ('Lara', 'Iribarren', 'Av. 20 de Barquisimeto', 'a pie'),
    ('Lara', 'Iribarren', 'Av. 20 de Barquisimeto', 'autobús'),
    ('Lara', 'Iribarren', 'Av. 20 de Barquisimeto', 'taxi'),
    ('Lara', 'Iribarren', 'Av. Venezuela', 'autobús'),
    ('Lara', 'Iribarren', 'Av. Venezuela', 'taxi'),
    ('Carabobo', 'Valencia', 'Av. Bolívar Norte', 'a pie'),
    ('Carabobo', 'Valencia', 'Av. Bolívar Norte', 'autobús'),
    ('Carabobo', 'Valencia', 'Av. Bolívar Norte', 'taxi'),
    ('Carabobo', 'Valencia', 'Línea 1 del Metro de Valencia', 'metro'),
    ('Carabobo', 'Libertador', 'Autopista Campo de Carabobo', 'autobús'),
    ('Carabobo', 'Libertador', 'Autopista Campo de Carabobo', 'taxi'),
    ('Carabobo', 'Puerto Cabello', 'Autopista Valencia - Puerto Cabello', 'autobús'),
    ('Carabobo', 'Puerto Cabello', 'Autopista Valencia - Puerto Cabello', 'taxi'),
    ('Aragua', 'Tovar', 'Calle Bolívar de la Colonia Tovar', 'a pie'),
    ('Aragua', 'Tovar', 'Calle Bolívar de la Colonia Tovar', 'bicicleta'),
    ('Aragua', 'Tovar', 'Calle Bolívar de la Colonia Tovar', 'caballo'),
    ('Aragua', 'Girardot', 'Carretera Maracay - Choroní', 'autobús'),
    ('Aragua', 'Girardot', 'Carretera Maracay - Choroní', 'vehículo 4x4'),
    ('Trujillo', 'Trujillo', 'Av. Independencia de Trujillo', 'a pie'),
    ('Trujillo', 'Trujillo', 'Av. Independencia de Trujillo', 'taxi'),
    ('Trujillo', 'Trujillo', 'Av. Independencia de Trujillo', 'autobús'),
    ('Mérida', 'Libertador', 'Sendero Sierra Nevada', 'caballo'),
    ('Bolívar', 'Gran Sabana', 'Carretera Troncal 10', 'vehículo 4x4');

-- Autor: Carlota · RR-05, RR-11, RR-13, RR-14
INSERT INTO parada (codigo_terminal, nombre, tarifa_basica, adecuacion_discapacidad, latitud, longitud, elevacion, hora_apertura, hora_cierre, estado_operativo, frecuencia_min, aforo_maximo, techo, iluminacion, taquilla, vigilancia, estacionamiento, resguardo_bicicletas, nombre_modalidad) VALUES
    ('MTR-CCS-01', 'Estación Capitolio', 15.0, TRUE, 10.5066, -66.9131, 915, '05:00', '22:00', 'activa', 4, 400, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, 'metro'),
    ('MTR-CCS-02', 'Estación Parque Central', 15.0, TRUE, 10.5016, -66.904, 900, '05:00', '22:00', 'activa', 4, 500, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, 'metro'),
    ('MTR-CCS-03', 'Estación Altamira', 15.0, TRUE, 10.4968, -66.849, 920, '05:00', '22:00', 'activa', 4, 350, TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, 'metro'),
    ('MTR-CCS-04', 'Estación Chacao', 15.0, TRUE, 10.494, -66.854, 915, '05:00', '22:00', 'activa', 4, 300, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, 'metro'),
    ('MTR-CCS-05', 'Estación Plaza Venezuela', 15.0, TRUE, 10.491, -66.894, 910, '05:00', '22:00', 'activa', 4, 600, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, 'metro'),
    ('MTR-PET-01', 'Estación Petare', 15.0, FALSE, 10.4813, -66.8075, 880, '05:00', '22:00', 'activa', 5, 450, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, 'metro'),
    ('BUS-HAT-01', 'Parada Plaza de El Hatillo', 20.0, FALSE, 10.4266, -66.8258, 1000, '06:00', '20:00', 'activa', 15, 60, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, 'autobús'),
    ('BUS-MER-01', 'Terminal de Pasajeros de Mérida', 40.0, TRUE, 8.5918, -71.165, 1620, '05:00', '21:00', 'activa', 10, 800, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, 'autobús'),
    ('BUS-MER-02', 'Parada Calle Vargas', 20.0, FALSE, 8.5899, -71.1566, 1630, '06:00', '20:00', 'en mantenimiento', 12, 50, FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, 'autobús'),
    ('BUS-MER-03', 'Parada Plaza Bolívar de Mérida', 20.0, TRUE, 8.5894, -71.1559, 1630, '06:00', '20:00', 'activa', 12, 70, TRUE, TRUE, FALSE, TRUE, FALSE, FALSE, 'autobús'),
    ('TLF-MER-01', 'Estación Barinitas', 1750.0, FALSE, 8.5953, -71.1467, 1577, '08:00', '14:00', 'activa', 20, 120, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, 'teleférico'),
    ('TLF-MER-02', 'Estación La Montaña', 1750.0, FALSE, 8.5744, -71.1219, 2442, '08:00', '14:00', 'activa', 20, 80, TRUE, TRUE, FALSE, TRUE, FALSE, FALSE, 'teleférico'),
    ('TLF-MER-03', 'Estación La Aguada', 1750.0, FALSE, 8.5648, -71.0971, 3452, '08:00', '14:00', 'en mantenimiento', 20, 60, TRUE, TRUE, FALSE, TRUE, FALSE, FALSE, 'teleférico'),
    ('TLF-MER-04', 'Estación Loma Redonda', 1750.0, FALSE, 8.556, -71.085, 4045, '08:00', '14:00', 'activa', 20, 50, TRUE, TRUE, FALSE, TRUE, FALSE, FALSE, 'teleférico'),
    ('TLF-MER-05', 'Estación Pico Espejo', 1750.0, FALSE, 8.5457, -71.068, 4765, '08:00', '14:00', 'fuera de servicio', 20, 40, TRUE, TRUE, FALSE, TRUE, FALSE, FALSE, 'teleférico'),
    ('BUS-COR-01', 'Terminal de Pasajeros de Coro', 30.0, TRUE, 11.41, -69.67, 12, '05:00', '21:00', 'activa', 15, 500, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, 'autobús'),
    ('LAN-TUC-01', 'Embarcadero de Tucacas', 500.0, FALSE, 10.793, -68.317, 1, '07:00', '17:00', 'activa', 30, 100, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, 'lancha'),
    ('BUS-CBO-01', 'Terminal de Pasajeros de Ciudad Bolívar', 35.0, TRUE, 8.133, -63.542, 50, '05:00', '21:00', 'activa', 15, 600, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, 'autobús'),
    ('BUS-CUM-01', 'Terminal de Pasajeros de Cumaná', 30.0, TRUE, 10.472, -64.17, 8, '05:00', '21:00', 'activa', 15, 550, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, 'autobús'),
    ('BUS-MCB-01', 'Terminal de Pasajeros de Maracaibo', 35.0, TRUE, 10.629, -71.634, 6, '05:00', '21:00', 'activa', 10, 900, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, 'autobús'),
    ('BUS-MCB-02', 'Parada Plaza Bolívar de Maracaibo', 20.0, FALSE, 10.6407, -71.612, 6, '06:00', '20:00', 'activa', 10, 60, TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, 'autobús'),
    ('BUS-LAS-01', 'Terminal de La Asunción', 25.0, FALSE, 11.029, -63.864, 100, '06:00', '20:00', 'activa', 20, 150, TRUE, TRUE, TRUE, FALSE, FALSE, FALSE, 'autobús'),
    ('BUS-BQT-01', 'Terminal de Pasajeros de Barquisimeto', 35.0, TRUE, 10.0739, -69.3122, 570, '05:00', '21:00', 'activa', 10, 600, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, 'autobús'),
    ('MTR-VLN-01', 'Estación Cedeño', 15.0, TRUE, 10.1745, -68.0049, 480, '06:00', '20:00', 'activa', 8, 300, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, 'metro'),
    ('BUS-MCY-01', 'Terminal de Pasajeros de Maracay', 30.0, TRUE, 10.2369, -67.5958, 440, '05:00', '21:00', 'activa', 12, 450, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, 'autobús');

-- Autor: Carlota · RR-13
INSERT INTO adyacente_a (codigo_terminal, via_estado, via_municipio, via_nombre) VALUES
    ('MTR-CCS-01', 'Distrito Capital', 'Libertador', 'Línea 1 del Metro de Caracas'),
    ('MTR-CCS-01', 'Distrito Capital', 'Libertador', 'Av. Urdaneta'),
    ('MTR-CCS-02', 'Distrito Capital', 'Libertador', 'Línea 1 del Metro de Caracas'),
    ('MTR-CCS-02', 'Distrito Capital', 'Libertador', 'Av. Bolívar'),
    ('MTR-CCS-03', 'Distrito Capital', 'Libertador', 'Línea 1 del Metro de Caracas'),
    ('MTR-CCS-03', 'Miranda', 'Chacao', 'Av. Francisco de Miranda'),
    ('MTR-CCS-04', 'Distrito Capital', 'Libertador', 'Línea 1 del Metro de Caracas'),
    ('MTR-CCS-04', 'Miranda', 'Chacao', 'Av. Francisco de Miranda'),
    ('MTR-CCS-05', 'Distrito Capital', 'Libertador', 'Línea 1 del Metro de Caracas'),
    ('MTR-CCS-05', 'Distrito Capital', 'Libertador', 'Bulevar de Sabana Grande'),
    ('MTR-CCS-05', 'Distrito Capital', 'Libertador', 'Av. Universidad'),
    ('MTR-PET-01', 'Distrito Capital', 'Libertador', 'Línea 1 del Metro de Caracas'),
    ('MTR-PET-01', 'Miranda', 'Sucre', 'Calle Real de Petare'),
    ('BUS-HAT-01', 'Miranda', 'El Hatillo', 'Calle Bolívar de El Hatillo'),
    ('BUS-MER-01', 'Mérida', 'Libertador', 'Av. Las Américas'),
    ('BUS-MER-02', 'Mérida', 'Libertador', 'Calle 23 Vargas'),
    ('BUS-MER-03', 'Mérida', 'Libertador', 'Av. 4 Bolívar'),
    ('TLF-MER-01', 'Mérida', 'Libertador', 'Línea del Teleférico Mukumbarí'),
    ('TLF-MER-01', 'Mérida', 'Libertador', 'Av. Las Américas'),
    ('TLF-MER-02', 'Mérida', 'Libertador', 'Línea del Teleférico Mukumbarí'),
    ('TLF-MER-03', 'Mérida', 'Libertador', 'Línea del Teleférico Mukumbarí'),
    ('TLF-MER-04', 'Mérida', 'Libertador', 'Línea del Teleférico Mukumbarí'),
    ('TLF-MER-05', 'Mérida', 'Libertador', 'Línea del Teleférico Mukumbarí'),
    ('TLF-MER-05', 'Mérida', 'Libertador', 'Sendero Sierra Nevada'),
    ('BUS-COR-01', 'Falcón', 'Miranda', 'Av. Los Médanos'),
    ('LAN-TUC-01', 'Falcón', 'Silva', 'Muelle de Tucacas'),
    ('BUS-CBO-01', 'Bolívar', 'Heres', 'Av. Germania'),
    ('BUS-CUM-01', 'Sucre', 'Sucre', 'Av. Perimetral'),
    ('BUS-CUM-01', 'Sucre', 'Sucre', 'Av. Humboldt'),
    ('BUS-MCB-01', 'Zulia', 'Maracaibo', 'Av. 5 de Julio'),
    ('BUS-MCB-02', 'Zulia', 'Maracaibo', 'Calle Carabobo'),
    ('BUS-MCB-02', 'Zulia', 'Maracaibo', 'Av. 5 de Julio'),
    ('BUS-LAS-01', 'Nueva Esparta', 'Arismendi', 'Av. Principal de La Asunción'),
    ('BUS-BQT-01', 'Lara', 'Iribarren', 'Av. Venezuela'),
    ('BUS-BQT-01', 'Lara', 'Iribarren', 'Av. 20 de Barquisimeto'),
    ('MTR-VLN-01', 'Carabobo', 'Valencia', 'Línea 1 del Metro de Valencia'),
    ('MTR-VLN-01', 'Carabobo', 'Valencia', 'Av. Bolívar Norte'),
    ('BUS-MCY-01', 'Aragua', 'Girardot', 'Carretera Maracay - Choroní');

-- Autor: Carlota
INSERT INTO cercana_a (codigo_terminal, hito_estado, hito_municipio, hito_parroquia, hito_nombre) VALUES
    ('MTR-CCS-01', 'Distrito Capital', 'Libertador', 'Catedral', 'Capitolio Nacional'),
    ('MTR-CCS-01', 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas'),
    ('MTR-CCS-01', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas'),
    ('MTR-CCS-01', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador'),
    ('MTR-CCS-02', 'Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño'),
    ('MTR-CCS-03', 'Miranda', 'Chacao', 'Chacao', 'Plaza Altamira'),
    ('MTR-PET-01', 'Miranda', 'Sucre', 'Petare', 'Casco Histórico de Petare'),
    ('BUS-HAT-01', 'Miranda', 'El Hatillo', 'El Hatillo', 'Casco Histórico de El Hatillo'),
    ('BUS-HAT-01', 'Miranda', 'El Hatillo', 'El Hatillo', 'Iglesia Santa Rosa de Lima de El Hatillo'),
    ('BUS-MER-02', 'Mérida', 'Libertador', 'Sagrario', 'Plaza Bolívar de Mérida'),
    ('BUS-MER-03', 'Mérida', 'Libertador', 'Sagrario', 'Plaza Bolívar de Mérida'),
    ('BUS-MER-03', 'Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida'),
    ('TLF-MER-01', 'Mérida', 'Libertador', 'Milla', 'Teleférico de Mérida (Estación Barinitas)'),
    ('BUS-COR-01', 'Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro'),
    ('LAN-TUC-01', 'Falcón', 'Silva', 'Tucacas', 'Parque Nacional Morrocoy'),
    ('BUS-MCB-02', 'Zulia', 'Maracaibo', 'Bolívar', 'Plaza Bolívar de Maracaibo'),
    ('BUS-MCB-02', 'Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo'),
    ('BUS-MCB-02', 'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt'),
    ('BUS-LAS-01', 'Nueva Esparta', 'Arismendi', 'La Asunción', 'Catedral de La Asunción'),
    ('BUS-LAS-01', 'Nueva Esparta', 'Arismendi', 'La Asunción', 'Castillo de Santa Rosa de la Eminencia'),
    ('BUS-BQT-01', 'Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto'),
    ('MTR-VLN-01', 'Carabobo', 'Valencia', 'Catedral', 'Plaza Bolívar de Valencia'),
    ('MTR-VLN-01', 'Carabobo', 'Valencia', 'Catedral', 'Casa Páez');

-- Autor: Carlota · RR-16, RR-17, RR-18, RR-19, RR-21, RR-22, RR-50
INSERT INTO ruta (nombre_estado, nombre_municipio, nombre, duracion_estimada, mejor_horario_inicio, nivel_dificultad) VALUES
    ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', 180, '09:00', 'baja'),
    ('Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco', 240, '10:00', 'baja'),
    ('Mérida', 'Libertador', 'Mérida Colonial y Teleférico', 300, '08:00', 'media'),
    ('Mérida', 'Rangel', 'Ruta de los Páramos Merideños', 390, '07:00', 'alta'),
    ('Falcón', 'Miranda', 'Ruta Colonial de Coro', 270, '08:00', 'baja'),
    ('Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar', 210, '08:00', 'baja'),
    ('Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná', 240, '08:00', 'media'),
    ('Zulia', 'Maracaibo', 'Ruta Maracucha Histórica', 240, '09:00', 'baja'),
    ('Distrito Capital', 'Libertador', 'Mi día en Caracas colonial', 120, '09:00', 'baja'),
    ('Distrito Capital', 'Libertador', 'Caracas cultural en metro', 180, '10:00', 'baja'),
    ('Mérida', 'Libertador', 'Fin de semana en Mérida', 360, '08:00', 'media'),
    ('Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', 300, '09:00', 'baja'),
    ('Bolívar', 'Gran Sabana', 'Aventura en la Gran Sabana', 480, '06:00', 'alta'),
    ('Sucre', 'Bermúdez', 'Ruta del Cacao', 240, '09:00', 'media'),
    ('Miranda', 'El Hatillo', 'Ruta del Cacao', 150, '10:00', 'baja'),
    ('Lara', 'Iribarren', 'Barquisimeto Devota y Musical', 240, '08:00', 'baja'),
    ('Carabobo', 'Valencia', 'Valencia y Campo de Carabobo', 300, '08:30', 'baja'),
    ('Aragua', 'Tovar', 'Colonia Tovar y su Herencia Alemana', 180, '10:00', 'media'),
    ('Trujillo', 'Trujillo', 'Trujillo en un Día', 240, '09:00', 'baja'),
    ('Carabobo', 'Puerto Cabello', 'Costa Colonial Carabobeña', 210, '08:00', 'media'),
    ('Aragua', 'Tovar', 'Escapada a la Colonia', 150, '10:00', 'baja'),
    ('Zulia', 'Maracaibo', 'Centro de Maracaibo a Pie', 90, '09:00', 'baja'),
    ('Nueva Esparta', 'Maneiro', 'Castillos de Margarita', 180, '09:00', 'baja');

-- Autor: Carlota · RR-17
INSERT INTO fija (ruta_estado, ruta_municipio, ruta_nombre) VALUES
    ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas'),
    ('Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco'),
    ('Mérida', 'Libertador', 'Mérida Colonial y Teleférico'),
    ('Mérida', 'Rangel', 'Ruta de los Páramos Merideños'),
    ('Falcón', 'Miranda', 'Ruta Colonial de Coro'),
    ('Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar'),
    ('Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná'),
    ('Zulia', 'Maracaibo', 'Ruta Maracucha Histórica'),
    ('Lara', 'Iribarren', 'Barquisimeto Devota y Musical'),
    ('Carabobo', 'Valencia', 'Valencia y Campo de Carabobo'),
    ('Aragua', 'Tovar', 'Colonia Tovar y su Herencia Alemana');

-- Autor: Carlota · RR-17, RR-20
INSERT INTO dinamica (ruta_estado, ruta_municipio, ruta_nombre, tipo_doc_autor, num_doc_autor) VALUES
    ('Distrito Capital', 'Libertador', 'Mi día en Caracas colonial', 'cédula de identidad', 'V-18234567'),
    ('Distrito Capital', 'Libertador', 'Caracas cultural en metro', 'cédula de identidad', 'V-20111222'),
    ('Mérida', 'Libertador', 'Fin de semana en Mérida', 'cédula de identidad', 'V-27345123'),
    ('Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', 'cédula de identidad', 'V-26543210'),
    ('Bolívar', 'Gran Sabana', 'Aventura en la Gran Sabana', 'cédula de identidad', 'V-21654987'),
    ('Sucre', 'Bermúdez', 'Ruta del Cacao', 'pasaporte', 'P-US5512398'),
    ('Miranda', 'El Hatillo', 'Ruta del Cacao', 'cédula de identidad', 'V-25678901'),
    ('Trujillo', 'Trujillo', 'Trujillo en un Día', 'cédula de identidad', 'V-24012345'),
    ('Carabobo', 'Puerto Cabello', 'Costa Colonial Carabobeña', 'cédula de identidad', 'V-14789456'),
    ('Aragua', 'Tovar', 'Escapada a la Colonia', 'pasaporte', 'P-DE3390876'),
    ('Zulia', 'Maracaibo', 'Centro de Maracaibo a Pie', 'cédula de identidad', 'V-26543210'),
    ('Nueva Esparta', 'Maneiro', 'Castillos de Margarita', 'cédula de identidad', 'V-23890123');

-- Autor: Carlota · RR-20
INSERT INTO prefiere (ruta_estado, ruta_municipio, ruta_nombre, nombre_modalidad) VALUES
    ('Distrito Capital', 'Libertador', 'Mi día en Caracas colonial', 'a pie'),
    ('Distrito Capital', 'Libertador', 'Caracas cultural en metro', 'metro'),
    ('Distrito Capital', 'Libertador', 'Caracas cultural en metro', 'a pie'),
    ('Mérida', 'Libertador', 'Fin de semana en Mérida', 'teleférico'),
    ('Mérida', 'Libertador', 'Fin de semana en Mérida', 'autobús'),
    ('Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', 'autobús'),
    ('Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', 'taxi'),
    ('Bolívar', 'Gran Sabana', 'Aventura en la Gran Sabana', 'autobús'),
    ('Bolívar', 'Gran Sabana', 'Aventura en la Gran Sabana', 'a pie'),
    ('Sucre', 'Bermúdez', 'Ruta del Cacao', 'autobús'),
    ('Sucre', 'Bermúdez', 'Ruta del Cacao', 'taxi'),
    ('Miranda', 'El Hatillo', 'Ruta del Cacao', 'a pie'),
    ('Miranda', 'El Hatillo', 'Ruta del Cacao', 'bicicleta'),
    ('Trujillo', 'Trujillo', 'Trujillo en un Día', 'taxi'),
    ('Carabobo', 'Puerto Cabello', 'Costa Colonial Carabobeña', 'autobús'),
    ('Aragua', 'Tovar', 'Escapada a la Colonia', 'a pie'),
    ('Aragua', 'Tovar', 'Escapada a la Colonia', 'caballo'),
    ('Zulia', 'Maracaibo', 'Centro de Maracaibo a Pie', 'a pie'),
    ('Nueva Esparta', 'Maneiro', 'Castillos de Margarita', 'taxi');

-- Autor: Carlota · RR-50
INSERT INTO categoriza (ruta_estado, ruta_municipio, ruta_nombre, nombre_categoria) VALUES
    ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', 'histórico'),
    ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', 'urbano'),
    ('Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco', 'cultural'),
    ('Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco', 'museo'),
    ('Mérida', 'Libertador', 'Mérida Colonial y Teleférico', 'histórico'),
    ('Mérida', 'Libertador', 'Mérida Colonial y Teleférico', 'aventura'),
    ('Mérida', 'Libertador', 'Mérida Colonial y Teleférico', 'naturaleza'),
    ('Mérida', 'Rangel', 'Ruta de los Páramos Merideños', 'naturaleza'),
    ('Mérida', 'Rangel', 'Ruta de los Páramos Merideños', 'religioso'),
    ('Falcón', 'Miranda', 'Ruta Colonial de Coro', 'histórico'),
    ('Falcón', 'Miranda', 'Ruta Colonial de Coro', 'cultural'),
    ('Falcón', 'Miranda', 'Ruta Colonial de Coro', 'naturaleza'),
    ('Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar', 'histórico'),
    ('Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar', 'cultural'),
    ('Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná', 'histórico'),
    ('Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná', 'arquitectura'),
    ('Zulia', 'Maracaibo', 'Ruta Maracucha Histórica', 'histórico'),
    ('Zulia', 'Maracaibo', 'Ruta Maracucha Histórica', 'religioso'),
    ('Zulia', 'Maracaibo', 'Ruta Maracucha Histórica', 'urbano'),
    ('Distrito Capital', 'Libertador', 'Mi día en Caracas colonial', 'histórico'),
    ('Distrito Capital', 'Libertador', 'Caracas cultural en metro', 'cultural'),
    ('Distrito Capital', 'Libertador', 'Caracas cultural en metro', 'urbano'),
    ('Mérida', 'Libertador', 'Fin de semana en Mérida', 'aventura'),
    ('Mérida', 'Libertador', 'Fin de semana en Mérida', 'naturaleza'),
    ('Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', 'histórico'),
    ('Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', 'religioso'),
    ('Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', 'arquitectura'),
    ('Bolívar', 'Gran Sabana', 'Aventura en la Gran Sabana', 'aventura'),
    ('Bolívar', 'Gran Sabana', 'Aventura en la Gran Sabana', 'naturaleza'),
    ('Sucre', 'Bermúdez', 'Ruta del Cacao', 'gastronómico'),
    ('Sucre', 'Bermúdez', 'Ruta del Cacao', 'cultural'),
    ('Miranda', 'El Hatillo', 'Ruta del Cacao', 'gastronómico'),
    ('Miranda', 'El Hatillo', 'Ruta del Cacao', 'cultural'),
    ('Lara', 'Iribarren', 'Barquisimeto Devota y Musical', 'religioso'),
    ('Lara', 'Iribarren', 'Barquisimeto Devota y Musical', 'cultural'),
    ('Carabobo', 'Valencia', 'Valencia y Campo de Carabobo', 'histórico'),
    ('Carabobo', 'Valencia', 'Valencia y Campo de Carabobo', 'monumento'),
    ('Aragua', 'Tovar', 'Colonia Tovar y su Herencia Alemana', 'cultural'),
    ('Aragua', 'Tovar', 'Colonia Tovar y su Herencia Alemana', 'gastronómico'),
    ('Trujillo', 'Trujillo', 'Trujillo en un Día', 'religioso'),
    ('Trujillo', 'Trujillo', 'Trujillo en un Día', 'monumento'),
    ('Carabobo', 'Puerto Cabello', 'Costa Colonial Carabobeña', 'histórico'),
    ('Aragua', 'Tovar', 'Escapada a la Colonia', 'cultural'),
    ('Zulia', 'Maracaibo', 'Centro de Maracaibo a Pie', 'urbano'),
    ('Zulia', 'Maracaibo', 'Centro de Maracaibo a Pie', 'histórico'),
    ('Nueva Esparta', 'Maneiro', 'Castillos de Margarita', 'histórico'),
    ('Nueva Esparta', 'Maneiro', 'Castillos de Margarita', 'arquitectura');

-- Autor: Carlota · RR-15, RR-18, RR-21, RR-22, RR-23
-- Hitos y paradas de cada ruta, en el orden del recorrido.
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 2);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 3);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', 'Distrito Capital', 'Libertador', 'Catedral', 'Capitolio Nacional', 4);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', 'MTR-CCS-01', 5);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', 'Distrito Capital', 'Libertador', 'Altagracia', 'Panteón Nacional', 6);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco', 'Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', 1);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco', 'MTR-CCS-02', 2);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco', 'Distrito Capital', 'Libertador', 'San Bernardino', 'Quinta de Anauco', 3);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Mérida', 'Libertador', 'Mérida Colonial y Teleférico', 'Mérida', 'Libertador', 'Sagrario', 'Plaza Bolívar de Mérida', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Mérida', 'Libertador', 'Mérida Colonial y Teleférico', 'Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', 2);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Mérida', 'Libertador', 'Mérida Colonial y Teleférico', 'BUS-MER-03', 3);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Mérida', 'Libertador', 'Mérida Colonial y Teleférico', 'TLF-MER-01', 4);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Mérida', 'Libertador', 'Mérida Colonial y Teleférico', 'Mérida', 'Libertador', 'Milla', 'Teleférico de Mérida (Estación Barinitas)', 5);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Mérida', 'Libertador', 'Mérida Colonial y Teleférico', 'Mérida', 'Libertador', 'Milla', 'Parque Los Chorros de Milla', 6);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Mérida', 'Rangel', 'Ruta de los Páramos Merideños', 'Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Mérida', 'Rangel', 'Ruta de los Páramos Merideños', 'Mérida', 'Rangel', 'San Rafael', 'Capilla de Piedra de San Rafael de Mucuchíes', 2);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Falcón', 'Miranda', 'Ruta Colonial de Coro', 'Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Falcón', 'Miranda', 'Ruta Colonial de Coro', 'Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro', 2);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Falcón', 'Miranda', 'Ruta Colonial de Coro', 'Falcón', 'Miranda', 'Santa Ana', 'Museo de Arte de Coro', 3);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Falcón', 'Miranda', 'Ruta Colonial de Coro', 'Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro', 4);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Falcón', 'Miranda', 'Ruta Colonial de Coro', 'BUS-COR-01', 5);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar', 'Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar', 'Bolívar', 'Heres', 'Catedral', 'Catedral de Ciudad Bolívar', 2);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar', 'Bolívar', 'Heres', 'Catedral', 'Paseo Orinoco', 3);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar', 'Bolívar', 'Heres', 'Vista Hermosa', 'Museo de Arte Moderno Jesús Soto', 4);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar', 'BUS-CBO-01', 5);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná', 'Sucre', 'Sucre', 'Altagracia', 'Plaza Bolívar de Cumaná', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná', 'Sucre', 'Sucre', 'Altagracia', 'Casa Natal del Mariscal Sucre', 2);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná', 'Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia', 3);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná', 'Sucre', 'Sucre', 'Santa Inés', 'Castillo de Santa María de la Cabeza', 4);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná', 'BUS-CUM-01', 5);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Zulia', 'Maracaibo', 'Ruta Maracucha Histórica', 'Zulia', 'Maracaibo', 'Bolívar', 'Plaza Bolívar de Maracaibo', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Zulia', 'Maracaibo', 'Ruta Maracucha Histórica', 'Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', 2);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Zulia', 'Maracaibo', 'Ruta Maracucha Histórica', 'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', 3);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Zulia', 'Maracaibo', 'Ruta Maracucha Histórica', 'Zulia', 'Maracaibo', 'Santa Lucía', 'Barrio Santa Lucía', 4);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Zulia', 'Maracaibo', 'Ruta Maracucha Histórica', 'BUS-MCB-02', 5);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Zulia', 'Maracaibo', 'Ruta Maracucha Histórica', 'Zulia', 'Maracaibo', 'Chiquinquirá', 'Basílica de Nuestra Señora de Chiquinquirá', 6);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Distrito Capital', 'Libertador', 'Mi día en Caracas colonial', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Distrito Capital', 'Libertador', 'Mi día en Caracas colonial', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', 2);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Distrito Capital', 'Libertador', 'Mi día en Caracas colonial', 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas', 3);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Distrito Capital', 'Libertador', 'Caracas cultural en metro', 'Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', 1);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Distrito Capital', 'Libertador', 'Caracas cultural en metro', 'MTR-CCS-02', 2);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Distrito Capital', 'Libertador', 'Caracas cultural en metro', 'MTR-CCS-01', 3);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Distrito Capital', 'Libertador', 'Caracas cultural en metro', 'Distrito Capital', 'Libertador', 'Catedral', 'Capitolio Nacional', 4);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Mérida', 'Libertador', 'Fin de semana en Mérida', 'Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Mérida', 'Libertador', 'Fin de semana en Mérida', 'Mérida', 'Libertador', 'Milla', 'Teleférico de Mérida (Estación Barinitas)', 2);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Mérida', 'Libertador', 'Fin de semana en Mérida', 'TLF-MER-02', 3);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Mérida', 'Libertador', 'Fin de semana en Mérida', 'TLF-MER-03', 4);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', 'Nueva Esparta', 'Arismendi', 'La Asunción', 'Castillo de Santa Rosa de la Eminencia', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', 'Nueva Esparta', 'Arismendi', 'La Asunción', 'Catedral de La Asunción', 2);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', 'BUS-LAS-01', 3);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', 'Nueva Esparta', 'García', 'El Valle del Espíritu Santo', 'Basílica Menor Nuestra Señora del Valle', 4);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', 'Nueva Esparta', 'Maneiro', 'Pampatar', 'Castillo San Carlos de Borromeo', 5);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Bolívar', 'Gran Sabana', 'Aventura en la Gran Sabana', 'Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Quebrada de Jaspe', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Bolívar', 'Gran Sabana', 'Aventura en la Gran Sabana', 'Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Salto Ángel', 2);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Sucre', 'Bermúdez', 'Ruta del Cacao', 'Sucre', 'Bermúdez', 'Santa Rosa', 'Catedral de Santa Rosa de Lima de Carúpano', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Sucre', 'Bermúdez', 'Ruta del Cacao', 'Sucre', 'Arismendi', 'Río Caribe', 'Hacienda Bukare', 2);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Miranda', 'El Hatillo', 'Ruta del Cacao', 'Miranda', 'El Hatillo', 'El Hatillo', 'Casco Histórico de El Hatillo', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Miranda', 'El Hatillo', 'Ruta del Cacao', 'Miranda', 'El Hatillo', 'El Hatillo', 'Iglesia Santa Rosa de Lima de El Hatillo', 2);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Miranda', 'El Hatillo', 'Ruta del Cacao', 'BUS-HAT-01', 3);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Lara', 'Iribarren', 'Barquisimeto Devota y Musical', 'Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', 1);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Lara', 'Iribarren', 'Barquisimeto Devota y Musical', 'BUS-BQT-01', 2);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Lara', 'Iribarren', 'Barquisimeto Devota y Musical', 'Lara', 'Iribarren', 'Concepción', 'Obelisco de Barquisimeto', 3);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Lara', 'Iribarren', 'Barquisimeto Devota y Musical', 'Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora', 4);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Carabobo', 'Valencia', 'Valencia y Campo de Carabobo', 'Carabobo', 'Valencia', 'Catedral', 'Plaza Bolívar de Valencia', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Carabobo', 'Valencia', 'Valencia y Campo de Carabobo', 'Carabobo', 'Valencia', 'Catedral', 'Casa Páez', 2);
INSERT INTO incluye_parada (ruta_estado, ruta_municipio, ruta_nombre, codigo_terminal, orden) VALUES ('Carabobo', 'Valencia', 'Valencia y Campo de Carabobo', 'MTR-VLN-01', 3);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Carabobo', 'Valencia', 'Valencia y Campo de Carabobo', 'Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', 4);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Aragua', 'Tovar', 'Colonia Tovar y su Herencia Alemana', 'Aragua', 'Tovar', 'Colonia Tovar', 'Casco de la Colonia Tovar', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Aragua', 'Tovar', 'Colonia Tovar y su Herencia Alemana', 'Aragua', 'Tovar', 'Colonia Tovar', 'Iglesia San Martín de Tours', 2);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Trujillo', 'Trujillo', 'Trujillo en un Día', 'Trujillo', 'Trujillo', 'Matriz', 'Catedral de Trujillo', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Trujillo', 'Trujillo', 'Trujillo en un Día', 'Trujillo', 'Trujillo', 'Cristóbal Mendoza', 'Monumento a la Virgen de la Paz', 2);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Carabobo', 'Puerto Cabello', 'Costa Colonial Carabobeña', 'Carabobo', 'Puerto Cabello', 'Fraternidad', 'Fortín Solano', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Carabobo', 'Puerto Cabello', 'Costa Colonial Carabobeña', 'Carabobo', 'Valencia', 'Catedral', 'Plaza Bolívar de Valencia', 2);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Aragua', 'Tovar', 'Escapada a la Colonia', 'Aragua', 'Tovar', 'Colonia Tovar', 'Iglesia San Martín de Tours', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Aragua', 'Tovar', 'Escapada a la Colonia', 'Aragua', 'Tovar', 'Colonia Tovar', 'Casco de la Colonia Tovar', 2);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Zulia', 'Maracaibo', 'Centro de Maracaibo a Pie', 'Zulia', 'Maracaibo', 'Bolívar', 'Plaza Bolívar de Maracaibo', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Zulia', 'Maracaibo', 'Centro de Maracaibo a Pie', 'Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', 2);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Zulia', 'Maracaibo', 'Centro de Maracaibo a Pie', 'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', 3);

INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Nueva Esparta', 'Maneiro', 'Castillos de Margarita', 'Nueva Esparta', 'Maneiro', 'Pampatar', 'Castillo San Carlos de Borromeo', 1);
INSERT INTO incluye_hito (ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre, orden) VALUES ('Nueva Esparta', 'Maneiro', 'Castillos de Margarita', 'Nueva Esparta', 'Arismendi', 'La Asunción', 'Castillo de Santa Rosa de la Eminencia', 2);

-- Autor: Carlota · RR-19
INSERT INTO transcurrido (ruta_estado, ruta_municipio, ruta_nombre, via_estado, via_municipio, via_nombre) VALUES
    ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', 'Distrito Capital', 'Libertador', 'Av. Urdaneta'),
    ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', 'Distrito Capital', 'Libertador', 'Av. Universidad'),
    ('Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', 'Distrito Capital', 'Libertador', 'Línea 1 del Metro de Caracas'),
    ('Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco', 'Distrito Capital', 'Libertador', 'Línea 1 del Metro de Caracas'),
    ('Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco', 'Distrito Capital', 'Libertador', 'Av. Bolívar'),
    ('Mérida', 'Libertador', 'Mérida Colonial y Teleférico', 'Mérida', 'Libertador', 'Av. 4 Bolívar'),
    ('Mérida', 'Libertador', 'Mérida Colonial y Teleférico', 'Mérida', 'Libertador', 'Av. Las Américas'),
    ('Mérida', 'Libertador', 'Mérida Colonial y Teleférico', 'Mérida', 'Libertador', 'Línea del Teleférico Mukumbarí'),
    ('Mérida', 'Rangel', 'Ruta de los Páramos Merideños', 'Mérida', 'Rangel', 'Carretera Trasandina'),
    ('Falcón', 'Miranda', 'Ruta Colonial de Coro', 'Falcón', 'Miranda', 'Calle Zamora'),
    ('Falcón', 'Miranda', 'Ruta Colonial de Coro', 'Falcón', 'Miranda', 'Calle Colón'),
    ('Falcón', 'Miranda', 'Ruta Colonial de Coro', 'Falcón', 'Miranda', 'Av. Los Médanos'),
    ('Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar', 'Bolívar', 'Heres', 'Paseo Orinoco'),
    ('Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar', 'Bolívar', 'Heres', 'Av. Germania'),
    ('Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná', 'Sucre', 'Sucre', 'Av. Humboldt'),
    ('Zulia', 'Maracaibo', 'Ruta Maracucha Histórica', 'Zulia', 'Maracaibo', 'Calle Carabobo'),
    ('Zulia', 'Maracaibo', 'Ruta Maracucha Histórica', 'Zulia', 'Maracaibo', 'Av. 5 de Julio'),
    ('Distrito Capital', 'Libertador', 'Mi día en Caracas colonial', 'Distrito Capital', 'Libertador', 'Av. Urdaneta'),
    ('Distrito Capital', 'Libertador', 'Caracas cultural en metro', 'Distrito Capital', 'Libertador', 'Línea 1 del Metro de Caracas'),
    ('Mérida', 'Libertador', 'Fin de semana en Mérida', 'Mérida', 'Libertador', 'Línea del Teleférico Mukumbarí'),
    ('Mérida', 'Libertador', 'Fin de semana en Mérida', 'Mérida', 'Libertador', 'Av. Las Américas'),
    ('Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', 'Nueva Esparta', 'Arismendi', 'Av. Principal de La Asunción'),
    ('Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', 'Nueva Esparta', 'Maneiro', 'Av. Principal de Pampatar'),
    ('Bolívar', 'Gran Sabana', 'Aventura en la Gran Sabana', 'Bolívar', 'Gran Sabana', 'Carretera Troncal 10'),
    ('Sucre', 'Bermúdez', 'Ruta del Cacao', 'Sucre', 'Bermúdez', 'Carretera Carúpano - Río Caribe'),
    ('Miranda', 'El Hatillo', 'Ruta del Cacao', 'Miranda', 'El Hatillo', 'Calle Bolívar de El Hatillo'),
    ('Lara', 'Iribarren', 'Barquisimeto Devota y Musical', 'Lara', 'Iribarren', 'Av. 20 de Barquisimeto'),
    ('Lara', 'Iribarren', 'Barquisimeto Devota y Musical', 'Lara', 'Iribarren', 'Av. Venezuela'),
    ('Carabobo', 'Valencia', 'Valencia y Campo de Carabobo', 'Carabobo', 'Valencia', 'Av. Bolívar Norte'),
    ('Carabobo', 'Valencia', 'Valencia y Campo de Carabobo', 'Carabobo', 'Valencia', 'Línea 1 del Metro de Valencia'),
    ('Carabobo', 'Valencia', 'Valencia y Campo de Carabobo', 'Carabobo', 'Libertador', 'Autopista Campo de Carabobo'),
    ('Aragua', 'Tovar', 'Colonia Tovar y su Herencia Alemana', 'Aragua', 'Tovar', 'Calle Bolívar de la Colonia Tovar'),
    ('Trujillo', 'Trujillo', 'Trujillo en un Día', 'Trujillo', 'Trujillo', 'Av. Independencia de Trujillo'),
    ('Carabobo', 'Puerto Cabello', 'Costa Colonial Carabobeña', 'Carabobo', 'Puerto Cabello', 'Autopista Valencia - Puerto Cabello'),
    ('Aragua', 'Tovar', 'Escapada a la Colonia', 'Aragua', 'Tovar', 'Calle Bolívar de la Colonia Tovar'),
    ('Zulia', 'Maracaibo', 'Centro de Maracaibo a Pie', 'Zulia', 'Maracaibo', 'Calle Carabobo'),
    ('Nueva Esparta', 'Maneiro', 'Castillos de Margarita', 'Nueva Esparta', 'Maneiro', 'Av. Principal de Pampatar');

-- Autor: Carlota
INSERT INTO adscrito_a (guia_registro, guia_licencia, ruta_estado, ruta_municipio, ruta_nombre) VALUES
    ('RNT-2301', 'LG-9001', 'Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas'),
    ('RNT-2302', 'LG-9002', 'Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas'),
    ('RNT-2302', 'LG-9002', 'Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco'),
    ('RNT-2410', 'LG-9010', 'Mérida', 'Libertador', 'Mérida Colonial y Teleférico'),
    ('RNT-2411', 'LG-9011', 'Mérida', 'Libertador', 'Mérida Colonial y Teleférico'),
    ('RNT-2411', 'LG-9011', 'Mérida', 'Rangel', 'Ruta de los Páramos Merideños'),
    ('RNT-2520', 'LG-9020', 'Falcón', 'Miranda', 'Ruta Colonial de Coro'),
    ('RNT-2630', 'LG-9030', 'Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar'),
    ('RNT-2740', 'LG-9040', 'Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná'),
    ('RNT-2850', 'LG-9050', 'Zulia', 'Maracaibo', 'Ruta Maracucha Histórica'),
    ('RNT-2960', 'LG-9060', 'Lara', 'Iribarren', 'Barquisimeto Devota y Musical'),
    ('RNT-3070', 'LG-9070', 'Carabobo', 'Valencia', 'Valencia y Campo de Carabobo'),
    ('RNT-3180', 'LG-9080', 'Aragua', 'Tovar', 'Colonia Tovar y su Herencia Alemana');

COMMIT;

-- =============================================================================
-- 5. OFERTA Y ACCESO · Autor: Luis
-- =============================================================================
BEGIN;

-- Autor: Luis · RR-30, RR-31, RR-32
INSERT INTO experiencia (titulo, fecha_activacion, descripcion, precio_total, cupo_maximo, porcentaje_descuento, fecha_vencimiento, codigo_promocional, rif_comercio, guia_registro, guia_licencia, ruta_estado, ruta_municipio, ruta_nombre) VALUES
    ('Caracas Colonial con Café', '2026-11-02', 'Recorrido por el casco histórico con desayuno criollo incluido.', 1750.0, 20, 10.0, '2027-03-31', 'CCSCOL10', 'J-30890165-4', 'RNT-2301', 'LG-9001', 'Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas'),
    ('Noche de Teatro y Quinta de Anauco', '2026-11-15', 'Visita cultural con acompañamiento de guía.', 1250.0, 15, 5.0, '2027-02-28', 'CCSCUL05', 'J-30890165-4', 'RNT-2302', 'LG-9002', 'Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco'),
    ('Mérida Colonial y Cumbres', '2026-11-01', 'Ciudad colonial, teleférico y parque con baquiano.', 4200.0, 12, 15.0, '2027-04-30', 'MERCUM15', 'J-30678943-2', 'RNT-2411', 'LG-9011', 'Mérida', 'Libertador', 'Mérida Colonial y Teleférico'),
    ('Páramo y Laguna de Mucubají', '2026-12-01', 'Jornada de alta montaña en el páramo merideño.', 3600.0, 10, 0.0, '2027-05-31', NULL, 'J-30678943-2', 'RNT-2411', 'LG-9011', 'Mérida', 'Rangel', 'Ruta de los Páramos Merideños'),
    ('Coro Patrimonio de la Humanidad', '2026-11-08', 'Casco colonial y dunas con alojamiento incluido.', 3900.0, 18, 12.5, '2027-03-15', 'COROPH12', 'J-30456721-0', 'RNT-2520', 'LG-9020', 'Falcón', 'Miranda', 'Ruta Colonial de Coro'),
    ('Semana Santa Colonial en Coro', '2027-03-01', 'Templos y casas coloniales de Coro durante la Semana Santa.', 4100.0, 18, 10.0, '2027-04-04', 'COROSS10', 'J-30456721-0', 'RNT-2520', 'LG-9020', 'Falcón', 'Miranda', 'Ruta Colonial de Coro'),
    ('Ciudad Bolívar, Cuna del Congreso', '2026-11-20', 'Historia de la Angostura de Bolívar.', 1500.0, 25, 8.0, '2027-02-15', 'CBOL0820', 'J-31345610-9', 'RNT-2630', 'LG-9030', 'Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar'),
    ('Castillos y Cacao de Cumaná', '2026-11-25', 'Fortalezas coloniales y degustación de cacao.', 2700.0, 16, 0.0, '2027-03-20', NULL, 'J-30789054-3', 'RNT-2740', 'LG-9040', 'Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná'),
    ('Maracaibo Histórica y Zuliana', '2026-12-02', 'Centro histórico y cena zuliana.', 2200.0, 20, 7.5, '2027-04-10', 'MCBHZ075', 'J-31123498-7', 'RNT-2850', 'LG-9050', 'Zulia', 'Maracaibo', 'Ruta Maracucha Histórica'),
    ('Barquisimeto Devota con Sabor Larense', '2026-11-10', 'Templos de Barquisimeto y almuerzo larense.', 1600.0, 22, 10.0, '2027-03-31', 'BQTDEV10', 'J-31567832-1', 'RNT-2960', 'LG-9060', 'Lara', 'Iribarren', 'Barquisimeto Devota y Musical'),
    ('Valencia, Cuna de la Batalla', '2026-11-12', 'Centro de Valencia y visita guiada al Campo de Carabobo.', 1900.0, 30, 5.0, '2027-06-30', 'VLNBAT05', 'J-31678943-2', 'RNT-3070', 'LG-9070', 'Carabobo', 'Valencia', 'Valencia y Campo de Carabobo'),
    ('Fin de Semana en la Colonia Tovar', '2026-12-01', 'Alojamiento, paseo a caballo y herencia alemana.', 5200.0, 8, 0.0, '2027-05-31', NULL, 'J-31456721-0', 'RNT-3180', 'LG-9080', 'Aragua', 'Tovar', 'Colonia Tovar y su Herencia Alemana'),
    ('Taller de Cocina Andina en Mérida', '2026-11-18', 'Clase de cocina andina después de recorrer el centro de Mérida.', 1400.0, 10, 0.0, '2027-02-28', NULL, 'J-30567832-1', 'RNT-2410', 'LG-9010', 'Mérida', 'Libertador', 'Mérida Colonial y Teleférico'),
    ('Navidad en el Casco Histórico de Caracas', '2026-12-01', 'Recorrido navideño por la plaza Bolívar con desayuno criollo.', 1300.0, 25, 20.0, '2027-01-06', 'NAVCCS20', 'J-30890165-4', 'RNT-2302', 'LG-9002', 'Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas'),
    ('Dunas y Cayos de Falcón', '2026-11-20', 'Atardecer en Los Médanos y traslado en lancha a los cayos.', 4800.0, 12, 10.0, '2027-04-15', 'FALDC10', 'J-31012387-6', 'RNT-2520', 'LG-9020', 'Falcón', 'Miranda', 'Ruta Colonial de Coro'),
    ('Ruta del Chocolate de Paria', '2026-10-01', 'Hacienda de cacao y taller de chocolatería en Paria.', 2400.0, 14, 15.0, '2026-11-30', 'PARIA15', 'J-30901276-5', 'RNT-2740', 'LG-9040', 'Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná');

-- Autor: Luis · RR-32, RR-33
INSERT INTO incluye (exp_titulo, exp_fecha_activacion, hito_estado, hito_municipio, hito_parroquia, hito_nombre) VALUES
    ('Caracas Colonial con Café', '2026-11-02', 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas'),
    ('Caracas Colonial con Café', '2026-11-02', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas'),
    ('Caracas Colonial con Café', '2026-11-02', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador'),
    ('Noche de Teatro y Quinta de Anauco', '2026-11-15', 'Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño'),
    ('Noche de Teatro y Quinta de Anauco', '2026-11-15', 'Distrito Capital', 'Libertador', 'San Bernardino', 'Quinta de Anauco'),
    ('Mérida Colonial y Cumbres', '2026-11-01', 'Mérida', 'Libertador', 'Sagrario', 'Plaza Bolívar de Mérida'),
    ('Mérida Colonial y Cumbres', '2026-11-01', 'Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida'),
    ('Mérida Colonial y Cumbres', '2026-11-01', 'Mérida', 'Libertador', 'Milla', 'Teleférico de Mérida (Estación Barinitas)'),
    ('Páramo y Laguna de Mucubají', '2026-12-01', 'Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají'),
    ('Coro Patrimonio de la Humanidad', '2026-11-08', 'Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro'),
    ('Semana Santa Colonial en Coro', '2027-03-01', 'Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro'),
    ('Coro Patrimonio de la Humanidad', '2026-11-08', 'Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro'),
    ('Semana Santa Colonial en Coro', '2027-03-01', 'Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro'),
    ('Coro Patrimonio de la Humanidad', '2026-11-08', 'Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro'),
    ('Semana Santa Colonial en Coro', '2027-03-01', 'Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro'),
    ('Ciudad Bolívar, Cuna del Congreso', '2026-11-20', 'Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura'),
    ('Ciudad Bolívar, Cuna del Congreso', '2026-11-20', 'Bolívar', 'Heres', 'Catedral', 'Paseo Orinoco'),
    ('Castillos y Cacao de Cumaná', '2026-11-25', 'Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia'),
    ('Castillos y Cacao de Cumaná', '2026-11-25', 'Sucre', 'Sucre', 'Altagracia', 'Plaza Bolívar de Cumaná'),
    ('Maracaibo Histórica y Zuliana', '2026-12-02', 'Zulia', 'Maracaibo', 'Bolívar', 'Plaza Bolívar de Maracaibo'),
    ('Maracaibo Histórica y Zuliana', '2026-12-02', 'Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo'),
    ('Barquisimeto Devota con Sabor Larense', '2026-11-10', 'Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto'),
    ('Barquisimeto Devota con Sabor Larense', '2026-11-10', 'Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora'),
    ('Valencia, Cuna de la Batalla', '2026-11-12', 'Carabobo', 'Valencia', 'Catedral', 'Plaza Bolívar de Valencia'),
    ('Valencia, Cuna de la Batalla', '2026-11-12', 'Carabobo', 'Valencia', 'Catedral', 'Casa Páez'),
    ('Valencia, Cuna de la Batalla', '2026-11-12', 'Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo'),
    ('Fin de Semana en la Colonia Tovar', '2026-12-01', 'Aragua', 'Tovar', 'Colonia Tovar', 'Casco de la Colonia Tovar'),
    ('Fin de Semana en la Colonia Tovar', '2026-12-01', 'Aragua', 'Tovar', 'Colonia Tovar', 'Iglesia San Martín de Tours'),
    ('Navidad en el Casco Histórico de Caracas', '2026-12-01', 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas'),
    ('Navidad en el Casco Histórico de Caracas', '2026-12-01', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas'),
    ('Dunas y Cayos de Falcón', '2026-11-20', 'Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro');

-- Autor: Luis · RR-32
INSERT INTO integra (exp_titulo, exp_fecha_activacion, rif_comercio, nombre_servicio) VALUES
    ('Caracas Colonial con Café', '2026-11-02', 'J-30890165-4', 'Desayuno criollo'),
    ('Mérida Colonial y Cumbres', '2026-11-01', 'J-30678943-2', 'Entrada al Teleférico Mukumbarí'),
    ('Mérida Colonial y Cumbres', '2026-11-01', 'J-30567832-1', 'Menú andino'),
    ('Páramo y Laguna de Mucubají', '2026-12-01', 'J-30678943-2', 'Equipo de montaña'),
    ('Coro Patrimonio de la Humanidad', '2026-11-08', 'J-30456721-0', 'Traslado a Los Médanos'),
    ('Semana Santa Colonial en Coro', '2027-03-01', 'J-30456721-0', 'Traslado a Los Médanos'),
    ('Castillos y Cacao de Cumaná', '2026-11-25', 'J-30789054-3', 'Degustación de cacao'),
    ('Maracaibo Histórica y Zuliana', '2026-12-02', 'J-31123498-7', 'Menú zuliano'),
    ('Barquisimeto Devota con Sabor Larense', '2026-11-10', 'J-31567832-1', 'Menú larense'),
    ('Valencia, Cuna de la Batalla', '2026-11-12', 'J-31678943-2', 'Traslado al Campo de Carabobo'),
    ('Fin de Semana en la Colonia Tovar', '2026-12-01', 'J-31456721-0', 'Alojamiento con desayuno'),
    ('Fin de Semana en la Colonia Tovar', '2026-12-01', 'J-31456721-0', 'Paseo a caballo'),
    ('Taller de Cocina Andina en Mérida', '2026-11-18', 'J-30567832-1', 'Taller de cocina andina'),
    ('Navidad en el Casco Histórico de Caracas', '2026-12-01', 'J-30890165-4', 'Desayuno criollo'),
    ('Dunas y Cayos de Falcón', '2026-11-20', 'J-31012387-6', 'Traslado en lancha a cayos'),
    ('Dunas y Cayos de Falcón', '2026-11-20', 'J-30456721-0', 'Alojamiento con desayuno'),
    ('Ruta del Chocolate de Paria', '2026-10-01', 'J-30901276-5', 'Ruta de la hacienda'),
    ('Ruta del Chocolate de Paria', '2026-10-01', 'J-30901276-5', 'Taller de chocolatería');

-- Autor: Luis · RR-34, RR-35, RR-36, RR-37, RR-38
INSERT INTO credencial (codigo_verificacion, fecha_hora_visita, monto_abonado, cantidad_beneficiarios, estado, fecha_hora_canje, tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre, rif_comercio, nombre_servicio, id_validador) VALUES
    ('CRD-2026-0001', '2026-11-14 10:30:00', 1750.0, 2, 'canjeado', '2026-11-14 10:42:00', 'cédula de identidad', 'V-18234567', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', NULL, NULL, 1),
    ('CRD-2026-0002', '2026-11-21 11:00:00', 1750.0, 1, 'canjeado', '2026-11-21 11:05:00', 'cédula de identidad', 'V-20111222', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', NULL, NULL, 1),
    ('CRD-2026-0003', '2026-11-28 09:30:00', 4200.0, 3, 'canjeado', '2026-11-28 09:40:00', 'pasaporte', 'P-US5512398', NULL, NULL, NULL, NULL, 'J-30678943-2', 'Entrada al Teleférico Mukumbarí', 11),
    ('CRD-2026-0004', '2026-12-12 10:00:00', 4200.0, 2, 'emitido', NULL, 'cédula de identidad', 'V-27345123', NULL, NULL, NULL, NULL, 'J-30678943-2', 'Entrada al Teleférico Mukumbarí', 11),
    ('CRD-2026-0005', '2026-12-15 09:00:00', 3900.0, 4, 'emitido', NULL, 'pasaporte', 'P-AR4567123', 'Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', NULL, NULL, 5),
    ('CRD-2026-0006', '2026-11-05 10:00:00', 1500.0, 2, 'cancelado', NULL, 'cédula de identidad', 'V-22456789', 'Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura', NULL, NULL, 6),
    ('CRD-2026-0007', '2026-10-20 10:00:00', 2700.0, 2, 'vencido', NULL, 'cédula de identidad', 'V-19876543', 'Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia', NULL, NULL, 7),
    ('CRD-2026-0008', '2026-11-30 11:30:00', 2200.0, 1, 'canjeado', '2026-11-30 11:45:00', 'cédula de identidad', 'V-26543210', NULL, NULL, NULL, NULL, 'J-31123498-7', 'Menú zuliano', 16),
    ('CRD-2026-0009', '2026-12-19 08:30:00', 2700.0, 2, 'emitido', NULL, 'pasaporte', 'P-BR8821345', NULL, NULL, NULL, NULL, 'J-30789054-3', 'Degustación de cacao', 12),
    ('CRD-2026-0010', '2026-11-22 10:00:00', 1250.0, 2, 'canjeado', '2026-11-22 10:10:00', 'cédula de identidad', 'V-14789456', 'Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', NULL, NULL, 2),
    ('CRD-2026-0011', '2026-11-26 10:30:00', 3900.0, 2, 'canjeado', '2026-11-26 10:50:00', 'pasaporte', 'P-FR2209876', NULL, NULL, NULL, NULL, 'J-30456721-0', 'Traslado a Los Médanos', 9),
    ('CRD-2026-0012', '2026-12-20 10:00:00', 3600.0, 2, 'emitido', NULL, 'cédula de identidad', 'V-24012345', NULL, NULL, NULL, NULL, 'J-30678943-2', 'Equipo de montaña', 11),
    ('CRD-2026-0013', '2026-11-17 10:00:00', 2880.0, 2, 'canjeado', '2026-11-17 10:15:00', 'cédula de identidad', 'V-24012345', 'Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', NULL, NULL, 19),
    ('CRD-2026-0014', '2026-11-21 13:00:00', 1440.0, 1, 'canjeado', '2026-11-21 13:20:00', 'cédula de identidad', 'V-21654987', NULL, NULL, NULL, NULL, 'J-31567832-1', 'Menú larense', 24),
    ('CRD-2026-0015', '2026-11-19 10:00:00', 3610.0, 2, 'canjeado', '2026-11-19 10:08:00', 'cédula de identidad', 'V-25678901', 'Carabobo', 'Valencia', 'Catedral', 'Casa Páez', NULL, NULL, 20),
    ('CRD-2026-0016', '2026-11-20 09:00:00', 1805.0, 1, 'canjeado', '2026-11-20 09:05:00', 'pasaporte', 'P-BR8821345', NULL, NULL, NULL, NULL, 'J-31678943-2', 'Traslado al Campo de Carabobo', 25),
    ('CRD-2026-0017', '2026-12-04 15:00:00', 10400.0, 2, 'canjeado', '2026-12-04 15:20:00', 'pasaporte', 'P-DE3390876', NULL, NULL, NULL, NULL, 'J-31456721-0', 'Alojamiento con desayuno', 23),
    ('CRD-2026-0018', '2026-11-25 11:30:00', 1400.0, 1, 'canjeado', '2026-11-25 11:35:00', 'pasaporte', 'P-IT7743210', NULL, NULL, NULL, NULL, 'J-30567832-1', 'Taller de cocina andina', 10),
    ('CRD-2026-0019', '2026-12-19 10:00:00', 15600.0, 3, 'emitido', NULL, 'cédula de identidad', 'V-25678901', NULL, NULL, NULL, NULL, 'J-31456721-0', 'Paseo a caballo', 23),
    ('CRD-2026-0020', '2026-12-26 09:00:00', 2080.0, 2, 'emitido', NULL, 'cédula de identidad', 'V-18234567', NULL, NULL, NULL, NULL, 'J-30890165-4', 'Desayuno criollo', 13),
    ('CRD-2026-0021', '2026-12-29 10:00:00', 1575.0, 1, 'emitido', NULL, 'pasaporte', 'P-US5512398', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', NULL, NULL, 1),
    ('CRD-2026-0022', '2026-12-08 09:00:00', 8640.0, 2, 'cancelado', NULL, 'cédula de identidad', 'V-17321098', NULL, NULL, NULL, NULL, 'J-31012387-6', 'Traslado en lancha a cayos', 15),
    ('CRD-2026-0023', '2026-11-28 10:00:00', 500.0, 2, 'cancelado', NULL, 'cédula de identidad', 'V-23890123', NULL, NULL, NULL, NULL, 'J-31234509-8', 'Entrada a recinto del Castillo', 17),
    ('CRD-2026-0024', '2026-11-15 10:00:00', 2040.0, 1, 'vencido', NULL, 'pasaporte', 'P-FR2209876', NULL, NULL, NULL, NULL, 'J-30901276-5', 'Taller de chocolatería', 14),
    ('CRD-2026-0025', '2026-11-08 10:00:00', 600.0, 2, 'vencido', NULL, 'cédula de identidad', 'V-21654987', 'Distrito Capital', 'Libertador', 'Altagracia', 'Panteón Nacional', NULL, NULL, 2);

COMMIT;

-- =============================================================================
-- 6. HISTORIAL DE RECORRIDOS, PASOS E INCIDENCIAS · Autores: Carlota y Mauricio
-- =============================================================================
BEGIN;

-- Autor: Carlota
INSERT INTO realiza (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre) VALUES
    ('cédula de identidad', 'V-18234567', 'Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas'),
    ('cédula de identidad', 'V-20111222', 'Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas'),
    ('cédula de identidad', 'V-20111222', 'Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco'),
    ('cédula de identidad', 'V-14789456', 'Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco'),
    ('pasaporte', 'P-US5512398', 'Mérida', 'Libertador', 'Mérida Colonial y Teleférico'),
    ('cédula de identidad', 'V-27345123', 'Mérida', 'Libertador', 'Mérida Colonial y Teleférico'),
    ('pasaporte', 'P-FR2209876', 'Falcón', 'Miranda', 'Ruta Colonial de Coro'),
    ('pasaporte', 'P-AR4567123', 'Falcón', 'Miranda', 'Ruta Colonial de Coro'),
    ('cédula de identidad', 'V-22456789', 'Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar'),
    ('cédula de identidad', 'V-19876543', 'Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná'),
    ('cédula de identidad', 'V-26543210', 'Zulia', 'Maracaibo', 'Ruta Maracucha Histórica'),
    ('pasaporte', 'P-IT7743210', 'Mérida', 'Rangel', 'Ruta de los Páramos Merideños'),
    ('pasaporte', 'P-DE3390876', 'Mérida', 'Rangel', 'Ruta de los Páramos Merideños'),
    ('cédula de identidad', 'V-18234567', 'Distrito Capital', 'Libertador', 'Mi día en Caracas colonial'),
    ('cédula de identidad', 'V-17321098', 'Mérida', 'Libertador', 'Fin de semana en Mérida'),
    ('cédula de identidad', 'V-23890123', 'Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial'),
    ('cédula de identidad', 'V-24012345', 'Lara', 'Iribarren', 'Barquisimeto Devota y Musical'),
    ('cédula de identidad', 'V-21654987', 'Lara', 'Iribarren', 'Barquisimeto Devota y Musical'),
    ('cédula de identidad', 'V-25678901', 'Carabobo', 'Valencia', 'Valencia y Campo de Carabobo'),
    ('pasaporte', 'P-BR8821345', 'Carabobo', 'Valencia', 'Valencia y Campo de Carabobo'),
    ('pasaporte', 'P-DE3390876', 'Aragua', 'Tovar', 'Colonia Tovar y su Herencia Alemana'),
    ('pasaporte', 'P-IT7743210', 'Mérida', 'Libertador', 'Mérida Colonial y Teleférico'),
    ('cédula de identidad', 'V-26543210', 'Zulia', 'Maracaibo', 'Centro de Maracaibo a Pie'),
    ('cédula de identidad', 'V-23890123', 'Nueva Esparta', 'Maneiro', 'Castillos de Margarita'),
    ('cédula de identidad', 'V-17321098', 'Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar');

-- Autor: Carlota · RR-24
INSERT INTO realiza_fecha_hora (tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre, fecha_hora) VALUES
    ('cédula de identidad', 'V-18234567', 'Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', '2026-11-14 09:00:00'),
    ('cédula de identidad', 'V-18234567', 'Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', '2026-11-29 09:30:00'),
    ('cédula de identidad', 'V-20111222', 'Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', '2026-11-21 09:00:00'),
    ('cédula de identidad', 'V-20111222', 'Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco', '2026-11-22 10:00:00'),
    ('cédula de identidad', 'V-14789456', 'Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco', '2026-11-22 10:00:00'),
    ('pasaporte', 'P-US5512398', 'Mérida', 'Libertador', 'Mérida Colonial y Teleférico', '2026-11-28 08:00:00'),
    ('cédula de identidad', 'V-27345123', 'Mérida', 'Libertador', 'Mérida Colonial y Teleférico', '2026-11-10 08:00:00'),
    ('pasaporte', 'P-FR2209876', 'Falcón', 'Miranda', 'Ruta Colonial de Coro', '2026-11-26 08:30:00'),
    ('pasaporte', 'P-AR4567123', 'Falcón', 'Miranda', 'Ruta Colonial de Coro', '2026-11-09 08:00:00'),
    ('cédula de identidad', 'V-22456789', 'Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar', '2026-11-06 08:00:00'),
    ('cédula de identidad', 'V-19876543', 'Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná', '2026-10-20 08:00:00'),
    ('cédula de identidad', 'V-19876543', 'Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná', '2026-11-27 08:00:00'),
    ('cédula de identidad', 'V-26543210', 'Zulia', 'Maracaibo', 'Ruta Maracucha Histórica', '2026-11-30 09:00:00'),
    ('pasaporte', 'P-IT7743210', 'Mérida', 'Rangel', 'Ruta de los Páramos Merideños', '2026-11-12 07:00:00'),
    ('pasaporte', 'P-DE3390876', 'Mérida', 'Rangel', 'Ruta de los Páramos Merideños', '2026-11-13 07:00:00'),
    ('cédula de identidad', 'V-18234567', 'Distrito Capital', 'Libertador', 'Mi día en Caracas colonial', '2026-11-30 09:00:00'),
    ('cédula de identidad', 'V-17321098', 'Mérida', 'Libertador', 'Fin de semana en Mérida', '2026-11-18 08:00:00'),
    ('cédula de identidad', 'V-23890123', 'Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', '2026-11-24 09:00:00'),
    ('cédula de identidad', 'V-24012345', 'Lara', 'Iribarren', 'Barquisimeto Devota y Musical', '2026-11-17 09:00:00'),
    ('cédula de identidad', 'V-21654987', 'Lara', 'Iribarren', 'Barquisimeto Devota y Musical', '2026-11-21 08:30:00'),
    ('cédula de identidad', 'V-25678901', 'Carabobo', 'Valencia', 'Valencia y Campo de Carabobo', '2026-11-19 08:30:00'),
    ('pasaporte', 'P-BR8821345', 'Carabobo', 'Valencia', 'Valencia y Campo de Carabobo', '2026-11-20 08:30:00'),
    ('pasaporte', 'P-DE3390876', 'Aragua', 'Tovar', 'Colonia Tovar y su Herencia Alemana', '2026-12-04 10:00:00'),
    ('pasaporte', 'P-IT7743210', 'Mérida', 'Libertador', 'Mérida Colonial y Teleférico', '2026-11-25 08:00:00'),
    ('cédula de identidad', 'V-26543210', 'Zulia', 'Maracaibo', 'Centro de Maracaibo a Pie', '2026-11-22 09:00:00'),
    ('cédula de identidad', 'V-23890123', 'Nueva Esparta', 'Maneiro', 'Castillos de Margarita', '2026-11-25 09:00:00'),
    ('cédula de identidad', 'V-17321098', 'Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar', '2026-09-08 08:00:00');

-- Autor: Mauricio
INSERT INTO registra (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre) VALUES
    ('cédula de identidad', 'V-18234567', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas'),
    ('cédula de identidad', 'V-18234567', 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas'),
    ('cédula de identidad', 'V-20111222', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador'),
    ('cédula de identidad', 'V-14789456', 'Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño'),
    ('pasaporte', 'P-US5512398', 'Mérida', 'Libertador', 'Milla', 'Teleférico de Mérida (Estación Barinitas)'),
    ('cédula de identidad', 'V-27345123', 'Mérida', 'Libertador', 'Sagrario', 'Plaza Bolívar de Mérida'),
    ('pasaporte', 'P-FR2209876', 'Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro'),
    ('pasaporte', 'P-AR4567123', 'Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro'),
    ('cédula de identidad', 'V-22456789', 'Bolívar', 'Heres', 'Catedral', 'Paseo Orinoco'),
    ('cédula de identidad', 'V-19876543', 'Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia'),
    ('cédula de identidad', 'V-26543210', 'Zulia', 'Maracaibo', 'Bolívar', 'Plaza Bolívar de Maracaibo'),
    ('pasaporte', 'P-IT7743210', 'Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají'),
    ('cédula de identidad', 'V-17321098', 'Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Salto Ángel'),
    ('cédula de identidad', 'V-25678901', 'Miranda', 'El Hatillo', 'El Hatillo', 'Casco Histórico de El Hatillo'),
    ('cédula de identidad', 'V-21654987', 'Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro'),
    ('cédula de identidad', 'V-24012345', 'Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto'),
    ('cédula de identidad', 'V-24012345', 'Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora'),
    ('cédula de identidad', 'V-21654987', 'Lara', 'Iribarren', 'Concepción', 'Obelisco de Barquisimeto'),
    ('cédula de identidad', 'V-25678901', 'Carabobo', 'Valencia', 'Catedral', 'Casa Páez'),
    ('cédula de identidad', 'V-25678901', 'Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo'),
    ('pasaporte', 'P-BR8821345', 'Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo'),
    ('pasaporte', 'P-DE3390876', 'Aragua', 'Tovar', 'Colonia Tovar', 'Casco de la Colonia Tovar'),
    ('pasaporte', 'P-DE3390876', 'Aragua', 'Tovar', 'Colonia Tovar', 'Iglesia San Martín de Tours'),
    ('cédula de identidad', 'V-14789456', 'Carabobo', 'Valencia', 'Catedral', 'Plaza Bolívar de Valencia'),
    ('cédula de identidad', 'V-23890123', 'Nueva Esparta', 'Maneiro', 'Pampatar', 'Castillo San Carlos de Borromeo'),
    ('pasaporte', 'P-IT7743210', 'Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida'),
    ('cédula de identidad', 'V-20111222', 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas'),
    ('cédula de identidad', 'V-27345123', 'Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida'),
    ('cédula de identidad', 'V-19876543', 'Sucre', 'Sucre', 'Altagracia', 'Casa Natal del Mariscal Sucre'),
    ('cédula de identidad', 'V-26543210', 'Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo');

-- Autor: Mauricio · RR-09
INSERT INTO registra_fecha_hora (tipo_doc_visitante, num_doc_visitante, hito_estado, hito_municipio, hito_parroquia, hito_nombre, fecha_hora) VALUES
    ('cédula de identidad', 'V-18234567', 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas', '2026-11-14 10:35:00'),
    ('cédula de identidad', 'V-18234567', 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas', '2026-11-14 09:10:00'),
    ('cédula de identidad', 'V-18234567', 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas', '2026-11-29 09:40:00'),
    ('cédula de identidad', 'V-20111222', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', '2026-11-21 11:06:00'),
    ('cédula de identidad', 'V-14789456', 'Distrito Capital', 'Libertador', 'Santa Teresa', 'Teatro Teresa Carreño', '2026-11-22 10:12:00'),
    ('pasaporte', 'P-US5512398', 'Mérida', 'Libertador', 'Milla', 'Teleférico de Mérida (Estación Barinitas)', '2026-11-28 09:45:00'),
    ('cédula de identidad', 'V-27345123', 'Mérida', 'Libertador', 'Sagrario', 'Plaza Bolívar de Mérida', '2026-11-10 08:20:00'),
    ('pasaporte', 'P-FR2209876', 'Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro', '2026-11-26 11:00:00'),
    ('pasaporte', 'P-AR4567123', 'Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', '2026-11-09 08:30:00'),
    ('cédula de identidad', 'V-22456789', 'Bolívar', 'Heres', 'Catedral', 'Paseo Orinoco', '2026-11-06 09:30:00'),
    ('cédula de identidad', 'V-19876543', 'Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia', '2026-11-27 09:00:00'),
    ('cédula de identidad', 'V-26543210', 'Zulia', 'Maracaibo', 'Bolívar', 'Plaza Bolívar de Maracaibo', '2026-11-30 09:20:00'),
    ('pasaporte', 'P-IT7743210', 'Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají', '2026-11-12 08:30:00'),
    ('cédula de identidad', 'V-17321098', 'Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Salto Ángel', '2026-09-05 07:00:00'),
    ('cédula de identidad', 'V-25678901', 'Miranda', 'El Hatillo', 'El Hatillo', 'Casco Histórico de El Hatillo', '2026-11-07 10:30:00'),
    ('cédula de identidad', 'V-21654987', 'Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', '2026-11-16 09:00:00'),
    ('cédula de identidad', 'V-24012345', 'Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', '2026-11-17 10:16:00'),
    ('cédula de identidad', 'V-24012345', 'Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora', '2026-11-17 12:00:00'),
    ('cédula de identidad', 'V-21654987', 'Lara', 'Iribarren', 'Concepción', 'Obelisco de Barquisimeto', '2026-11-21 10:00:00'),
    ('cédula de identidad', 'V-25678901', 'Carabobo', 'Valencia', 'Catedral', 'Casa Páez', '2026-11-19 10:10:00'),
    ('cédula de identidad', 'V-25678901', 'Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', '2026-11-19 13:00:00'),
    ('pasaporte', 'P-BR8821345', 'Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo', '2026-11-20 10:00:00'),
    ('pasaporte', 'P-DE3390876', 'Aragua', 'Tovar', 'Colonia Tovar', 'Casco de la Colonia Tovar', '2026-12-04 10:30:00'),
    ('pasaporte', 'P-DE3390876', 'Aragua', 'Tovar', 'Colonia Tovar', 'Iglesia San Martín de Tours', '2026-12-04 11:15:00'),
    ('cédula de identidad', 'V-14789456', 'Carabobo', 'Valencia', 'Catedral', 'Plaza Bolívar de Valencia', '2026-11-28 09:30:00'),
    ('cédula de identidad', 'V-23890123', 'Nueva Esparta', 'Maneiro', 'Pampatar', 'Castillo San Carlos de Borromeo', '2026-11-25 09:20:00'),
    ('pasaporte', 'P-IT7743210', 'Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', '2026-11-25 08:40:00'),
    ('cédula de identidad', 'V-20111222', 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas', '2026-11-21 09:20:00'),
    ('cédula de identidad', 'V-27345123', 'Mérida', 'Libertador', 'Sagrario', 'Catedral de Mérida', '2026-11-10 08:50:00'),
    ('cédula de identidad', 'V-19876543', 'Sucre', 'Sucre', 'Altagracia', 'Casa Natal del Mariscal Sucre', '2026-11-27 10:30:00'),
    ('cédula de identidad', 'V-26543210', 'Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', '2026-11-30 09:50:00');

-- Autor: Mauricio · RR-39, RR-40, RR-41, RR-42, RR-43, RR-44, RR-52
INSERT INTO incidencia (numero_reporte, fecha_hora_deteccion, fecha_estimada_resolucion, narrativa, estado, severidad, fecha_prorroga, justificacion, id_generador, hito_estado, hito_municipio, hito_parroquia, hito_nombre, via_estado, via_municipio, via_nombre, tramo_inicio_latitud, tramo_inicio_longitud, tramo_fin_latitud, tramo_fin_longitud, rif_verifica, rif_cierra) VALUES
    (1, '2026-11-23 09:15', '2027-02-10', 'Cierre de la calle Vargas por trabajos de repavimentación.', 'activo', 'medio', NULL, NULL, 30, NULL, NULL, NULL, NULL, 'Mérida', 'Libertador', 'Calle 23 Vargas', 8.5902, -71.157, 8.5896, -71.155, 'G-20000404-3', NULL),
    (2, '2026-11-28 15:40', '2027-02-05', 'Derrumbe parcial de un muro en el paseo de acceso al castillo.', 'activo', 'crítico', '2027-02-20', 'La cuadrilla requiere materiales adicionales.', 27, 'Sucre', 'Sucre', 'Santa Inés', 'Castillo de Santa María de la Cabeza', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'G-20000101-0', NULL),
    (3, '2026-12-01 11:00', '2027-02-15', 'Luminarias dañadas en el ingreso al teatro.', 'activo', 'bajo', NULL, NULL, 27, 'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'G-20000101-0', NULL),
    (4, '2026-12-04 08:30', '2027-02-12', 'Socavón en la avenida Perimetral que dificulta el paso de autobuses.', 'preliminar', 'medio', NULL, NULL, 7, NULL, NULL, NULL, NULL, 'Sucre', 'Sucre', 'Av. Perimetral', 10.469, -64.181, 10.471, -64.174, NULL, NULL),
    (5, '2026-12-05 07:45', '2027-02-08', 'Sendero resbaladizo por lluvias, riesgo de caída en el tramo de escalinatas.', 'preliminar', 'medio', NULL, NULL, 21, NULL, NULL, NULL, NULL, 'Mérida', 'Libertador', 'Sendero Sierra Nevada', 8.557, -71.088, 8.5545, -71.07, NULL, NULL),
    (6, '2026-11-06 10:00', '2026-11-13', 'Rotura de tubería que inundó el área de acceso a la capilla.', 'resuelto', 'medio', NULL, NULL, 11, 'Mérida', 'Rangel', 'San Rafael', 'Capilla de Piedra de San Rafael de Mucuchíes', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'G-20000404-3', 'G-20000404-3'),
    (7, '2026-10-18 14:00', '2026-11-02', 'Árbol caído sobre la vía hacia Los Médanos.', 'resuelto', 'bajo', NULL, NULL, 23, NULL, NULL, NULL, NULL, 'Falcón', 'Miranda', 'Av. Los Médanos', 11.415, -69.68, 11.418, -69.676, 'G-20000505-4', 'G-20000505-4'),
    (8, '2026-12-02 13:20', '2027-02-03', 'Pintura vandálica en la fachada.', 'activo', 'bajo', '2027-02-24', 'Se espera la autorización para la restauración.', 28, 'Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'G-20000202-1', NULL),
    (9, '2026-11-25 09:00', '2027-03-15', 'Filtraciones en el techo que dañan la fachada de la casa.', 'activo', 'crítico', NULL, NULL, 31, 'Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'G-20000505-4', NULL),
    (10, '2026-11-18 06:40', '2027-02-10', 'Deslizamiento de tierra que ocupa un canal de la carretera.', 'activo', 'crítico', '2027-03-10', 'Las lluvias retrasaron la remoción del material.', 22, NULL, NULL, NULL, NULL, 'Mérida', 'Rangel', 'Carretera Trasandina', 8.812, -70.93, 8.806, -70.905, 'G-20000404-3', NULL),
    (11, '2026-12-05 18:10', '2027-02-01', 'Reflectores apagados en la base del obelisco.', 'preliminar', 'bajo', NULL, NULL, 33, 'Lara', 'Iribarren', 'Concepción', 'Obelisco de Barquisimeto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
    (12, '2026-12-03 12:30', '2027-02-06', 'Ramas caídas y neblina densa en las curvas altas.', 'preliminar', 'medio', NULL, NULL, 14, NULL, NULL, NULL, NULL, 'Aragua', 'Girardot', 'Carretera Maracay - Choroní', 10.341, -67.69, 10.352, -67.682, NULL, NULL),
    (13, '2026-10-22 08:00', '2026-11-05', 'Hundimiento del pavimento frente a la estación del metro.', 'resuelto', 'medio', '2026-11-12', 'Se amplió la reparación del colector.', 38, NULL, NULL, NULL, NULL, 'Carabobo', 'Valencia', 'Av. Bolívar Norte', 10.1752, -68.0047, 10.178, -68.0044, 'G-20000808-7', 'G-20000808-7'),
    (14, '2026-11-17 10:40', '2026-11-24', 'Fallas eléctricas en la nave lateral de la catedral.', 'resuelto', 'bajo', NULL, NULL, 8, 'Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'G-20000707-6', 'G-20000707-6'),
    (15, '2026-11-30 10:00', '2027-04-30', 'Restauración de la muralla norte; el acceso al mirador está cerrado.', 'activo', 'medio', NULL, NULL, 38, 'Carabobo', 'Puerto Cabello', 'Fraternidad', 'Fortín Solano', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'G-20000808-7', NULL),
    (16, '2026-11-20 07:30', '2027-02-18', 'Huecos profundos en la calzada; se recomienda vehículo 4x4.', 'activo', 'medio', NULL, NULL, 24, NULL, NULL, NULL, NULL, 'Bolívar', 'Gran Sabana', 'Carretera Troncal 10', 4.72, -61.08, 4.69, -61.1, 'G-20000202-1', NULL),
    (17, '2026-12-02 09:10', '2027-01-30', 'Desechos acumulados en el sendero que rodea la laguna.', 'preliminar', 'bajo', NULL, NULL, 17, 'Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
    (18, '2026-10-10 16:00', '2026-10-25', 'Cables eléctricos caídos sobre la calle.', 'resuelto', 'crítico', NULL, NULL, 23, NULL, NULL, NULL, NULL, 'Falcón', 'Miranda', 'Calle Colón', 11.4043, -69.6738, 11.405, -69.6729, 'G-20000505-4', 'G-20000505-4'),
    (19, '2026-11-26 11:20', '2027-01-29', 'Semáforos sin servicio en dos cruces de la avenida.', 'activo', 'bajo', '2027-02-26', 'Los repuestos llegan en febrero.', 32, NULL, NULL, NULL, NULL, 'Zulia', 'Maracaibo', 'Av. 5 de Julio', 10.665, -71.62, 10.664, -71.611, 'G-20000606-5', NULL),
    (20, '2026-12-05 11:00', '2027-01-31', 'Grieta en una viga del corredor principal de la casa.', 'preliminar', 'crítico', NULL, NULL, 3, 'Carabobo', 'Valencia', 'Catedral', 'Casa Páez', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);

COMMIT;

-- =============================================================================
-- 7. EVALUACIONES · Autor: Luis
-- =============================================================================
BEGIN;

-- Autor: Luis · RR-45, RR-46, RR-47, RR-48, RR-49
INSERT INTO evaluacion (codigo_resena, calificacion, indice_seguridad, fecha_emision, opinion, verificacion_recorrido, tipo_doc_visitante, num_doc_visitante, ruta_estado, ruta_municipio, ruta_nombre, hito_estado, hito_municipio, hito_parroquia, hito_nombre) VALUES
    ('RES-0001', 5, 5, '2026-11-15', 'Excelente recorrido, el guía conocía cada detalle.', TRUE, 'cédula de identidad', 'V-18234567', 'Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', NULL, NULL, NULL, NULL),
    ('RES-0002', 4, 5, '2026-11-22', 'Muy bien organizado y seguro.', TRUE, 'cédula de identidad', 'V-20111222', 'Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas', NULL, NULL, NULL, NULL),
    ('RES-0003', 5, 4, '2026-11-23', 'Una noche cultural inolvidable.', TRUE, 'cédula de identidad', 'V-14789456', 'Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco', NULL, NULL, NULL, NULL),
    ('RES-0004', 4, 4, '2026-11-29', 'El teleférico y la ciudad valen la pena.', TRUE, 'pasaporte', 'P-US5512398', 'Mérida', 'Libertador', 'Mérida Colonial y Teleférico', NULL, NULL, NULL, NULL),
    ('RES-0005', 3, 3, '2026-11-11', 'Buena ruta, pero el tramo de la calle Vargas estaba cerrado.', TRUE, 'cédula de identidad', 'V-27345123', 'Mérida', 'Libertador', 'Mérida Colonial y Teleférico', NULL, NULL, NULL, NULL),
    ('RES-0006', 5, 4, '2026-11-27', 'Coro es una joya patrimonial.', TRUE, 'pasaporte', 'P-FR2209876', 'Falcón', 'Miranda', 'Ruta Colonial de Coro', NULL, NULL, NULL, NULL),
    ('RES-0007', 4, 4, '2026-11-10', 'Casco colonial muy bien conservado.', TRUE, 'pasaporte', 'P-AR4567123', 'Falcón', 'Miranda', 'Ruta Colonial de Coro', NULL, NULL, NULL, NULL),
    ('RES-0008', 4, 5, '2026-11-07', 'Paseo Orinoco tranquilo y limpio.', TRUE, 'cédula de identidad', 'V-22456789', NULL, NULL, NULL, 'Bolívar', 'Heres', 'Catedral', 'Paseo Orinoco'),
    ('RES-0009', 5, 4, '2026-11-28', 'Los castillos son impresionantes.', TRUE, 'cédula de identidad', 'V-19876543', 'Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná', NULL, NULL, NULL, NULL),
    ('RES-0010', 4, 4, '2026-12-01', 'Recorrido agradable por el centro de Maracaibo.', TRUE, 'cédula de identidad', 'V-26543210', 'Zulia', 'Maracaibo', 'Ruta Maracucha Histórica', NULL, NULL, NULL, NULL),
    ('RES-0011', 5, 5, '2026-11-14', 'La Catedral es preciosa.', TRUE, 'cédula de identidad', 'V-18234567', NULL, NULL, NULL, 'Distrito Capital', 'Libertador', 'Catedral', 'Catedral de Caracas'),
    ('RES-0012', 5, 3, '2026-11-13', 'Paisaje de páramo espectacular, hay que ir abrigado.', TRUE, 'pasaporte', 'P-IT7743210', NULL, NULL, NULL, 'Mérida', 'Rangel', 'Apartaderos', 'Laguna de Mucubají'),
    ('RES-0013', 4, 3, '2026-11-08', 'Bonito pueblo, algo concurrido.', TRUE, 'cédula de identidad', 'V-25678901', NULL, NULL, NULL, 'Miranda', 'El Hatillo', 'El Hatillo', 'Casco Histórico de El Hatillo'),
    ('RES-0014', 3, 2, '2026-09-06', 'El acceso al salto fue difícil.', TRUE, 'cédula de identidad', 'V-17321098', NULL, NULL, NULL, 'Bolívar', 'Gran Sabana', 'Santa Elena de Uairén', 'Salto Ángel'),
    ('RES-0015', 4, 4, '2026-11-14', 'Plaza muy cuidada.', TRUE, 'cédula de identidad', 'V-18234567', NULL, NULL, NULL, 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas'),
    ('RES-0016', 5, 4, '2026-11-17', 'Muy buena atención en la catedral.', TRUE, 'cédula de identidad', 'V-21654987', NULL, NULL, NULL, 'Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro'),
    ('RES-0017', 5, 4, '2026-11-18', 'La visita a los templos estuvo muy bien guiada.', TRUE, 'cédula de identidad', 'V-24012345', 'Lara', 'Iribarren', 'Barquisimeto Devota y Musical', NULL, NULL, NULL, NULL),
    ('RES-0018', 4, 3, '2026-11-22', 'Buena ruta; el tramo del obelisco necesita más señales.', TRUE, 'cédula de identidad', 'V-21654987', 'Lara', 'Iribarren', 'Barquisimeto Devota y Musical', NULL, NULL, NULL, NULL),
    ('RES-0019', 5, 5, '2026-11-20', 'El Campo de Carabobo emociona.', TRUE, 'cédula de identidad', 'V-25678901', 'Carabobo', 'Valencia', 'Valencia y Campo de Carabobo', NULL, NULL, NULL, NULL),
    ('RES-0020', 4, 4, '2026-11-21', 'Historia bien contada y traslado puntual.', TRUE, 'pasaporte', 'P-BR8821345', 'Carabobo', 'Valencia', 'Valencia y Campo de Carabobo', NULL, NULL, NULL, NULL),
    ('RES-0021', 5, 5, '2026-12-05', 'Arquitectura y comida que me recordaron a mi tierra.', TRUE, 'pasaporte', 'P-DE3390876', 'Aragua', 'Tovar', 'Colonia Tovar y su Herencia Alemana', NULL, NULL, NULL, NULL),
    ('RES-0022', 3, 4, '2026-11-26', 'Bonita ciudad, aunque hubo mucha espera en el teleférico.', TRUE, 'pasaporte', 'P-IT7743210', 'Mérida', 'Libertador', 'Mérida Colonial y Teleférico', NULL, NULL, NULL, NULL),
    ('RES-0023', 4, 4, '2026-11-26', 'Los castillos se recorren bien en una mañana.', TRUE, 'cédula de identidad', 'V-23890123', 'Nueva Esparta', 'Maneiro', 'Castillos de Margarita', NULL, NULL, NULL, NULL),
    ('RES-0024', 5, 5, '2026-11-18', 'La Catedral de Barquisimeto tiene un diseño único.', TRUE, 'cédula de identidad', 'V-24012345', NULL, NULL, NULL, 'Lara', 'Iribarren', 'Catedral', 'Catedral de Barquisimeto'),
    ('RES-0025', 4, 4, '2026-11-18', 'Santuario ordenado y con buena atención.', TRUE, 'cédula de identidad', 'V-24012345', NULL, NULL, NULL, 'Lara', 'Iribarren', 'Santa Rosa', 'Santuario de la Divina Pastora'),
    ('RES-0026', 4, 3, '2026-11-20', 'Casa Páez conserva murales muy interesantes.', TRUE, 'cédula de identidad', 'V-25678901', NULL, NULL, NULL, 'Carabobo', 'Valencia', 'Catedral', 'Casa Páez'),
    ('RES-0027', 5, 5, '2026-11-21', 'El cambio de guardia vale la visita.', TRUE, 'pasaporte', 'P-BR8821345', NULL, NULL, NULL, 'Carabobo', 'Libertador', 'Tocuyito', 'Campo de Carabobo'),
    ('RES-0028', 2, 3, '2026-11-22', 'De noche falta iluminación en el obelisco.', TRUE, 'cédula de identidad', 'V-21654987', NULL, NULL, NULL, 'Lara', 'Iribarren', 'Concepción', 'Obelisco de Barquisimeto'),
    ('RES-0029', 5, 4, '2026-11-28', 'La casa natal está muy bien conservada.', TRUE, 'cédula de identidad', 'V-19876543', NULL, NULL, NULL, 'Sucre', 'Sucre', 'Altagracia', 'Casa Natal del Mariscal Sucre'),
    ('RES-0030', 3, 4, '2026-12-01', 'La fachada tenía pintadas, pero el interior es hermoso.', TRUE, 'cédula de identidad', 'V-26543210', NULL, NULL, NULL, 'Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo');

COMMIT;

-- >>>>> 07_consultas.sql

-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  07_consultas.sql · Vistas de las 7 consultas de valor agregado (vc01 a vc07)
--  y vistas de lectura de la aplicación (va_*).
--  Los parámetros de cada consulta son el WHERE que se aplica sobre la vista;
--  cada una trae un ejemplo de uso. Si el parámetro es una posición libre (C03 y
--  C05), el cálculo va en la consulta que ejecuta web/server.js sobre la vista.
--  Las vistas no muestran contraseñas. Las que tienen datos de un actor
--  (va_perfil_*, va_historial, va_credencial) las filtra el servidor con la
--  sesión iniciada.
-- =============================================================================

-- RR-44: incidencias vigentes: activas cuya fecha límite (la prórroga o, si no
-- hay, la fecha estimada) no ha pasado. La usan v_parada_via y los reportes.
-- Autor: Mauricio
CREATE VIEW v_incidencia_vigente AS
SELECT numero_reporte, severidad, fecha_hora_deteccion, hito_estado, hito_municipio, hito_parroquia, hito_nombre,
       via_estado, via_municipio, via_nombre
  FROM incidencia
 WHERE estado = 'activo'
   AND ((fecha_prorroga IS NULL AND fecha_estimada_resolucion >= CURRENT_DATE)   -- excepción: CURRENT_DATE para comparar con hoy
     OR fecha_prorroga >= CURRENT_DATE);   -- excepción: CURRENT_DATE para comparar con hoy

-- Vías adyacentes a cada parada, su estado y sus incidencias vigentes. La usan
-- vc06 y fn_parada_habilitada.
-- Autor: Carlota
CREATE VIEW v_parada_via AS
SELECT a.codigo_terminal, a.via_estado, a.via_municipio, a.via_nombre, v.estado_habilitacion,
       (SELECT COUNT(*) FROM v_incidencia_vigente i
         WHERE i.via_estado = a.via_estado AND i.via_municipio = a.via_municipio
           AND i.via_nombre = a.via_nombre) AS incidencias_vigentes
  FROM adyacente_a a
  JOIN via v
    ON v.nombre_estado = a.via_estado AND v.nombre_municipio = a.via_municipio AND v.nombre = a.via_nombre;

-- =============================================================================
-- 1. CONSULTAS DE VALOR AGREGADO
-- =============================================================================

-- C01 · RF-VA-01: ficha de un hito (ubicación, estado, categorías) y las rutas
-- donde está incluido. Una fila por cada categoría y ruta.
-- Uso: SELECT * FROM vc01_ficha_hito WHERE hito = 'Catedral de Caracas';
-- Autor: Mauricio
CREATE VIEW vc01_ficha_hito AS
SELECT h.nombre_estado AS estado, h.nombre_municipio AS municipio, h.nombre_parroquia AS parroquia,
       h.nombre AS hito, h.latitud, h.longitud, h.elevacion, h.estado_operativo, h.libre_acceso,
       c.nombre_categoria AS categoria,
       i.ruta_estado, i.ruta_municipio, i.ruta_nombre, i.orden AS orden_en_ruta
  FROM hito h
  LEFT JOIN clasificado_en c
    ON c.hito_estado = h.nombre_estado AND c.hito_municipio = h.nombre_municipio
   AND c.hito_parroquia = h.nombre_parroquia AND c.hito_nombre = h.nombre
  LEFT JOIN incluye_hito i
    ON i.hito_estado = h.nombre_estado AND i.hito_municipio = h.nombre_municipio
   AND i.hito_parroquia = h.nombre_parroquia AND i.hito_nombre = h.nombre
 ORDER BY h.nombre, h.nombre_estado, c.nombre_categoria, i.ruta_nombre;

-- C01 · RF-VA-01: horario de visita del hito, una fila por día.
-- Uso: SELECT * FROM vc01_horario_hito WHERE hito = 'Catedral de Caracas';
-- Autor: Mauricio
CREATE VIEW vc01_horario_hito AS
SELECT hito_estado AS estado, hito_municipio AS municipio, hito_parroquia AS parroquia, hito_nombre AS hito,
       dia_semana, hora_apertura, hora_cierre
  FROM horario_visita;

-- C02 · RF-VA-02: rutas de una categoría dentro de un estado o municipio.
-- Uso: SELECT * FROM vc02_rutas_categoria WHERE categoria = 'histórico' AND estado = 'Mérida';
-- Autor: Carlota
CREATE VIEW vc02_rutas_categoria AS
SELECT c.nombre_categoria AS categoria, r.nombre_estado AS estado, r.nombre_municipio AS municipio,
       r.nombre AS ruta, r.nivel_dificultad, r.duracion_estimada, r.mejor_horario_inicio,
       (SELECT COUNT(*) FROM incluye_hito i
         WHERE i.ruta_estado = r.nombre_estado AND i.ruta_municipio = r.nombre_municipio
           AND i.ruta_nombre = r.nombre) AS hitos,
       (SELECT COUNT(*) FROM incluye_parada p
         WHERE p.ruta_estado = r.nombre_estado AND p.ruta_municipio = r.nombre_municipio
           AND p.ruta_nombre = r.nombre) AS paradas
  FROM ruta r
  JOIN categoriza c
    ON c.ruta_estado = r.nombre_estado AND c.ruta_municipio = r.nombre_municipio AND c.ruta_nombre = r.nombre
 ORDER BY c.nombre_categoria, r.nombre_estado, r.nombre_municipio, r.nombre;

-- Apoyo de C03: distancia de cada servicio a cada hito de cada ruta.
-- Autor: Luis
CREATE VIEW v_servicio_hito_ruta AS
SELECT i.ruta_estado, i.ruta_municipio, i.ruta_nombre, i.hito_nombre, s.rif_comercio, s.nombre AS servicio,
       s.tipologia, c.razon_social, c.latitud, c.longitud, c.hora_apertura, c.hora_cierre,
       fn_distancia_km(c.latitud, c.longitud, h.latitud, h.longitud) AS distancia_km
  FROM incluye_hito i
  JOIN hito h
    ON h.nombre_estado = i.hito_estado AND h.nombre_municipio = i.hito_municipio
   AND h.nombre_parroquia = i.hito_parroquia AND h.nombre = i.hito_nombre
 CROSS JOIN servicio s
  JOIN comercio c ON c.rif = s.rif_comercio;

-- C03 · RF-VA-03: servicios de una tipología a lo largo de una ruta. Muestra el
-- hito de la ruta más cercano al servicio (distancia_km) y la distancia y el
-- tiempo estimado de llegada desde el inicio de la ruta, que es su hito de orden 1.
-- Uso: SELECT * FROM vc03_servicios_recorrido
--       WHERE ruta_nombre = 'Ruta Colonial de Coro' AND tipologia = 'alojamiento' AND distancia_km <= 5;
-- Desde la posición actual (latitud 11.40, longitud -69.67):
--      SELECT servicio, comercio,
--             fn_distancia_km(11.40, -69.67, latitud, longitud) AS distancia_km_desde_posicion,
--             fn_minutos_traslado(fn_distancia_km(11.40, -69.67, latitud, longitud)) AS tiempo_estimado_min_desde_posicion
--        FROM vc03_servicios_recorrido
--       WHERE ruta_nombre = 'Ruta Colonial de Coro' AND tipologia = 'alojamiento'
--       ORDER BY distancia_km_desde_posicion;
-- Autor: Luis
CREATE VIEW vc03_servicios_recorrido AS
SELECT x.ruta_estado, x.ruta_municipio, x.ruta_nombre, x.tipologia, x.servicio, x.rif_comercio,
       x.razon_social AS comercio, x.latitud, x.longitud, x.hora_apertura, x.hora_cierre,
       x.hito_nombre AS hito_mas_cercano, x.distancia_km, i.hito_nombre AS hito_inicio,
       fn_distancia_km(h.latitud, h.longitud, x.latitud, x.longitud) AS distancia_km_desde_inicio,
       fn_minutos_traslado(fn_distancia_km(h.latitud, h.longitud, x.latitud, x.longitud)) AS tiempo_estimado_min_desde_inicio
  FROM v_servicio_hito_ruta x
  LEFT JOIN incluye_hito i
    ON i.ruta_estado = x.ruta_estado AND i.ruta_municipio = x.ruta_municipio AND i.ruta_nombre = x.ruta_nombre
   AND i.orden = 1
  LEFT JOIN hito h
    ON h.nombre_estado = i.hito_estado AND h.nombre_municipio = i.hito_municipio
   AND h.nombre_parroquia = i.hito_parroquia AND h.nombre = i.hito_nombre
 WHERE x.distancia_km <= ALL (SELECT y.distancia_km FROM v_servicio_hito_ruta y
                               WHERE y.ruta_estado = x.ruta_estado AND y.ruta_municipio = x.ruta_municipio
                                 AND y.ruta_nombre = x.ruta_nombre AND y.rif_comercio = x.rif_comercio
                                 AND y.servicio = x.servicio)
 ORDER BY x.ruta_nombre, distancia_km_desde_inicio;

-- C04 · RF-VA-04: calificación y seguridad promedio de cada ruta evaluada.
-- Uso: SELECT * FROM vc04_promedio_ruta WHERE ruta_nombre = 'Ruta Colonial de Coro';
-- Autor: Luis
CREATE VIEW vc04_promedio_ruta AS
SELECT ruta_estado, ruta_municipio, ruta_nombre, COUNT(*) AS evaluaciones,
       AVG(calificacion) AS calificacion_promedio, AVG(indice_seguridad) AS seguridad_promedio
  FROM evaluacion
 WHERE ruta_nombre IS NOT NULL
 GROUP BY ruta_estado, ruta_municipio, ruta_nombre;

-- C04 · RF-VA-04: cada valoración de la ruta junto a los promedios.
-- Uso: SELECT * FROM vc04_valoraciones_ruta WHERE ruta_nombre = 'Ruta Colonial de Coro';
-- Autor: Luis
CREATE VIEW vc04_valoraciones_ruta AS
SELECT e.ruta_estado, e.ruta_municipio, e.ruta_nombre, e.codigo_resena, e.fecha_emision, e.calificacion,
       e.indice_seguridad, e.opinion, e.verificacion_recorrido,
       p.evaluaciones, p.calificacion_promedio, p.seguridad_promedio
  FROM evaluacion e
  JOIN vc04_promedio_ruta p
    ON p.ruta_estado = e.ruta_estado AND p.ruta_municipio = e.ruta_municipio AND p.ruta_nombre = e.ruta_nombre
 ORDER BY e.fecha_emision DESC, e.codigo_resena;

-- C05 · RF-VA-05: realidad aumentada. Una fila por anclaje e hipervínculo, con los
-- datos que necesita la cámara. El origen es una posición libre (latitud, longitud
-- y elevación): la distancia se calcula en la consulta, no en la vista.
-- Uso (origen 10.5061, -66.9146, elevación 900 m, hasta 1000 m de distancia):
--      SELECT id_recurso_3d, hito, hipervinculo,
--             fn_distancia_km(10.5061, -66.9146, latitud, longitud) * 1000 AS distancia_m,
--             900 - altitud_suelo AS diferencia_elevacion_m,
--             fn_distancia_km(10.5061, -66.9146, latitud, longitud) * 1000 <= radio_activacion AS dentro_radio
--        FROM vc05_anclajes
--       WHERE fn_distancia_km(10.5061, -66.9146, latitud, longitud) * 1000 <= 1000
--       ORDER BY distancia_m;
-- Autor: Mauricio
CREATE VIEW vc05_anclajes AS
SELECT a.id_recurso_3d, a.hito_estado AS estado, a.hito_municipio AS municipio, a.hito_parroquia AS parroquia,
       a.hito_nombre AS hito, a.latitud, a.longitud, a.altitud_suelo, a.azimut, a.inclinacion, a.rotacion,
       a.radio_activacion, a.escala, l.hipervinculo
  FROM anclaje a
  LEFT JOIN anclaje_hipervinculo l ON l.id_recurso_3d = a.id_recurso_3d
 ORDER BY a.id_recurso_3d, l.hipervinculo;

-- Apoyo de C06: vías que comparten una parada y una ruta.
-- Autor: Carlota
CREATE VIEW v_via_compartida AS
SELECT t.ruta_estado, t.ruta_municipio, t.ruta_nombre, v.codigo_terminal, v.via_nombre,
       v.estado_habilitacion, v.incidencias_vigentes
  FROM v_parada_via v
  JOIN transcurrido t
    ON t.via_estado = v.via_estado AND t.via_municipio = v.via_municipio AND t.via_nombre = v.via_nombre;

-- C06 · RF-VA-06: todas las paradas de una ruta y la verificación de la vía que
-- comparten con ella (RR-14, RR-15 y RR-44). Está habilitada para transbordo si la
-- parada está activa y esa vía está habilitada y sin incidencias vigentes. Si
-- comparten varias vías sale una fila por vía; si no comparten ninguna, la vía
-- sale NULL y la parada no está habilitada.
-- Uso: SELECT * FROM vc06_paradas_ruta WHERE ruta_nombre = 'Ruta Colonial de Coro';
-- Autor: Carlota
CREATE VIEW vc06_paradas_ruta AS
SELECT i.ruta_estado, i.ruta_municipio, i.ruta_nombre, i.orden, p.codigo_terminal, p.nombre AS parada,
       p.nombre_modalidad, p.estado_operativo, p.hora_apertura, p.hora_cierre, p.tarifa_basica,
       p.adecuacion_discapacidad, p.estado_operativo = 'activa' AS parada_activa, w.via_nombre AS via_compartida,
       (w.via_nombre IS NOT NULL AND w.estado_habilitacion = 'habilitada') AS via_habilitada,
       w.incidencias_vigentes,
       (p.estado_operativo = 'activa' AND w.via_nombre IS NOT NULL AND w.estado_habilitacion = 'habilitada'
        AND w.incidencias_vigentes = 0) AS habilitada_transbordo
  FROM incluye_parada i
  JOIN parada p ON p.codigo_terminal = i.codigo_terminal
  LEFT JOIN v_via_compartida w
    ON w.ruta_estado = i.ruta_estado AND w.ruta_municipio = i.ruta_municipio AND w.ruta_nombre = i.ruta_nombre
   AND w.codigo_terminal = i.codigo_terminal
 ORDER BY i.ruta_nombre, i.orden, w.via_nombre;

-- C07 · RF-VA-07: datos de una credencial por su código y si se puede canjear.
-- Uso: SELECT * FROM vc07_credencial WHERE codigo_verificacion = 'CRD-2026-0004';
-- Autor: Luis
CREATE VIEW vc07_credencial AS
SELECT c.codigo_verificacion, c.estado, c.fecha_hora_visita, v.primer_nombre, v.primer_apellido,
       c.hito_nombre, m.razon_social AS comercio, c.nombre_servicio, c.cantidad_beneficiarios, c.monto_abonado,
       mv.razon_social AS validador_comercio, g.num_registro_turistico AS validador_guia,
       fn_validar_credencial(c.codigo_verificacion) AS canjeable
  FROM credencial c
  JOIN visitante v ON v.tipo_documento = c.tipo_doc_visitante AND v.numero_documento = c.num_doc_visitante
  LEFT JOIN comercio m ON m.rif = c.rif_comercio
  LEFT JOIN comercio mv ON mv.id_validador = c.id_validador
  LEFT JOIN guia g ON g.id_validador = c.id_validador;

-- C07 · RF-VA-07: experiencias vigentes hoy en un recorrido.
-- Uso: SELECT * FROM vc07_experiencias_vigentes WHERE ruta_nombre = 'Ruta Colonial de Coro';
-- Autor: Luis
CREATE VIEW vc07_experiencias_vigentes AS
SELECT e.ruta_estado, e.ruta_municipio, e.ruta_nombre, e.titulo, e.descripcion, e.precio_total,
       e.porcentaje_descuento, e.cupo_maximo, e.fecha_activacion, e.fecha_vencimiento, e.codigo_promocional,
       c.razon_social AS comercio
  FROM experiencia e
  JOIN comercio c ON c.rif = e.rif_comercio
 WHERE e.fecha_activacion <= CURRENT_DATE   -- excepción: CURRENT_DATE para comparar con hoy
   AND (e.fecha_vencimiento IS NULL OR e.fecha_vencimiento >= CURRENT_DATE)   -- excepción: CURRENT_DATE para comparar con hoy
 ORDER BY e.fecha_activacion DESC, e.titulo;

-- =============================================================================
-- 2. VISTAS DE LA APLICACIÓN
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 2.1 Territorio y catálogos
-- -----------------------------------------------------------------------------
-- Autor: Mauricio
CREATE VIEW va_territorio AS
SELECT nombre_estado AS estado, nombre_municipio AS municipio, nombre AS parroquia
  FROM parroquia
 ORDER BY nombre_estado, nombre_municipio, nombre;

-- Autor: Mauricio
CREATE VIEW va_categoria AS
SELECT nombre FROM categoria ORDER BY nombre;

-- Autor: Carlota
CREATE VIEW va_modalidad AS
SELECT m.nombre, (SELECT COUNT(*) FROM prefiere p WHERE p.nombre_modalidad = m.nombre) AS rutas
  FROM modalidad m
 ORDER BY m.nombre;

-- Autor: Luis
CREATE VIEW va_idioma AS
SELECT i.nombre,
       (SELECT COUNT(*) FROM visitante v WHERE v.idioma_nativo = i.nombre) AS visitantes,
       (SELECT COUNT(*) FROM domina d WHERE d.nombre_idioma = i.nombre) AS guias
  FROM idioma i
 ORDER BY i.nombre;

-- -----------------------------------------------------------------------------
-- 2.2 Patrimonio (los anclajes de realidad aumentada se leen con vc05_anclajes)
-- -----------------------------------------------------------------------------
-- Autor: Mauricio
CREATE VIEW va_hito_evento AS
SELECT p.hito_estado, p.hito_municipio, p.hito_parroquia, p.hito_nombre, e.nombre, e.fecha_inicio, e.fecha_fin
  FROM programa p
  JOIN evento e ON e.nombre = p.nombre_evento
 ORDER BY e.fecha_inicio;

-- Autor: Carlota
CREATE VIEW va_hito_parada AS
SELECT c.hito_estado, c.hito_municipio, c.hito_parroquia, c.hito_nombre, p.nombre, p.nombre_modalidad,
       fn_distancia_km(h.latitud, h.longitud, p.latitud, p.longitud) * 1000 AS distancia_m
  FROM cercana_a c
  JOIN parada p ON p.codigo_terminal = c.codigo_terminal
  JOIN hito h
    ON h.nombre_estado = c.hito_estado AND h.nombre_municipio = c.hito_municipio
   AND h.nombre_parroquia = c.hito_parroquia AND h.nombre = c.hito_nombre
 ORDER BY distancia_m;

-- -----------------------------------------------------------------------------
-- 2.3 Red de movilidad
-- -----------------------------------------------------------------------------
-- Autor: Carlota
CREATE VIEW va_parada AS
SELECT p.codigo_terminal, p.nombre, p.tarifa_basica, p.adecuacion_discapacidad, p.latitud, p.longitud,
       p.elevacion, p.hora_apertura, p.hora_cierre, p.estado_operativo, p.frecuencia_min, p.aforo_maximo,
       p.techo, p.iluminacion, p.taquilla, p.vigilancia, p.estacionamiento, p.resguardo_bicicletas,
       p.nombre_modalidad, a.via_nombre
  FROM parada p
  LEFT JOIN adyacente_a a ON a.codigo_terminal = p.codigo_terminal
 ORDER BY p.nombre, p.codigo_terminal, a.via_nombre;

-- Autor: Carlota
CREATE VIEW va_via AS
SELECT nombre_estado AS estado, nombre_municipio AS municipio, nombre, tipo_via, condicion_terreno,
       estado_habilitacion
  FROM via
 ORDER BY nombre;

-- Autor: Carlota
CREATE VIEW va_via_modalidad AS
SELECT via_estado, via_municipio, via_nombre, nombre_modalidad
  FROM permite
 ORDER BY nombre_modalidad;

-- Autor: Carlota
CREATE VIEW va_via_tridimensionalidad AS
SELECT via_estado, via_municipio, via_nombre, tridimensionalidad
  FROM via_tridimensionalidad
 ORDER BY tridimensionalidad;

-- -----------------------------------------------------------------------------
-- 2.4 Rutas
-- -----------------------------------------------------------------------------
-- Autor: Carlota
CREATE VIEW va_ruta AS
SELECT r.nombre_estado AS estado, r.nombre_municipio AS municipio, r.nombre, r.duracion_estimada,
       r.mejor_horario_inicio, r.nivel_dificultad, 'Fija' AS tipo,
       (SELECT COUNT(*) FROM realiza_fecha_hora x
         WHERE x.ruta_estado = r.nombre_estado AND x.ruta_municipio = r.nombre_municipio
           AND x.ruta_nombre = r.nombre) AS recorridos
  FROM ruta r
  JOIN fija f
    ON f.ruta_estado = r.nombre_estado AND f.ruta_municipio = r.nombre_municipio AND f.ruta_nombre = r.nombre
UNION ALL
SELECT r.nombre_estado, r.nombre_municipio, r.nombre, r.duracion_estimada,
       r.mejor_horario_inicio, r.nivel_dificultad, 'Dinámica',
       (SELECT COUNT(*) FROM realiza_fecha_hora x
         WHERE x.ruta_estado = r.nombre_estado AND x.ruta_municipio = r.nombre_municipio
           AND x.ruta_nombre = r.nombre)
  FROM ruta r
  JOIN dinamica d
    ON d.ruta_estado = r.nombre_estado AND d.ruta_municipio = r.nombre_municipio AND d.ruta_nombre = r.nombre
 ORDER BY 3, 1;

-- Autor: Carlota
CREATE VIEW va_ruta_hito AS
SELECT ruta_estado, ruta_municipio, ruta_nombre, orden, hito_estado, hito_municipio, hito_parroquia, hito_nombre
  FROM incluye_hito
 ORDER BY ruta_estado, ruta_municipio, ruta_nombre, orden;

-- Autor: Carlota
CREATE VIEW va_ruta_parada AS
SELECT ruta_estado, ruta_municipio, ruta_nombre, orden, codigo_terminal
  FROM incluye_parada
 ORDER BY ruta_estado, ruta_municipio, ruta_nombre, orden;

-- Autor: Carlota
CREATE VIEW va_ruta_via AS
SELECT ruta_estado, ruta_municipio, ruta_nombre, via_estado, via_municipio, via_nombre
  FROM transcurrido
 ORDER BY via_nombre;

-- Autor: Carlota
CREATE VIEW va_ruta_modalidad AS
SELECT ruta_estado, ruta_municipio, ruta_nombre, nombre_modalidad
  FROM prefiere
 ORDER BY nombre_modalidad;

-- Autor: Carlota
CREATE VIEW va_ruta_guia AS
SELECT ruta_estado, ruta_municipio, ruta_nombre, guia_registro, guia_licencia
  FROM adscrito_a
 ORDER BY guia_registro;

-- -----------------------------------------------------------------------------
-- 2.5 Actores
-- -----------------------------------------------------------------------------
-- Autor: Luis
CREATE VIEW va_guia AS
SELECT num_registro_turistico, codigo_licencia, acreditacion, anios_trayectoria, tarifa_horaria,
       zona_asignada, id_validador
  FROM guia
 ORDER BY num_registro_turistico;

-- Autor: Luis
CREATE VIEW va_guia_idioma AS
SELECT guia_registro, guia_licencia, nombre_idioma
  FROM domina
 ORDER BY nombre_idioma;

-- Autor: Luis
CREATE VIEW va_guia_especialidad AS
SELECT guia_registro, guia_licencia, especialidad
  FROM guia_especialidad
 ORDER BY especialidad;

-- Autor: Luis
CREATE VIEW va_comercio AS
SELECT rif, razon_social, categoria_comercial, latitud, longitud, hora_apertura, hora_cierre, id_validador
  FROM comercio
 ORDER BY razon_social;

-- Cuenta que inició sesión: clave del actor, nombre para mostrar e
-- identificadores de generador y validador. El servidor la filtra siempre por
-- la cuenta de la sesión.
-- Autor: Luis
CREATE VIEW va_sesion AS
SELECT 'guia' AS rol, num_registro_turistico || ' ' || codigo_licencia AS identificador, num_registro_turistico AS clave1,
       codigo_licencia AS clave2, num_registro_turistico AS etiqueta, codigo_licencia AS etiqueta2,
       id_generador, id_validador
  FROM guia
UNION ALL
SELECT 'visitante', tipo_documento || ' ' || numero_documento, tipo_documento, numero_documento, primer_nombre, primer_apellido,
       id_generador, NULL
  FROM visitante
UNION ALL
SELECT 'comercio', rif, rif, NULL, razon_social, NULL, NULL, id_validador
  FROM comercio
UNION ALL
SELECT 'ente', rif_institucional, rif_institucional, NULL, denominacion_oficial, NULL, id_generador, NULL
  FROM institucion;

-- Autor: Luis
CREATE VIEW va_perfil_visitante AS
SELECT tipo_documento, numero_documento, primer_nombre, segundo_nombre, primer_apellido, segundo_apellido,
       pais_origen, telefono_emergencia, grupo_sanguineo, idioma_nativo
  FROM visitante;

-- Autor: Luis
CREATE VIEW va_perfil_accesibilidad AS
SELECT tipo_documento, numero_documento, accesibilidad
  FROM visitante_accesibilidad
 ORDER BY accesibilidad;

-- Autor: Luis
CREATE VIEW va_perfil_comercio AS
SELECT rif, razon_social, categoria_comercial, aforo, permiso_sanitario, latitud, longitud, elevacion,
       hora_apertura, hora_cierre, cuenta_bancaria
  FROM comercio;

-- Autor: Luis
CREATE VIEW va_perfil_institucion AS
SELECT rif_institucional, denominacion_oficial, nivel_territorial, enlace_primer_nombre, enlace_segundo_nombre,
       enlace_primer_apellido, enlace_segundo_apellido, decreto_adscripcion
  FROM institucion;

-- Historial del visitante: recorridos de rutas (R) y pasos por hitos (H).
-- Autor: Carlota
CREATE VIEW va_historial AS
SELECT tipo_doc_visitante, num_doc_visitante, 'R' AS tipo, ruta_estado AS estado, ruta_municipio AS municipio,
       NULL AS parroquia, ruta_nombre AS nombre, fecha_hora
  FROM realiza_fecha_hora
UNION ALL
SELECT tipo_doc_visitante, num_doc_visitante, 'H', hito_estado, hito_municipio, hito_parroquia, hito_nombre,
       fecha_hora
  FROM registra_fecha_hora
 ORDER BY 8 DESC;

-- -----------------------------------------------------------------------------
-- 2.6 Oferta y acceso
-- -----------------------------------------------------------------------------
-- Autor: Luis
CREATE VIEW va_servicio AS
SELECT s.rif_comercio, c.razon_social, s.nombre, s.tipologia,
       (SELECT COUNT(*) FROM credencial x
         WHERE x.rif_comercio = s.rif_comercio AND x.nombre_servicio = s.nombre) AS credenciales,
       (SELECT COUNT(*) FROM credencial x
         WHERE x.rif_comercio = s.rif_comercio AND x.nombre_servicio = s.nombre
           AND x.estado = 'canjeado') AS canjeadas,
       (SELECT COUNT(*) FROM credencial x
         WHERE x.rif_comercio = s.rif_comercio AND x.nombre_servicio = s.nombre
           AND x.estado = 'emitido') AS emitidas
  FROM servicio s
  JOIN comercio c ON c.rif = s.rif_comercio
 ORDER BY c.razon_social, s.nombre;

-- Autor: Luis
CREATE VIEW va_experiencia AS
SELECT e.titulo, e.fecha_activacion, e.fecha_vencimiento, e.descripcion, e.precio_total, e.cupo_maximo,
       e.porcentaje_descuento, e.codigo_promocional, e.rif_comercio, c.razon_social, e.guia_registro,
       e.guia_licencia, e.ruta_estado, e.ruta_municipio, e.ruta_nombre
  FROM experiencia e
  JOIN comercio c ON c.rif = e.rif_comercio
 ORDER BY e.fecha_activacion DESC, e.titulo;

-- Autor: Luis
CREATE VIEW va_experiencia_hito AS
SELECT exp_titulo, exp_fecha_activacion, hito_estado, hito_municipio, hito_parroquia, hito_nombre
  FROM incluye
 ORDER BY hito_nombre;

-- Autor: Luis
CREATE VIEW va_experiencia_servicio AS
SELECT exp_titulo, exp_fecha_activacion, rif_comercio, nombre_servicio
  FROM integra
 ORDER BY nombre_servicio;

-- Autor: Luis
CREATE VIEW va_credencial AS
SELECT c.codigo_verificacion, c.fecha_hora_visita, c.monto_abonado, c.cantidad_beneficiarios, c.estado,
       c.fecha_hora_canje, c.tipo_doc_visitante, c.num_doc_visitante, v.primer_nombre, v.primer_apellido,
       c.hito_nombre, c.rif_comercio, m.razon_social AS comercio, c.nombre_servicio, c.id_validador,
       mv.razon_social AS validador_comercio, g.num_registro_turistico AS validador_guia
  FROM credencial c
  JOIN visitante v ON v.tipo_documento = c.tipo_doc_visitante AND v.numero_documento = c.num_doc_visitante
  LEFT JOIN comercio m ON m.rif = c.rif_comercio
  LEFT JOIN comercio mv ON mv.id_validador = c.id_validador
  LEFT JOIN guia g ON g.id_validador = c.id_validador
 ORDER BY c.fecha_hora_visita DESC;

-- -----------------------------------------------------------------------------
-- 2.7 Incidencias y evaluaciones
-- -----------------------------------------------------------------------------
-- No muestra el documento del visitante que reporta.
-- Autor: Mauricio
CREATE VIEW va_incidencia AS
SELECT i.numero_reporte, i.fecha_hora_deteccion, i.fecha_estimada_resolucion, i.fecha_prorroga, i.justificacion,
       i.narrativa, i.estado, i.severidad, i.hito_estado, i.hito_municipio, i.hito_parroquia, i.hito_nombre,
       i.via_estado, i.via_municipio, i.via_nombre,
       g.num_registro_turistico AS reporta_guia, n.denominacion_oficial AS reporta_institucion,
       iv.denominacion_oficial AS verifica, ic.denominacion_oficial AS cierra
  FROM incidencia i
  LEFT JOIN guia g ON g.id_generador = i.id_generador
  LEFT JOIN institucion n ON n.id_generador = i.id_generador
  LEFT JOIN institucion iv ON iv.rif_institucional = i.rif_verifica
  LEFT JOIN institucion ic ON ic.rif_institucional = i.rif_cierra
 ORDER BY i.numero_reporte DESC;

-- Autor: Luis
CREATE VIEW va_evaluacion AS
SELECT e.codigo_resena, e.calificacion, e.indice_seguridad, e.fecha_emision, e.opinion, e.verificacion_recorrido,
       e.ruta_estado, e.ruta_municipio, e.ruta_nombre,
       e.hito_estado, e.hito_municipio, e.hito_parroquia, e.hito_nombre,
       v.primer_nombre, v.pais_origen
  FROM evaluacion e
  JOIN visitante v ON v.tipo_documento = e.tipo_doc_visitante AND v.numero_documento = e.num_doc_visitante
 ORDER BY e.fecha_emision DESC, e.codigo_resena DESC;

-- >>>>> 08_reportes.sql

-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  08_reportes.sql · Vistas de los 3 reportes (vr01 a vr03).
--  Cada vista tiene las columnas de parámetros (para el WHERE) y las de salida.
--  Cuando un parámetro obliga a contar después de filtrar (un rango de fechas, por
--  ejemplo), la vista deja el detalle y el reporte es la consulta «Uso» de su
--  comentario, con GROUP BY. web/server.js ejecuta esas mismas consultas.
--  Las listas (categorías, eventos, rutas) van separadas por «; ».
--  «Incidencia activa» es la incidencia vigente de RR-44 (v_incidencia_vigente).
-- =============================================================================

-- REP-01 · RF-REP-01: afluencia de visitantes por hito y ruta. Una fila por cada
-- paso por un hito o recorrido de una ruta. visitante_extranjero repite el
-- documento solo si el país de origen no es Venezuela: así se cuentan aparte.
-- Las rutas no tienen parroquia ni categoría de hito.
-- Uso: SELECT estado, municipio, parroquia, tipo, nombre, tipo_ruta, categorias, COUNT(*) AS visitas,
--             COUNT(DISTINCT visitante) AS visitantes_distintos,
--             COUNT(DISTINCT visitante_extranjero) * 100.0 / COUNT(DISTINCT visitante) AS porcentaje_extranjeros,
--             fn_dia_mayor_afluencia(tipo, estado, municipio, parroquia, nombre,
--                                    '2026-11-01', '2026-11-30') AS dia_mayor_afluencia
--        FROM vr01_afluencia
--       WHERE fecha BETWEEN '2026-11-01' AND '2026-11-30' AND estado = 'Falcón'
--       GROUP BY estado, municipio, parroquia, tipo, nombre, tipo_ruta, categorias
--       ORDER BY estado, municipio, visitas DESC;
-- Otros parámetros: municipio, parroquia, tipo_ruta = 'Fija' y la categoría con
--       '; ' || categorias || ';' LIKE '%; histórico;%'
-- Autor: Carlota
CREATE VIEW vr01_afluencia AS
SELECT 'Hito' AS tipo, r.hito_estado AS estado, r.hito_municipio AS municipio, r.hito_parroquia AS parroquia,
       r.hito_nombre AS nombre, NULL AS tipo_ruta,
       fn_categorias_hito(r.hito_estado, r.hito_municipio, r.hito_parroquia, r.hito_nombre) AS categorias,
       CAST(r.fecha_hora AS DATE) AS fecha, fn_dia_semana(r.fecha_hora) AS dia_semana,   -- excepción: CAST a DATE para filtrar por día
       r.tipo_doc_visitante || ' ' || r.num_doc_visitante AS visitante,
       x.tipo_documento || ' ' || x.numero_documento AS visitante_extranjero
  FROM registra_fecha_hora r
  LEFT JOIN visitante x
    ON x.tipo_documento = r.tipo_doc_visitante AND x.numero_documento = r.num_doc_visitante
   AND x.pais_origen <> 'Venezuela'
UNION ALL
SELECT 'Ruta', r.ruta_estado, r.ruta_municipio, NULL, r.ruta_nombre, t.tipo, NULL,
       CAST(r.fecha_hora AS DATE), fn_dia_semana(r.fecha_hora),   -- excepción: CAST a DATE para filtrar por día
       r.tipo_doc_visitante || ' ' || r.num_doc_visitante,
       x.tipo_documento || ' ' || x.numero_documento
  FROM realiza_fecha_hora r
  JOIN va_ruta t ON t.estado = r.ruta_estado AND t.municipio = r.ruta_municipio AND t.nombre = r.ruta_nombre
  LEFT JOIN visitante x
    ON x.tipo_documento = r.tipo_doc_visitante AND x.numero_documento = r.num_doc_visitante
   AND x.pais_origen <> 'Venezuela';

-- REP-02 · RF-REP-02: estado de conservación, una fila por hito. Los eventos
-- afectados son los que no han terminado, si el hito tiene una incidencia activa o
-- no está disponible.
-- Uso: SELECT * FROM vr02_conservacion_hitos
--       WHERE estado_operativo = 'disponible' AND estado = 'Zulia'
--         AND '; ' || categorias || ';' LIKE '%; religioso;%'
--       ORDER BY estado_operativo, incidencias_critico DESC;
-- Severidad mínima: 'crítico' es incidencias_critico > 0; 'medio' es
--       incidencias_medio + incidencias_critico > 0; 'bajo' suma las tres.
-- Autor: Mauricio
CREATE VIEW vr02_conservacion_hitos AS
SELECT h.nombre AS hito, h.nombre_parroquia AS parroquia, h.nombre_municipio AS municipio, h.nombre_estado AS estado,
       fn_categorias_hito(h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre) AS categorias,
       h.estado_operativo,
       (SELECT COUNT(*) FROM v_incidencia_vigente i
         WHERE i.hito_estado = h.nombre_estado AND i.hito_municipio = h.nombre_municipio
           AND i.hito_parroquia = h.nombre_parroquia AND i.hito_nombre = h.nombre
           AND i.severidad = 'bajo') AS incidencias_bajo,
       (SELECT COUNT(*) FROM v_incidencia_vigente i
         WHERE i.hito_estado = h.nombre_estado AND i.hito_municipio = h.nombre_municipio
           AND i.hito_parroquia = h.nombre_parroquia AND i.hito_nombre = h.nombre
           AND i.severidad = 'medio') AS incidencias_medio,
       (SELECT COUNT(*) FROM v_incidencia_vigente i
         WHERE i.hito_estado = h.nombre_estado AND i.hito_municipio = h.nombre_municipio
           AND i.hito_parroquia = h.nombre_parroquia AND i.hito_nombre = h.nombre
           AND i.severidad = 'crítico') AS incidencias_critico,
       (SELECT MIN(i.fecha_hora_deteccion) FROM v_incidencia_vigente i
         WHERE i.hito_estado = h.nombre_estado AND i.hito_municipio = h.nombre_municipio
           AND i.hito_parroquia = h.nombre_parroquia AND i.hito_nombre = h.nombre) AS incidencia_mas_antigua,
       fn_eventos_afectados(h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre) AS eventos_afectados
  FROM hito h
 ORDER BY h.estado_operativo, incidencias_critico DESC, h.nombre;

-- REP-03 · RF-REP-03: demanda de hitos y servicios. Una fila por credencial;
-- canjeada, cancelada y vencida valen 1 o 0 para sumarlas. «Emitidas» son todas las
-- credenciales, sin importar su estado actual. Las rutas de un servicio son las de
-- las experiencias que lo integran.
-- Uso: SELECT tipo, nombre, parroquia, municipio, estado, comercio, tipologia, rutas, COUNT(*) AS emitidas,
--             SUM(canjeada) AS canjeadas, SUM(cancelada) AS canceladas, SUM(vencida) AS vencidas,
--             SUM(cantidad_beneficiarios) AS beneficiarios, SUM(monto_abonado) AS monto_abonado,
--             SUM(canjeada) * 100.0 / COUNT(*) AS tasa_canje
--        FROM vr03_demanda_servicios
--       WHERE fecha_visita BETWEEN '2026-11-01' AND '2026-11-30'
--       GROUP BY tipo, nombre, parroquia, municipio, estado, rif_comercio, comercio, tipologia, rutas
--       ORDER BY beneficiarios DESC;
-- Otros parámetros: nombre, comercio, tipologia, estado_credencial = 'canjeado' y la
--       ruta con rutas LIKE '%Ruta Colonial de Coro (Miranda, Falcón)%'
-- Autor: Luis
CREATE VIEW vr03_demanda_servicios AS
SELECT 'Hito' AS tipo, c.hito_nombre AS nombre, c.hito_parroquia AS parroquia, c.hito_municipio AS municipio,
       c.hito_estado AS estado, NULL AS rif_comercio, NULL AS comercio, NULL AS tipologia,
       fn_rutas_hito(c.hito_estado, c.hito_municipio, c.hito_parroquia, c.hito_nombre) AS rutas,
       c.fecha_hora_visita, CAST(c.fecha_hora_visita AS DATE) AS fecha_visita,   -- excepción: CAST a DATE para filtrar por día
       c.estado AS estado_credencial, c.cantidad_beneficiarios, c.monto_abonado,
       CAST(c.estado = 'canjeado' AS INTEGER) AS canjeada,   -- excepción: CAST a INTEGER para sumar
       CAST(c.estado = 'cancelado' AS INTEGER) AS cancelada,   -- excepción: CAST a INTEGER para sumar
       CAST(c.estado = 'vencido' AS INTEGER) AS vencida   -- excepción: CAST a INTEGER para sumar
  FROM credencial c
 WHERE c.hito_nombre IS NOT NULL
UNION ALL
SELECT 'Servicio', s.nombre, NULL, NULL, NULL, s.rif_comercio, m.razon_social, s.tipologia,
       fn_rutas_servicio(s.rif_comercio, s.nombre),
       c.fecha_hora_visita, CAST(c.fecha_hora_visita AS DATE),   -- excepción: CAST a DATE para filtrar por día
       c.estado, c.cantidad_beneficiarios, c.monto_abonado,
       CAST(c.estado = 'canjeado' AS INTEGER),   -- excepción: CAST a INTEGER para sumar
       CAST(c.estado = 'cancelado' AS INTEGER),   -- excepción: CAST a INTEGER para sumar
       CAST(c.estado = 'vencido' AS INTEGER)   -- excepción: CAST a INTEGER para sumar
  FROM credencial c
  JOIN servicio s ON s.rif_comercio = c.rif_comercio AND s.nombre = c.nombre_servicio
  JOIN comercio m ON m.rif = s.rif_comercio;

-- >>>>> 09_seguridad.sql

-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  09_seguridad.sql · Seguridad lógica (DCL): roles, cuentas y privilegios.
--  Autor: Mauricio
--
--  · Un rol por actor (administrador, institución, comercio, guía, visitante),
--    uno de solo lectura para los reportes y uno para la aplicación web.
--  · Los datos se leen por vistas (sin contraseñas) y se escriben por
--    procedimientos; solo el administrador y la institución escriben en tablas.
--  · La aplicación se conecta con u_app: lee vistas y ejecuta procedimientos, sin
--    ningún permiso sobre las tablas. Los procedimientos trabajan con los
--    permisos de su dueño (SECURITY DEFINER).
--  · Privilegios de sistema (conectarse, crear objetos) en la sección 3 y
--    privilegios sobre objetos en las siguientes. A PUBLIC (cualquier cuenta) no
--    le queda ninguno de los que PostgreSQL da por defecto sobre el esquema, la
--    conexión a la base y la ejecución de rutinas.
--  · Las contraseñas de este archivo son de desarrollo: se cambian con
--    ALTER USER <cuenta> WITH PASSWORD '...' y no se usan en producción.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Limpieza para poder ejecutar el script varias veces
-- -----------------------------------------------------------------------------
-- Un rol con privilegios otorgados no se puede borrar: primero se le quitan.
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT rolname FROM pg_roles
               WHERE rolname IN ('rol_administrador', 'rol_institucion', 'rol_comercio', 'rol_guia',
                                 'rol_visitante', 'rol_reportes', 'rol_app')) LOOP
        EXECUTE format('REVOKE ALL ON ALL TABLES IN SCHEMA public FROM %I', r.rolname);     -- excepción: SQL dinámico, el rol puede no existir todavía
        EXECUTE format('REVOKE ALL ON ALL ROUTINES IN SCHEMA public FROM %I', r.rolname);   -- excepción: SQL dinámico, el rol puede no existir todavía
        EXECUTE format('REVOKE ALL ON SCHEMA public FROM %I', r.rolname);                   -- excepción: SQL dinámico, el rol puede no existir todavía
        EXECUTE format('REVOKE ALL ON DATABASE %I FROM %I', current_database(), r.rolname); -- excepción: SQL dinámico, el nombre de la base no es fijo
    END LOOP;
END $$;

DROP USER IF EXISTS u_administrador;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP USER IF EXISTS u_institucion;     -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP USER IF EXISTS u_comercio;        -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP USER IF EXISTS u_guia;            -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP USER IF EXISTS u_visitante;       -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP USER IF EXISTS u_reportes;        -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP USER IF EXISTS u_app;             -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP ROLE IF EXISTS rol_administrador; -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP ROLE IF EXISTS rol_institucion;   -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP ROLE IF EXISTS rol_comercio;      -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP ROLE IF EXISTS rol_guia;          -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP ROLE IF EXISTS rol_visitante;     -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP ROLE IF EXISTS rol_reportes;      -- excepción: IF EXISTS para poder ejecutar el script varias veces
DROP ROLE IF EXISTS rol_app;           -- excepción: IF EXISTS para poder ejecutar el script varias veces

-- -----------------------------------------------------------------------------
-- 2. Roles y cuentas
-- -----------------------------------------------------------------------------
CREATE ROLE rol_administrador;
CREATE ROLE rol_institucion;
CREATE ROLE rol_comercio;
CREATE ROLE rol_guia;
CREATE ROLE rol_visitante;
CREATE ROLE rol_reportes;
CREATE ROLE rol_app;

CREATE USER u_administrador WITH PASSWORD 'cambiar-en-env';
CREATE USER u_institucion   WITH PASSWORD 'cambiar-en-env';
CREATE USER u_comercio      WITH PASSWORD 'cambiar-en-env';
CREATE USER u_guia          WITH PASSWORD 'cambiar-en-env';
CREATE USER u_visitante     WITH PASSWORD 'cambiar-en-env';
CREATE USER u_reportes      WITH PASSWORD 'cambiar-en-env';
CREATE USER u_app           WITH PASSWORD 'cambiar-en-env';

GRANT rol_administrador TO u_administrador;
GRANT rol_institucion   TO u_institucion;
GRANT rol_comercio      TO u_comercio;
GRANT rol_guia          TO u_guia;
GRANT rol_visitante     TO u_visitante;
GRANT rol_reportes      TO u_reportes;
GRANT rol_app           TO u_app;

-- -----------------------------------------------------------------------------
-- 3. Privilegios de sistema
--      Oracle                                PostgreSQL
--      CREATE SESSION                        CONNECT sobre la base de datos
--      CREATE TABLE / VIEW / PROCEDURE       CREATE sobre el esquema
--      (no existe)                           USAGE sobre el esquema: ver sus objetos
--    Todos los roles se conectan y usan el esquema; solo el administrador crea.
-- -----------------------------------------------------------------------------
REVOKE ALL ON SCHEMA public FROM PUBLIC;   -- excepción: PUBLIC, PostgreSQL le da el uso del esquema por defecto
GRANT USAGE ON SCHEMA public               -- excepción: USAGE, sin él un rol no ve los objetos del esquema
   TO rol_administrador, rol_institucion, rol_comercio, rol_guia, rol_visitante, rol_reportes, rol_app;
GRANT CREATE ON SCHEMA public TO rol_administrador;

DO $$
BEGIN
    EXECUTE format('REVOKE CONNECT ON DATABASE %I FROM PUBLIC', current_database());   -- excepción: SQL dinámico, el nombre de la base no es fijo
    EXECUTE format('GRANT CONNECT ON DATABASE %I TO rol_administrador, rol_institucion, rol_comercio, rol_guia, rol_visitante, rol_reportes, rol_app', current_database());   -- excepción: SQL dinámico, el nombre de la base no es fijo
END $$;

-- PostgreSQL deja que cualquier cuenta ejecute las rutinas. Se le quita a PUBLIC,
-- en las que ya existen y en las que se creen después, para que solo valgan los
-- GRANT EXECUTE de este archivo. La segunda orden no lleva IN SCHEMA: con él no
-- tiene efecto, porque el permiso por defecto es de toda la base.
REVOKE EXECUTE ON ALL ROUTINES IN SCHEMA public FROM PUBLIC;             -- excepción: PUBLIC, EXECUTE abierto por defecto
ALTER DEFAULT PRIVILEGES REVOKE EXECUTE ON ROUTINES FROM PUBLIC;         -- excepción: PUBLIC, EXECUTE abierto por defecto

-- -----------------------------------------------------------------------------
-- 4. Administrador: todas las tablas y rutinas
-- -----------------------------------------------------------------------------
GRANT SELECT, INSERT, UPDATE, DELETE
   ON estado, municipio, parroquia, categoria, hito, horario_visita, clasificado_en, evento, programa,
      anclaje, anclaje_hipervinculo, modalidad, via, via_tridimensionalidad, permite, parada, adyacente_a,
      cercana_a, ruta, fija, dinamica, prefiere, categoriza, incluye_hito, incluye_parada, transcurrido,
      adscrito_a, realiza, realiza_fecha_hora, registra, registra_fecha_hora, idioma, generador, validador,
      visitante, visitante_accesibilidad, guia, guia_especialidad, domina, comercio, institucion, servicio,
      experiencia, incluye, integra, credencial, incidencia, evaluacion
   TO rol_administrador;

-- Al escribir en las tablas, sus triggers llaman a las funciones de apoyo. Incluye
-- sp_vencer_credenciales_expiradas, que solo ejecuta el administrador.
GRANT EXECUTE ON ALL ROUTINES IN SCHEMA public TO rol_administrador;   -- excepción: ON ALL, para no enumerar todas las rutinas

-- -----------------------------------------------------------------------------
-- 5. Lectura: vistas públicas para todos los actores y la aplicación
-- -----------------------------------------------------------------------------
GRANT SELECT
   ON va_territorio, va_categoria, va_modalidad, va_idioma, va_hito_evento, va_hito_parada,
      va_parada, va_via, va_via_modalidad, va_via_tridimensionalidad, va_ruta, va_ruta_hito, va_ruta_parada,
      va_ruta_via, va_ruta_modalidad, va_ruta_guia, va_guia, va_guia_idioma, va_guia_especialidad, va_comercio,
      va_servicio, va_experiencia, va_experiencia_hito, va_experiencia_servicio, va_incidencia, va_evaluacion,
      vc01_ficha_hito, vc01_horario_hito, vc02_rutas_categoria, vc03_servicios_recorrido, vc04_promedio_ruta,
      vc04_valoraciones_ruta, vc05_anclajes, vc06_paradas_ruta, vc07_experiencias_vigentes
   TO rol_administrador, rol_institucion, rol_comercio, rol_guia, rol_visitante, rol_app;

-- vc03, va_hito_parada y las consultas desde una posición calculan distancias y
-- tiempos con estas funciones, y PostgreSQL las ejecuta con los permisos de quien
-- consulta.
GRANT EXECUTE ON FUNCTION fn_distancia_km, fn_minutos_traslado
   TO rol_institucion, rol_comercio, rol_guia, rol_visitante, rol_app;

-- Reportes: la institución, el rol de reportes y la aplicación.
GRANT SELECT
   ON vr01_afluencia, vr02_conservacion_hitos, vr03_demanda_servicios
   TO rol_administrador, rol_institucion, rol_reportes, rol_app;

-- Funciones que usan las vistas y las consultas «Uso» de los reportes, y la que
-- verifica si una parada está habilitada para transbordo.
GRANT EXECUTE
   ON FUNCTION fn_dia_semana, fn_dia_mayor_afluencia, fn_categorias_hito, fn_eventos_afectados, fn_rutas_hito,
      fn_rutas_servicio, fn_parada_habilitada
   TO rol_institucion, rol_reportes, rol_app;

-- Validación de credenciales: quienes las canjean y la aplicación.
GRANT SELECT ON vc07_credencial TO rol_administrador, rol_comercio, rol_guia, rol_app;
GRANT EXECUTE ON FUNCTION fn_validar_credencial TO rol_comercio, rol_guia, rol_app;

-- Vistas con datos propios de cada cuenta: solo la aplicación, que las filtra
-- con la sesión iniciada.
GRANT SELECT
   ON va_sesion, va_perfil_visitante, va_perfil_accesibilidad, va_perfil_comercio, va_perfil_institucion,
      va_historial, va_credencial
   TO rol_app;

-- -----------------------------------------------------------------------------
-- 6. Institución: administra el patrimonio y la red de movilidad
-- -----------------------------------------------------------------------------
GRANT SELECT
   ON estado, municipio, parroquia, categoria, hito, horario_visita, clasificado_en, evento, programa,
      anclaje, anclaje_hipervinculo, modalidad, via, permite, parada, adyacente_a, cercana_a,
      transcurrido, incluye_parada
   TO rol_institucion;

GRANT INSERT, UPDATE, DELETE
   ON horario_visita, clasificado_en, programa, anclaje, anclaje_hipervinculo, cercana_a
   TO rol_institucion;

GRANT UPDATE ON hito, evento, parada TO rol_institucion;

GRANT EXECUTE ON PROCEDURE
      sp_registrar_estado, sp_registrar_municipio, sp_agregar_parroquia, sp_renombrar_territorio,
      sp_eliminar_territorio, sp_registrar_hito, sp_registrar_evento, sp_registrar_via, sp_modificar_via,
      sp_eliminar_via, sp_agregar_modalidad_via, sp_quitar_modalidad_via, sp_agregar_tridimensionalidad,
      sp_quitar_tridimensionalidad, sp_registrar_parada, sp_agregar_via_parada, sp_crear_ruta_fija,
      sp_agregar_parada_ruta, sp_agregar_catalogo, sp_renombrar_catalogo, sp_eliminar_catalogo,
      sp_guardar_perfil_institucion, sp_reportar_incidencia, sp_reportar_incidencia_ente, sp_verificar_incidencia,
      sp_descartar_incidencia, sp_prorrogar_incidencia, sp_resolver_incidencia
   TO rol_institucion;

-- -----------------------------------------------------------------------------
-- 7. Comercio: sus servicios, sus experiencias y el canje de credenciales
-- -----------------------------------------------------------------------------
GRANT EXECUTE ON PROCEDURE
      sp_registrar_servicio, sp_modificar_servicio, sp_eliminar_servicio, sp_crear_experiencia,
      sp_agregar_hito_experiencia, sp_agregar_servicio_experiencia, sp_canjear_credencial,
      sp_guardar_perfil_comercio
   TO rol_comercio;

-- -----------------------------------------------------------------------------
-- 8. Guía: sus experiencias, el canje de credenciales y los reportes de incidencias
-- -----------------------------------------------------------------------------
GRANT EXECUTE ON PROCEDURE
      sp_crear_experiencia, sp_agregar_hito_experiencia, sp_agregar_servicio_experiencia, sp_canjear_credencial,
      sp_reportar_incidencia, sp_reportar_incidencia_guia, sp_guardar_perfil_guia, sp_quitar_especialidades,
      sp_agregar_especialidad, sp_agregar_idioma_guia, sp_quitar_idioma_guia
   TO rol_guia;

-- -----------------------------------------------------------------------------
-- 9. Visitante: sus rutas, historial, credenciales, evaluaciones e incidencias
-- -----------------------------------------------------------------------------
GRANT EXECUTE ON PROCEDURE
      sp_crear_ruta_dinamica, sp_agregar_hito_ruta, sp_agregar_modalidad_ruta, sp_registrar_paso,
      sp_modificar_paso, sp_eliminar_paso, sp_registrar_recorrido, sp_modificar_recorrido, sp_eliminar_recorrido,
      sp_emitir_credencial, sp_emitir_credencial_experiencia, sp_cancelar_credencial, sp_registrar_evaluacion,
      sp_reportar_incidencia, sp_reportar_incidencia_visitante, sp_guardar_perfil_visitante,
      sp_quitar_accesibilidades, sp_agregar_accesibilidad
   TO rol_visitante;

-- -----------------------------------------------------------------------------
-- 10. Aplicación web: ejecuta los procedimientos que usan sus pantallas
-- -----------------------------------------------------------------------------
GRANT EXECUTE ON FUNCTION fn_login TO rol_app;

GRANT EXECUTE ON PROCEDURE
      sp_registrar_estado, sp_registrar_municipio, sp_agregar_parroquia, sp_renombrar_territorio,
      sp_eliminar_territorio, sp_registrar_via, sp_modificar_via, sp_eliminar_via, sp_agregar_modalidad_via,
      sp_quitar_modalidad_via, sp_agregar_tridimensionalidad, sp_quitar_tridimensionalidad,
      sp_agregar_catalogo, sp_renombrar_catalogo, sp_eliminar_catalogo,
      sp_registrar_hito, sp_registrar_evento, sp_registrar_parada, sp_agregar_via_parada,
      sp_crear_ruta_fija, sp_agregar_parada_ruta,
      sp_crear_ruta_dinamica, sp_agregar_hito_ruta, sp_agregar_modalidad_ruta,
      sp_registrar_paso, sp_modificar_paso, sp_eliminar_paso,
      sp_registrar_recorrido, sp_modificar_recorrido, sp_eliminar_recorrido,
      sp_registrar_visitante, sp_guardar_perfil_visitante, sp_quitar_accesibilidades, sp_agregar_accesibilidad,
      sp_guardar_perfil_guia, sp_quitar_especialidades, sp_agregar_especialidad, sp_agregar_idioma_guia,
      sp_quitar_idioma_guia, sp_guardar_perfil_comercio, sp_guardar_perfil_institucion,
      sp_registrar_servicio, sp_modificar_servicio, sp_eliminar_servicio,
      sp_crear_experiencia, sp_agregar_hito_experiencia, sp_agregar_servicio_experiencia,
      sp_emitir_credencial, sp_emitir_credencial_experiencia, sp_cancelar_credencial, sp_canjear_credencial,
      sp_reportar_incidencia, sp_reportar_incidencia_visitante, sp_reportar_incidencia_guia,
      sp_reportar_incidencia_ente, sp_verificar_incidencia, sp_descartar_incidencia, sp_prorrogar_incidencia,
      sp_resolver_incidencia, sp_registrar_evaluacion
   TO rol_app;

-- -----------------------------------------------------------------------------
-- 11. Revocación explícita: ningún rol distinto del administrador toca las
--     tablas que guardan contraseñas.
-- -----------------------------------------------------------------------------
REVOKE ALL ON visitante, guia, comercio, institucion
  FROM rol_institucion, rol_comercio, rol_guia, rol_visitante, rol_reportes, rol_app;
