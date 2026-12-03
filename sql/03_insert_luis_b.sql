-- =============================================================================
--  PARTE DE LUIS (comentada)
--  Todo el contenido de este archivo está dentro de un bloque de comentario para
--  que el gestor no lo ejecute. Para activarlo: borrar la línea que abre el
--  comentario (barra-asterisco, justo debajo de este encabezado) y la línea que
--  lo cierra (asterisco-barra, al final del archivo).
-- =============================================================================
/*
-- =============================================================================
--  RutasVenezuela · Carga de datos · Oferta y acceso
--  Autor: Luis
--  Tablas: experiencia, incluye, integra, credencial
-- =============================================================================

BEGIN;

-- Autor: Luis · RR-30, RR-31
INSERT INTO experiencia (titulo, fecha_activacion, descripcion, precio_total, cupo_maximo, porcentaje_descuento, fecha_vencimiento, codigo_promocional, rif_comercio, guia_registro, guia_licencia, ruta_estado, ruta_municipio, ruta_nombre) VALUES
    ('Caracas Colonial con Café', '2026-11-02', 'Recorrido por el casco histórico con desayuno criollo incluido.', 1750.0, 20, 10.0, '2027-03-31', 'CCSCOL10', 'J-30890165-4', 'RNT-2301', 'LG-9001', 'Distrito Capital', 'Libertador', 'Ruta del Casco Histórico de Caracas'),
    ('Noche de Teatro y Quinta de Anauco', '2026-11-15', 'Visita cultural con acompañamiento de guía.', 1250.0, 15, 5.0, '2027-02-28', 'CCSCUL05', 'J-30890165-4', 'RNT-2302', 'LG-9002', 'Distrito Capital', 'Libertador', 'Caracas Cultural: Teresa Carreño y Quinta de Anauco'),
    ('Mérida Colonial y Cumbres', '2026-11-01', 'Ciudad colonial, teleférico y parque con baquiano.', 4200.0, 12, 15.0, '2027-04-30', 'MERCUM15', 'J-30678943-2', 'RNT-2411', 'LG-9011', 'Mérida', 'Libertador', 'Mérida Colonial y Teleférico'),
    ('Páramo y Laguna de Mucubají', '2026-12-01', 'Jornada de alta montaña en el páramo merideño.', 3600.0, 10, 0.0, '2027-05-31', NULL, 'J-30678943-2', 'RNT-2411', 'LG-9011', 'Mérida', 'Rangel', 'Ruta de los Páramos Merideños'),
    ('Coro Patrimonio de la Humanidad', '2026-11-08', 'Casco colonial y dunas con alojamiento incluido.', 3900.0, 18, 12.5, '2027-03-15', 'COROPH12', 'J-30456721-0', 'RNT-2520', 'LG-9020', 'Falcón', 'Miranda', 'Ruta Colonial de Coro'),
    ('Ciudad Bolívar, Cuna del Congreso', '2026-11-20', 'Historia de la Angostura de Bolívar.', 1500.0, 25, 8.0, '2027-02-15', 'CBOL0820', 'J-31345610-9', 'RNT-2630', 'LG-9030', 'Bolívar', 'Heres', 'Ruta Histórica de Ciudad Bolívar'),
    ('Castillos y Cacao de Cumaná', '2026-11-25', 'Fortalezas coloniales y degustación de cacao.', 2700.0, 16, 0.0, '2027-03-20', NULL, 'J-30789054-3', 'RNT-2740', 'LG-9040', 'Sucre', 'Sucre', 'Ruta de los Castillos de Cumaná'),
    ('Maracaibo Histórica y Zuliana', '2026-12-02', 'Centro histórico y cena zuliana.', 2200.0, 20, 7.5, '2027-04-10', 'MCBHZ075', 'J-31123498-7', 'RNT-2850', 'LG-9050', 'Zulia', 'Maracaibo', 'Ruta Maracucha Histórica');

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
    ('Coro Patrimonio de la Humanidad', '2026-11-08', 'Falcón', 'Miranda', 'Santa Ana', 'Casa de las Ventanas de Hierro'),
    ('Coro Patrimonio de la Humanidad', '2026-11-08', 'Falcón', 'Miranda', 'San Antonio', 'Parque Nacional Los Médanos de Coro'),
    ('Ciudad Bolívar, Cuna del Congreso', '2026-11-20', 'Bolívar', 'Heres', 'Catedral', 'Casa del Congreso de Angostura'),
    ('Ciudad Bolívar, Cuna del Congreso', '2026-11-20', 'Bolívar', 'Heres', 'Catedral', 'Paseo Orinoco'),
    ('Castillos y Cacao de Cumaná', '2026-11-25', 'Sucre', 'Sucre', 'Altagracia', 'Castillo de San Antonio de la Eminencia'),
    ('Castillos y Cacao de Cumaná', '2026-11-25', 'Sucre', 'Sucre', 'Altagracia', 'Plaza Bolívar de Cumaná'),
    ('Maracaibo Histórica y Zuliana', '2026-12-02', 'Zulia', 'Maracaibo', 'Bolívar', 'Plaza Bolívar de Maracaibo'),
    ('Maracaibo Histórica y Zuliana', '2026-12-02', 'Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo');

-- Autor: Luis · RR-32
INSERT INTO integra (exp_titulo, exp_fecha_activacion, rif_comercio, nombre_servicio) VALUES
    ('Caracas Colonial con Café', '2026-11-02', 'J-30890165-4', 'Desayuno criollo'),
    ('Mérida Colonial y Cumbres', '2026-11-01', 'J-30678943-2', 'Entrada al Teleférico Mukumbarí'),
    ('Mérida Colonial y Cumbres', '2026-11-01', 'J-30567832-1', 'Menú andino'),
    ('Páramo y Laguna de Mucubají', '2026-12-01', 'J-30678943-2', 'Equipo de montaña'),
    ('Coro Patrimonio de la Humanidad', '2026-11-08', 'J-30456721-0', 'Traslado a Los Médanos'),
    ('Castillos y Cacao de Cumaná', '2026-11-25', 'J-30789054-3', 'Degustación de cacao'),
    ('Maracaibo Histórica y Zuliana', '2026-12-02', 'J-31123498-7', 'Menú zuliano');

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
    ('CRD-2026-0012', '2026-12-20 10:00:00', 3600.0, 2, 'emitido', NULL, 'cédula de identidad', 'V-24012345', NULL, NULL, NULL, NULL, 'J-30678943-2', 'Equipo de montaña', 11);

COMMIT;
*/
