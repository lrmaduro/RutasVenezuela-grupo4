-- =============================================================================
--  PARTE DE LUIS (comentada)
--  Todo el contenido de este archivo está dentro de un bloque de comentario para
--  que el gestor no lo ejecute. Para activarlo: borrar la línea que abre el
--  comentario (barra-asterisco, justo debajo de este encabezado) y la línea que
--  lo cierra (asterisco-barra, al final del archivo).
-- =============================================================================
/*
-- =============================================================================
--  RutasVenezuela · Carga de datos · Evaluaciones
--  Autor: Luis
--  Tabla: evaluacion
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
    ('RES-0016', 5, 4, '2026-11-17', 'Muy buena atención en la catedral.', TRUE, 'cédula de identidad', 'V-21654987', NULL, NULL, NULL, 'Falcón', 'Miranda', 'Santa Ana', 'Catedral de Coro');

COMMIT;
*/
