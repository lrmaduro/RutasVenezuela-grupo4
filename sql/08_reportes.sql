-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  08_reportes.sql · Vistas de los 7 reportes (vr01 a vr07). Los parámetros del
--  reporte son el WHERE que se aplica sobre la vista.
-- =============================================================================

-- REP-01 · RF-REP-01: afluencia por día en hitos (pasos) y rutas (recorridos).
-- La fecha queda como columna para filtrar un rango.
-- Uso: SELECT nombre, SUM(visitas) FROM vr01_afluencia
--       WHERE fecha BETWEEN '2026-11-01' AND '2026-11-30' GROUP BY nombre;
-- Autor: Carlota
CREATE VIEW vr01_afluencia AS
SELECT 'Hito' AS tipo, hito_estado AS estado, hito_municipio AS municipio, hito_nombre AS nombre,
       CAST(fecha_hora AS DATE) AS fecha, COUNT(*) AS visitas,   -- excepción: CAST a DATE para agrupar por día
       COUNT(DISTINCT tipo_doc_visitante || ' ' || num_doc_visitante) AS visitantes_distintos
  FROM registra_fecha_hora
 GROUP BY hito_estado, hito_municipio, hito_nombre, CAST(fecha_hora AS DATE)   -- excepción: CAST a DATE para agrupar por día
UNION ALL
SELECT 'Ruta', ruta_estado, ruta_municipio, ruta_nombre,
       CAST(fecha_hora AS DATE), COUNT(*),   -- excepción: CAST a DATE para agrupar por día
       COUNT(DISTINCT tipo_doc_visitante || ' ' || num_doc_visitante)
  FROM realiza_fecha_hora
 GROUP BY ruta_estado, ruta_municipio, ruta_nombre, CAST(fecha_hora AS DATE)   -- excepción: CAST a DATE para agrupar por día
 ORDER BY 1, 5 DESC, 4;

-- REP-02 · RF-REP-02: estado de conservación de los hitos de cada municipio e
-- hitos con incidencias vigentes.
-- Autor: Mauricio
CREATE VIEW vr02_conservacion_hitos AS
SELECT h.nombre_estado AS estado, h.nombre_municipio AS municipio, COUNT(*) AS total_hitos,
       (SELECT COUNT(*) FROM hito x
         WHERE x.nombre_estado = h.nombre_estado AND x.nombre_municipio = h.nombre_municipio
           AND x.estado_operativo = 'disponible') AS disponibles,
       (SELECT COUNT(*) FROM hito x
         WHERE x.nombre_estado = h.nombre_estado AND x.nombre_municipio = h.nombre_municipio
           AND x.estado_operativo = 'en restauración') AS en_restauracion,
       (SELECT COUNT(*) FROM hito x
         WHERE x.nombre_estado = h.nombre_estado AND x.nombre_municipio = h.nombre_municipio
           AND x.estado_operativo = 'clausurado temporalmente') AS clausurados,
       (SELECT COUNT(*) FROM hito x
         WHERE x.nombre_estado = h.nombre_estado AND x.nombre_municipio = h.nombre_municipio
           AND EXISTS (SELECT 1 FROM v_incidencia_vigente i
                        WHERE i.hito_estado = x.nombre_estado AND i.hito_municipio = x.nombre_municipio
                          AND i.hito_parroquia = x.nombre_parroquia
                          AND i.hito_nombre = x.nombre)) AS con_incidencia_activa
  FROM hito h
 GROUP BY h.nombre_estado, h.nombre_municipio
 ORDER BY h.nombre_estado, h.nombre_municipio;

-- REP-03 · RF-REP-03: demanda de servicios medida en credenciales, con
-- beneficiarios y monto abonado.
-- Uso: SELECT * FROM vr03_demanda_servicios WHERE rif = 'J-30678943-2';
-- Autor: Luis
CREATE VIEW vr03_demanda_servicios AS
SELECT m.razon_social AS comercio, m.rif, s.nombre AS servicio, s.tipologia,
       COUNT(c.codigo_verificacion) AS credenciales, COUNT(c.fecha_hora_canje) AS canjeadas,
       SUM(c.cantidad_beneficiarios) AS beneficiarios, SUM(c.monto_abonado) AS monto_abonado
  FROM servicio s
  JOIN comercio m ON m.rif = s.rif_comercio
  LEFT JOIN credencial c ON c.rif_comercio = s.rif_comercio AND c.nombre_servicio = s.nombre
 GROUP BY m.razon_social, m.rif, s.nombre, s.tipologia
 ORDER BY credenciales DESC, m.razon_social, s.nombre;

