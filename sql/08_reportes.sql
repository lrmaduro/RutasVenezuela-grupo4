-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  08_reportes.sql · Vistas de los 7 reportes (vr01 a vr07).
--  Cada vista tiene las columnas de parámetros (para el WHERE) y las de salida.
--  Cuando un parámetro obliga a contar después de filtrar (un rango de fechas, por
--  ejemplo), la vista deja el detalle y el reporte es la consulta «Uso» de su
--  comentario, con GROUP BY. web/server.js ejecuta esas mismas consultas.
--  Las listas (categorías, rutas, hitos, servicios) van separadas por «; ».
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

-- Apoyo de REP-04: tipo y nombre de quien puede reportar una incidencia.
-- Autor: Mauricio
CREATE VIEW v_generador AS
SELECT id_generador, 'visitante' AS tipo, primer_nombre || ' ' || primer_apellido AS nombre
  FROM visitante
 WHERE id_generador IS NOT NULL
UNION ALL
SELECT id_generador, 'guía', num_registro_turistico || ' ' || codigo_licencia
  FROM guia
 WHERE id_generador IS NOT NULL
UNION ALL
SELECT id_generador, 'institución', denominacion_oficial
  FROM institucion
 WHERE id_generador IS NOT NULL;

-- Apoyo de REP-04: hito o vía que afecta cada incidencia.
-- Autor: Mauricio
CREATE VIEW v_incidencia_objeto AS
SELECT numero_reporte, 'Hito' AS tipo, hito_nombre AS nombre, hito_municipio AS municipio, hito_estado AS estado
  FROM incidencia
 WHERE hito_nombre IS NOT NULL
UNION ALL
SELECT numero_reporte, 'Vía', via_nombre, via_municipio, via_estado
  FROM incidencia
 WHERE via_nombre IS NOT NULL;

-- REP-04 · RF-REP-04: una fila por incidencia. Los días abiertos se cuentan hasta
-- hoy; las resueltas no los tienen porque el modelo no guarda la fecha de cierre.
-- El guía no tiene nombre en el modelo: se muestra su registro y su licencia.
-- Uso: SELECT * FROM vr04_incidencias
--       WHERE estado = 'activo' AND tipo_objeto = 'Hito' AND tipo_generador = 'institución'
--         AND fecha_deteccion BETWEEN '2026-11-01' AND '2026-12-31';
-- Conteo por severidad y estado:
--      SELECT severidad, estado, COUNT(*) AS incidencias
--        FROM vr04_incidencias
--       WHERE fecha_deteccion BETWEEN '2026-11-01' AND '2026-12-31'
--       GROUP BY severidad, estado
--       ORDER BY severidad, estado;
-- Autor: Mauricio
CREATE VIEW vr04_incidencias AS
SELECT i.numero_reporte, i.fecha_hora_deteccion,
       CAST(i.fecha_hora_deteccion AS DATE) AS fecha_deteccion,   -- excepción: CAST a DATE para filtrar por día
       o.tipo AS tipo_objeto, o.nombre AS objeto, o.municipio AS objeto_municipio, o.estado AS objeto_estado,
       g.tipo AS tipo_generador, g.nombre AS generador, i.severidad, i.estado,
       iv.denominacion_oficial AS institucion_verifica, i.fecha_estimada_resolucion, i.fecha_prorroga,
       i.justificacion, fn_dias_abiertos(i.fecha_hora_deteccion, i.estado) AS dias_abiertos,
       ic.denominacion_oficial AS institucion_cierra
  FROM incidencia i
  JOIN v_incidencia_objeto o ON o.numero_reporte = i.numero_reporte
  JOIN v_generador g ON g.id_generador = i.id_generador
  LEFT JOIN institucion iv ON iv.rif_institucional = i.rif_verifica
  LEFT JOIN institucion ic ON ic.rif_institucional = i.rif_cierra
 ORDER BY i.severidad = 'crítico' DESC, i.severidad = 'medio' DESC, i.estado = 'resuelto',
          fn_dias_abiertos(i.fecha_hora_deteccion, i.estado) DESC, i.numero_reporte;

