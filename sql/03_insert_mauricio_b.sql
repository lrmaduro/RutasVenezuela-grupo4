-- =============================================================================
--  RutasVenezuela · Carga de datos · Historial de pasos e Incidencias
--  Autor: Mauricio
--  Tablas: registra, registra_fecha_hora, incidencia (dependen de visitantes, instituciones y vías cargados por Luis y Carlota)
-- =============================================================================

DO $carga$
BEGIN
    IF NOT (EXISTS (SELECT 1 FROM visitante) AND EXISTS (SELECT 1 FROM institucion) AND EXISTS (SELECT 1 FROM via)) THEN
        RAISE NOTICE 'Se omiten registra e incidencia: faltan visitantes, instituciones o vías (carga de Luis y Carlota).';
        RETURN;
    END IF;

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
        ('cédula de identidad', 'V-21654987', 'Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro');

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
        ('cédula de identidad', 'V-21654987', 'Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro', '2026-11-16 09:00:00');

    -- Autor: Mauricio · RR-39, RR-40, RR-41, RR-42, RR-43, RR-44, RR-52
    INSERT INTO incidencia (fecha_hora_deteccion, fecha_estimada_resolucion, narrativa, estado, severidad, fecha_prorroga, justificacion, id_generador, hito_estado, hito_municipio, hito_parroquia, hito_nombre, via_estado, via_municipio, via_nombre, tramo_inicio_latitud, tramo_inicio_longitud, tramo_fin_latitud, tramo_fin_longitud, rif_verifica, rif_cierra) VALUES
        ((CURRENT_DATE - 13) + TIME '09:15', CURRENT_DATE + (17), 'Cierre de la calle Vargas por trabajos de repavimentación.', 'activo', 'medio', NULL, NULL, 30, NULL, NULL, NULL, NULL, 'Mérida', 'Libertador', 'Calle 23 Vargas', 8.5902, -71.157, 8.5896, -71.155, 'G-20000404-3', NULL),
        ((CURRENT_DATE - 8) + TIME '15:40', CURRENT_DATE - 2, 'Derrumbe parcial de un muro en el paseo de acceso al castillo.', 'activo', 'crítico', CURRENT_DATE + (15), 'La cuadrilla requiere materiales adicionales.', 27, 'Sucre', 'Sucre', 'Santa Inés', 'Castillo de Santa María de la Cabeza', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'G-20000101-0', NULL),
        ((CURRENT_DATE - 5) + TIME '11:00', CURRENT_DATE + (7), 'Luminarias dañadas en el ingreso al teatro.', 'activo', 'bajo', NULL, NULL, 27, 'Zulia', 'Maracaibo', 'Bolívar', 'Teatro Baralt', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'G-20000101-0', NULL),
        ((CURRENT_DATE - 2) + TIME '08:30', CURRENT_DATE + (12), 'Socavón en la avenida Perimetral que dificulta el paso de autobuses.', 'preliminar', 'medio', NULL, NULL, 7, NULL, NULL, NULL, NULL, 'Sucre', 'Sucre', 'Av. Perimetral', 10.469, -64.181, 10.471, -64.174, NULL, NULL),
        ((CURRENT_DATE - 1) + TIME '07:45', CURRENT_DATE + (9), 'Sendero resbaladizo por lluvias, riesgo de caída en el tramo de escalinatas.', 'preliminar', 'medio', NULL, NULL, 21, NULL, NULL, NULL, NULL, 'Mérida', 'Libertador', 'Sendero Sierra Nevada', 8.557, -71.088, 8.5545, -71.07, NULL, NULL),
        ((CURRENT_DATE - 30) + TIME '10:00', CURRENT_DATE - 23, 'Rotura de tubería que inundó el área de acceso a la capilla.', 'resuelto', 'medio', NULL, NULL, 11, 'Mérida', 'Rangel', 'San Rafael', 'Capilla de Piedra de San Rafael de Mucuchíes', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'G-20000404-3', 'G-20000404-3'),
        ((CURRENT_DATE - 49) + TIME '14:00', CURRENT_DATE - 34, 'Árbol caído sobre la vía hacia Los Médanos.', 'resuelto', 'bajo', NULL, NULL, 23, NULL, NULL, NULL, NULL, 'Falcón', 'Miranda', 'Av. Los Médanos', 11.415, -69.68, 11.418, -69.676, 'G-20000505-4', 'G-20000505-4'),
        ((CURRENT_DATE - 4) + TIME '13:20', CURRENT_DATE + (2), 'Pintura vandálica en la fachada.', 'activo', 'bajo', CURRENT_DATE + (19), 'Se espera la autorización para la restauración.', 28, 'Zulia', 'Maracaibo', 'Bolívar', 'Catedral de Maracaibo', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'G-20000202-1', NULL);
END
$carga$;