-- REP-04 · RF-REP-04: incidencias por severidad y estado, en hitos y en vías, con
-- el promedio de días entre la detección y la fecha estimada de resolución.
-- Cada fila es un día de detección, para poder filtrar un rango de fechas.
-- Uso: SELECT severidad, estado, SUM(incidencias) FROM vr04_incidencias
--       WHERE fecha BETWEEN '2026-11-01' AND '2026-12-31' GROUP BY severidad, estado;
-- Autor: Mauricio
CREATE VIEW vr04_incidencias AS
SELECT severidad, estado, CAST(fecha_hora_deteccion AS DATE) AS fecha,   -- excepción: CAST a DATE para agrupar por día
       COUNT(*) AS incidencias, COUNT(hito_nombre) AS en_hitos, COUNT(via_nombre) AS en_vias,
       SUM(fecha_estimada_resolucion - CAST(fecha_hora_deteccion AS DATE)) AS dias_resolucion   -- excepción: CAST a DATE para restar días
  FROM incidencia
 GROUP BY severidad, estado, CAST(fecha_hora_deteccion AS DATE)   -- excepción: CAST a DATE para agrupar por día
 ORDER BY severidad, estado, fecha;

-- REP-05 · RF-REP-05: desempeño de cada ruta: recorridos, evaluaciones,
-- promedios e incidencias vigentes en las vías que recorre.
-- Autor: Carlota
CREATE VIEW vr05_desempeno_rutas AS
SELECT r.estado, r.municipio, r.nombre AS ruta, r.tipo, r.nivel_dificultad, r.recorridos,
       p.evaluaciones, p.calificacion_promedio, p.seguridad_promedio,
       (SELECT COUNT(*)
          FROM transcurrido t
          JOIN v_incidencia_vigente i
            ON i.via_estado = t.via_estado AND i.via_municipio = t.via_municipio AND i.via_nombre = t.via_nombre
         WHERE t.ruta_estado = r.estado AND t.ruta_municipio = r.municipio
           AND t.ruta_nombre = r.nombre) AS incidencias_activas_en_vias
  FROM va_ruta r
  LEFT JOIN vc04_promedio_ruta p
    ON p.ruta_estado = r.estado AND p.ruta_municipio = r.municipio AND p.ruta_nombre = r.nombre
 ORDER BY r.recorridos DESC, r.nombre;

-- REP-06 · RF-REP-06: experiencias promocionales por comercio y guía. Una fila
-- por cada servicio integrado (o una sola si no integra servicios).
-- Autor: Luis
CREATE VIEW vr06_experiencias AS
SELECT c.razon_social AS comercio, e.guia_registro, e.guia_licencia, e.titulo, e.fecha_activacion,
       e.fecha_vencimiento, e.ruta_nombre AS ruta, e.precio_total, e.porcentaje_descuento, e.cupo_maximo,
       (SELECT COUNT(*) FROM incluye i
         WHERE i.exp_titulo = e.titulo AND i.exp_fecha_activacion = e.fecha_activacion) AS hitos,
       s.nombre_servicio AS servicio_integrado
  FROM experiencia e
  JOIN comercio c ON c.rif = e.rif_comercio
  LEFT JOIN integra s ON s.exp_titulo = e.titulo AND s.exp_fecha_activacion = e.fecha_activacion
 ORDER BY c.razon_social, e.fecha_activacion DESC, e.titulo, s.nombre_servicio;

-- Apoyo de REP-07: vías adyacentes a cada parada con su estado.
-- Autor: Carlota
CREATE VIEW v_parada_via AS
SELECT a.codigo_terminal, v.nombre_estado, v.nombre_municipio, v.nombre, v.estado_habilitacion
  FROM adyacente_a a
  JOIN via v
    ON v.nombre_estado = a.via_estado AND v.nombre_municipio = a.via_municipio AND v.nombre = a.via_nombre;

-- REP-07 · RF-REP-07: disponibilidad operativa de las paradas: vías habilitadas
-- y cerradas, incidencias vigentes en esas vías y si la parada puede operar.
-- Autor: Carlota
CREATE VIEW vr07_disponibilidad_paradas AS
SELECT p.codigo_terminal, p.nombre AS parada, p.nombre_modalidad AS modalidad, p.estado_operativo,
       p.hora_apertura, p.hora_cierre,
       (SELECT COUNT(*) FROM v_parada_via v
         WHERE v.codigo_terminal = p.codigo_terminal AND v.estado_habilitacion = 'habilitada') AS vias_habilitadas,
       (SELECT COUNT(*) FROM v_parada_via v
         WHERE v.codigo_terminal = p.codigo_terminal AND v.estado_habilitacion <> 'habilitada') AS vias_cerradas,
       (SELECT COUNT(*) FROM v_parada_via v
          JOIN v_incidencia_vigente i
            ON i.via_estado = v.nombre_estado AND i.via_municipio = v.nombre_municipio AND i.via_nombre = v.nombre
         WHERE v.codigo_terminal = p.codigo_terminal) AS incidencias_activas,
       (p.estado_operativo = 'activa'
        AND EXISTS (SELECT 1 FROM v_parada_via v
                     WHERE v.codigo_terminal = p.codigo_terminal
                       AND v.estado_habilitacion = 'habilitada')) AS operativa
  FROM parada p
 ORDER BY p.nombre;
