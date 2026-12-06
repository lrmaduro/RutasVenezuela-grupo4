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

-- Incidencias activas y vencidas (vistas vr02, vr04, vr05, vr07 y vc06): filtran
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
