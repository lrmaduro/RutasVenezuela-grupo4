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
