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
