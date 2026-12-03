-- =============================================================================
--  PARTE DE LUIS (comentada)
--  Todo el contenido de este archivo está dentro de un bloque de comentario para
--  que el gestor no lo ejecute. Para activarlo: borrar la línea que abre el
--  comentario (barra-asterisco, justo debajo de este encabezado) y la línea que
--  lo cierra (asterisco-barra, al final del archivo).
-- =============================================================================
/*
-- =============================================================================
--  RutasVenezuela · Carga de datos · Actores
--  Autor: Luis
--  Tablas: idioma, generador, validador, visitante, visitante_accesibilidad, guia, guia_especialidad, domina, comercio, institucion, servicio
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
    ('wayuunaiki');

-- Autor: Luis · RR-28
INSERT INTO generador (id_generador) VALUES
    (1),
    (2),
    (3),
    (4),
    (5),
    (6),
    (7),
    (8),
    (9),
    (10),
    (11),
    (12),
    (13),
    (14),
    (15),
    (16),
    (17),
    (18),
    (19),
    (20),
    (21),
    (22),
    (23),
    (24),
    (25),
    (26),
    (27),
    (28),
    (29),
    (30),
    (31),
    (32);

-- Autor: Luis · RR-29
INSERT INTO validador (id_validador) VALUES
    (1),
    (2),
    (3),
    (4),
    (5),
    (6),
    (7),
    (8),
    (9),
    (10),
    (11),
    (12),
    (13),
    (14),
    (15),
    (16),
    (17),
    (18);

-- Autor: Luis · RR-28, RR-51 (contraseña guardada como hash)
INSERT INTO visitante (tipo_documento, numero_documento, primer_nombre, segundo_nombre, primer_apellido, segundo_apellido, pais_origen, telefono_emergencia, grupo_sanguineo, contrasena, idioma_nativo, id_generador) VALUES
    ('cédula de identidad', 'V-18234567', 'María', 'Gabriela', 'Rodríguez', 'Pérez', 'Venezuela', '+58 412 5550101', 'O+', 'sha256$3a4ef8e214ddf50d381496201a9df699086e4c4e5bfd0791e51a552134c219bf', 'español', 1),
    ('cédula de identidad', 'V-20111222', 'José', 'Luis', 'Fernández', 'Díaz', 'Venezuela', '+58 414 5550102', 'A+', 'sha256$235b0cd8a76376323d51036790c7600219e66469687268b3802bdcbe9328b07d', 'español', 2),
    ('cédula de identidad', 'V-25678901', 'Andrea', NULL, 'Salazar', 'Mora', 'Venezuela', '+58 424 5550103', 'B+', 'sha256$b1c9493b1670dc706bd4d00612781102fe57cb481b4321251fbccd03406dfc28', 'español', 3),
    ('cédula de identidad', 'V-14789456', 'Carlos', 'Eduardo', 'Márquez', NULL, 'Venezuela', '+58 416 5550104', 'O-', 'sha256$b3a3285419bdb0f091c872dd3ad9334fe7978f4bbb43b7616cf0fa7a00e7b3df', 'español', 4),
    ('cédula de identidad', 'V-27345123', 'Valentina', NULL, 'Ramírez', 'Silva', 'Venezuela', '+58 412 5550105', 'AB+', 'sha256$94edf7c73150a75732e600c0be78a450c9ecf732e23adbec14c11a3486a9f8cd', 'español', 5),
    ('cédula de identidad', 'V-22456789', 'Luis', 'Alberto', 'Contreras', 'Ríos', 'Venezuela', '+58 414 5550106', 'A-', 'sha256$a6d354c23421967e2d172b5f543552750553f2ac842ed87857b738b77d459dfa', 'español', 6),
    ('cédula de identidad', 'V-19876543', 'Daniela', 'Carolina', 'Mendoza', 'Lara', 'Venezuela', '+58 424 5550107', 'O+', 'sha256$3b6bc7e315c15c196a0c8af5162d93d841997052ea6cff18bcd090178800ddaa', 'español', 7),
    ('cédula de identidad', 'V-24012345', 'Miguel', 'Ángel', 'Torres', 'Navas', 'Venezuela', '+58 416 5550108', 'B-', 'sha256$2f9b4420ac092efb9a410540d2cc8687e8d31a1deac14404c82f440472ce7835', 'español', 8),
    ('cédula de identidad', 'V-26543210', 'Sofía', NULL, 'Hernández', 'Quintero', 'Venezuela', '+58 412 5550109', 'A+', 'sha256$74133b327f468094670e20ac7ec9bb265e8e9c17b00f52ce2e2361171f19c53b', 'español', 9),
    ('cédula de identidad', 'V-17321098', 'Ricardo', NULL, 'Pinto', 'Bravo', 'Venezuela', '+58 414 5550110', 'O+', 'sha256$addc91990bc3fc51330c338f86db4b3da3877fa8ef0001e0f8b3471403308bb0', 'español', 10),
    ('cédula de identidad', 'V-23890123', 'Gabriela', 'Alejandra', 'Villalobos', NULL, 'Venezuela', '+58 424 5550111', 'AB-', 'sha256$2108025ff0861799a5291698df3e91d8f0b83d0b62b6dc2c2d84006f1622710b', 'español', 11),
    ('cédula de identidad', 'V-21654987', 'Jesús', 'David', 'Montilla', 'Rojas', 'Venezuela', '+58 416 5550112', 'O+', 'sha256$bc3b55a5674d8f54597983b8466785d6283a7a7116eaeb050efdabaa80443992', 'español', 12),
    ('pasaporte', 'P-AR4567123', 'Lucas', NULL, 'Gómez', 'Ferrer', 'Argentina', '+54 11 55501113', 'A+', 'sha256$c6c4daef2d834b95e43a04a5e84b53ac473dcdde0fb5d9c2d961e75c2390dde6', 'español', 13),
    ('pasaporte', 'P-BR8821345', 'Beatriz', NULL, 'Oliveira', 'Santos', 'Brasil', '+55 11 55501114', 'B+', 'sha256$a71714d0319cc01944c97fb0be575456e1bca5e4964cb4f3cb3d9a80aca19fd7', 'portugués', 14),
    ('pasaporte', 'P-US5512398', 'Emily', 'Anne', 'Carter', NULL, 'Estados Unidos', '+1 305 5550115', 'O+', 'sha256$013aceeed8935be2e7f2b37a216278305e841804fea9452f35088df32d5188d6', 'inglés', 15),
    ('pasaporte', 'P-FR2209876', 'Camille', NULL, 'Dubois', 'Laurent', 'Francia', '+33 1 55501116', 'A-', 'sha256$7afdd5e27edaa5fc2b93266d10524098cd955ed191a2adcd816aca81a0b024b5', 'francés', 16),
    ('pasaporte', 'P-IT7743210', 'Giulia', NULL, 'Rossi', 'Bianchi', 'Italia', '+39 06 55501117', 'B+', 'sha256$91e7d0e947f0fa004e1e58d60618fa39bf92e250a9d7c442a40953c55939ead0', 'italiano', 17),
    ('pasaporte', 'P-DE3390876', 'Jonas', NULL, 'Becker', 'Wagner', 'Alemania', '+49 30 55501118', 'O-', 'sha256$6a3c3e6006569a31656700839871a91dbd8dd04ddfdbcde32e6216ef7ee24d7f', 'alemán', 18);

-- Autor: Luis
INSERT INTO visitante_accesibilidad (tipo_documento, numero_documento, accesibilidad) VALUES
    ('cédula de identidad', 'V-25678901', 'movilidad reducida'),
    ('cédula de identidad', 'V-27345123', 'discapacidad visual'),
    ('cédula de identidad', 'V-26543210', 'discapacidad auditiva');

-- Autor: Luis · RR-28, RR-29
INSERT INTO guia (num_registro_turistico, codigo_licencia, acreditacion, anios_trayectoria, tarifa_horaria, zona_asignada, contrasena, id_generador, id_validador) VALUES
    ('RNT-2301', 'LG-9001', 'Guía de turismo patrimonial', 12, 750.0, 'Distrito Capital', 'sha256$96842cbba560d310ed83757864a2b1fb92723a9d6f597db930f7173c743cf412', 19, 1),
    ('RNT-2302', 'LG-9002', 'Guía de turismo cultural', 8, 700.0, 'Distrito Capital', 'sha256$e50c6a83daf80bc9d8691b93912eeefa6a590d745da5d2e6663acce32df1ea16', 20, 2),
    ('RNT-2410', 'LG-9010', 'Baquiano de montaña', 15, 900.0, 'Mérida', 'sha256$0a8aca58a4b9c6ff7fde31d4a186332d33e06afe8f28d4a3d98378dce7a5af5d', 21, 3),
    ('RNT-2411', 'LG-9011', 'Baquiano de páramo', 10, 850.0, 'Mérida', 'sha256$a0474ca98dd5fcc67fd42e9cbe4f57f074e32c8e0f62f45f0ebdb7908f37d2e8', 22, 4),
    ('RNT-2520', 'LG-9020', 'Guía de turismo patrimonial', 9, 650.0, 'Falcón', 'sha256$5a926481e17c528a0290a3bd12f2d84e2b6ac044209b9d619024d2e99be76cae', 23, 5),
    ('RNT-2630', 'LG-9030', 'Guía de turismo histórico', 11, 700.0, 'Bolívar', 'sha256$bf044687bd92f71b9e1bab6379ae4601ca5c21a54f53f78eaf80341c5dc94988', 24, 6),
    ('RNT-2740', 'LG-9040', 'Guía de turismo histórico', 7, 650.0, 'Sucre', 'sha256$669ad516ea30937e5524a329df3e198d7f085765fa8f77a2f47fe8b7152797f9', 25, 7),
    ('RNT-2850', 'LG-9050', 'Guía de turismo urbano', 6, 600.0, 'Zulia', 'sha256$35dd2ef3d4fe1a67e77bb072a512d140ad83063a8e769229c70fb5a740204b7d', 26, 8);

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
    ('RNT-2850', 'LG-9050', 'gastronomía');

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
    ('RNT-2850', 'LG-9050', 'wayuunaiki');

-- Autor: Luis · RR-25, RR-29
INSERT INTO comercio (rif, razon_social, categoria_comercial, aforo, permiso_sanitario, latitud, longitud, elevacion, hora_apertura, hora_cierre, cuenta_bancaria, contrasena, id_validador) VALUES
    ('J-30456721-0', 'Posada Los Médanos de Coro, C.A.', 'alojamiento', 40, 'PS-FAL-0451', 11.4045, -69.672, 15, '00:00', '23:59', '01340123450012345678', 'sha256$84bd614048628856df4a5327ed023a587395320033fa1275672e99a179600265', 9),
    ('J-30567832-1', 'Restaurante El Tizón Andino, C.A.', 'restaurante', 80, 'PS-MER-0782', 8.5911, -71.1558, 1630, '11:00', '22:00', '01340123450022345678', 'sha256$7a70ca9de9b1423f31e528be42e6fa55da990b4e9cdc2efa5257190ed888cc7d', 10),
    ('J-30678943-2', 'Mukumbarí Aventura, C.A.', 'operador turístico', 120, 'PS-MER-0913', 8.5953, -71.1467, 1577, '07:00', '17:00', '01340123450032345678', 'sha256$e02838050bb9dccba3283ed39d99ce775c424f410765311dae3f2d7f5bf625fa', 11),
    ('J-30789054-3', 'Chocolates de Río Caribe, C.A.', 'artesanía y gastronomía', 30, 'PS-SUC-1024', 10.7011, -63.1074, 15, '08:00', '18:00', '01340123450042345678', 'sha256$ae176355c28f1494389835b9c624b1845e3170a7118d410c0ed6248f2c4c73ee', 12),
    ('J-30890165-4', 'Café Ávila Caracas, C.A.', 'cafetería', 50, 'PS-DC-1135', 10.5063, -66.9136, 915, '07:00', '20:00', '01340123450052345678', 'sha256$e0cfef5192c4569abde4ff775eb2d7f0196fc996c1dcd12866d57d1e45d50487', 13),
    ('J-30901276-5', 'Cacao Paria Experiencias, C.A.', 'operador turístico', 25, 'PS-SUC-1246', 10.67, -63.24, 30, '08:00', '17:00', '01340123450062345678', 'sha256$cb43457d8ec35486b0336c57972c6ab6c348f9916d84bcd52e579e6f8aecff25', 14),
    ('J-31012387-6', 'Lancha Taxi Morrocoy, C.A.', 'transporte acuático', 60, 'PS-FAL-1357', 10.793, -68.317, 1, '07:00', '17:00', '01340123450072345678', 'sha256$18bc3342a5d61e24fee72360d22f115d6f93939152e22ad20ada2c7e7ef4111d', 15),
    ('J-31123498-7', 'Casa del Maracucho, C.A.', 'restaurante', 70, 'PS-ZUL-1468', 10.641, -71.6125, 6, '10:00', '22:00', '01340123450082345678', 'sha256$b5e5275b0e1e407a36150581a9e1bc71ac4969b8ba981441bac03a1853f92828', 16),
    ('J-31234509-8', 'Margarita Patrimonio Tours, C.A.', 'operador turístico', 45, 'PS-NES-1579', 11.03, -63.862, 100, '08:00', '18:00', '01340123450092345678', 'sha256$36fef3d2e659cafaade47872e554a52e208293246f05609fdf8671c7e46e2c15', 17),
    ('J-31345610-9', 'Gran Sabana Expediciones, C.A.', 'operador turístico', 35, 'PS-BOL-1680', 4.6, -61.11, 910, '06:00', '18:00', '01340123450102345678', 'sha256$9e1ff689aeecca30d6f49b65847a6792f28fe1b369a6e0495fb43f61457cbdaa', 18);

-- Autor: Luis · RR-26, RR-28
INSERT INTO institucion (rif_institucional, denominacion_oficial, nivel_territorial, enlace_primer_nombre, enlace_segundo_nombre, enlace_primer_apellido, enlace_segundo_apellido, decreto_adscripcion, contrasena, id_generador) VALUES
    ('G-20000101-0', 'Instituto del Patrimonio Cultural', 'nacional', 'Raquel', NULL, 'Domínguez', 'Peña', 'Decreto 1.234 G.O. 38.500', 'sha256$eef65ea2d106f07a0619d0c484a3af80f28b5014c73a63c300d9a1127f2ed6a9', 27),
    ('G-20000202-1', 'Ministerio del Poder Popular para el Turismo', 'nacional', 'Héctor', 'Manuel', 'Linares', 'Soto', 'Decreto 2.345 G.O. 39.101', 'sha256$37a6234c8205d18de62893b56e2514fe009408324572e850f3dd93e588da4bb1', 28),
    ('G-20000303-2', 'Instituto Nacional de Parques', 'nacional', 'Ana', 'Lucía', 'Barrios', NULL, 'Decreto 3.456 G.O. 36.292', 'sha256$796b49923900a5870aa9ed165a7e5494bab4109cd32e8cecbcc6d8891aeb30f5', 29),
    ('G-20000404-3', 'Alcaldía del Municipio Libertador (Mérida)', 'municipal', 'Pedro', NULL, 'Ramos', 'Uzcátegui', 'Gaceta Municipal 2024-17', 'sha256$5d3c22d87854f9545b6bc32c2fd534a31259d5654e22843b0458a08a77591006', 30),
    ('G-20000505-4', 'Gobernación del Estado Falcón', 'estadal', 'Marisol', NULL, 'Medina', 'Chirino', 'Gaceta del Estado 2025-03', 'sha256$4fb4c78c8a7b6f69dc788ffc6cec58788096fd8d531838c399a6210816456ea0', 31),
    ('G-20000606-5', 'Instituto de Vialidad y Mantenimiento del Zulia', 'estadal', 'Oswaldo', 'José', 'Parra', 'Finol', 'Gaceta del Estado 2024-41', 'sha256$a38983650cc76f6598fa680dac36a3d9b6e795e69eeed118e32a245bd8301f5c', 32);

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
    ('J-31345610-9', 'Traslado en 4x4', 'transporte especializado');

-- Las claves sustitutas se cargaron con valores explícitos: se alinean las secuencias.
SELECT setval(pg_get_serial_sequence('generador', 'id_generador'), (SELECT MAX(id_generador) FROM generador));
SELECT setval(pg_get_serial_sequence('validador', 'id_validador'), (SELECT MAX(id_validador) FROM validador));

COMMIT;
*/