-- REP-05 · RF-REP-05: desempeño y calidad de rutas. Una fila por ruta y evaluación
-- verificada (una sola fila, sin evaluación, si la ruta no tiene ninguna).
-- Uso: SELECT ruta, municipio, estado, tipo, nivel_dificultad, recorridos,
--             COUNT(codigo_resena) AS evaluaciones_verificadas, AVG(calificacion) AS calificacion_promedio,
--             AVG(indice_seguridad) AS seguridad_promedio, guias_adscritos
--        FROM vr05_desempeno_rutas
--       WHERE fecha_emision BETWEEN '2026-11-01' AND '2026-12-31' AND tipo = 'Fija'
--       GROUP BY ruta, municipio, estado, tipo, nivel_dificultad, recorridos, guias_adscritos
--       ORDER BY COUNT(codigo_resena) = 0, calificacion_promedio DESC;
-- Sin rango de fechas salen todas las rutas; con rango, solo las evaluadas en él.
-- Autor: Carlota
CREATE VIEW vr05_desempeno_rutas AS
SELECT r.nombre AS ruta, r.municipio, r.estado, r.tipo, r.nivel_dificultad, r.recorridos,
       (SELECT COUNT(*) FROM adscrito_a a
         WHERE a.ruta_estado = r.estado AND a.ruta_municipio = r.municipio
           AND a.ruta_nombre = r.nombre) AS guias_adscritos,
       e.codigo_resena, e.fecha_emision, e.calificacion, e.indice_seguridad
  FROM va_ruta r
  LEFT JOIN evaluacion e
    ON e.ruta_estado = r.estado AND e.ruta_municipio = r.municipio AND e.ruta_nombre = r.nombre
   AND e.verificacion_recorrido;

-- REP-06 · RF-REP-06: experiencias promocionales por comercio y guía, una fila por
-- experiencia. La calificación es el promedio de la ruta (vc04_promedio_ruta).
-- Uso: SELECT * FROM vr06_experiencias WHERE vigencia = 'vigente' AND ruta = 'Ruta Colonial de Coro';
-- Otros parámetros: comercio, guia_registro y guia_licencia.
-- Autor: Luis
CREATE VIEW vr06_experiencias AS
SELECT e.titulo, e.fecha_activacion, e.fecha_vencimiento,
       fn_vigencia(e.fecha_activacion, e.fecha_vencimiento) AS vigencia,
       e.rif_comercio, c.razon_social AS comercio, e.guia_registro, e.guia_licencia,
       e.ruta_nombre AS ruta, e.ruta_municipio, e.ruta_estado,
       fn_hitos_experiencia(e.titulo, e.fecha_activacion) AS hitos_incluidos,
       fn_servicios_experiencia(e.titulo, e.fecha_activacion) AS servicios_integrados,
       e.precio_total, e.porcentaje_descuento, e.cupo_maximo, p.calificacion_promedio
  FROM experiencia e
  JOIN comercio c ON c.rif = e.rif_comercio
  LEFT JOIN vc04_promedio_ruta p
    ON p.ruta_estado = e.ruta_estado AND p.ruta_municipio = e.ruta_municipio AND p.ruta_nombre = e.ruta_nombre
 ORDER BY c.razon_social, e.fecha_activacion DESC, e.titulo;

-- REP-07 · RF-REP-07: disponibilidad operativa de paradas, una fila por parada y
-- vía adyacente. habilitada_transbordo es de la parada y se repite en sus vías.
-- Uso: SELECT * FROM vr07_disponibilidad_paradas
--       WHERE modalidad = 'autobús' AND estado_operativo = 'activa' AND via = 'Av. Los Médanos';
-- Por ruta (va_ruta_parada lee incluye_parada):
--      SELECT * FROM vr07_disponibilidad_paradas
--       WHERE codigo_terminal IN (SELECT codigo_terminal FROM va_ruta_parada
--                                  WHERE ruta_nombre = 'Ruta Colonial de Coro');
-- Autor: Carlota
CREATE VIEW vr07_disponibilidad_paradas AS
SELECT p.codigo_terminal, p.nombre AS parada, p.nombre_modalidad AS modalidad, p.estado_operativo,
       p.hora_apertura, p.hora_cierre, p.frecuencia_min, p.aforo_maximo, p.adecuacion_discapacidad,
       v.via_estado, v.via_municipio, v.via_nombre AS via, v.estado_habilitacion AS estado_via,
       v.incidencias_vigentes AS incidencias_activas,
       fn_parada_habilitada(p.codigo_terminal) AS habilitada_transbordo
  FROM parada p
  LEFT JOIN v_parada_via v ON v.codigo_terminal = p.codigo_terminal
 ORDER BY p.nombre_modalidad, fn_parada_habilitada(p.codigo_terminal), p.nombre, p.codigo_terminal, v.via_nombre;
