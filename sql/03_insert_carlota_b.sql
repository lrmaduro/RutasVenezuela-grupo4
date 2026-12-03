-- =============================================================================
--  PARTE DE CARLOTA (comentada)
--  Todo el contenido de este archivo está dentro de un bloque de comentario para
--  que el gestor no lo ejecute. Para activarlo: borrar la línea que abre el
--  comentario (barra-asterisco, justo debajo de este encabezado) y la línea que
--  lo cierra (asterisco-barra, al final del archivo).
-- =============================================================================
/*
-- =============================================================================
--  RutasVenezuela · Carga de datos · Historial de recorridos
--  Autor: Carlota
--  Tablas: realiza, realiza_fecha_hora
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
    ('cédula de identidad', 'V-23890123', 'Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial');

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
    ('cédula de identidad', 'V-23890123', 'Nueva Esparta', 'Arismendi', 'Isla de Margarita patrimonial', '2026-11-24 09:00:00');

COMMIT;
*/
