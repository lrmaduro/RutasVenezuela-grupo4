-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  08_reportes.sql · Vistas de los 3 reportes (vr01 a vr03).
--  Cada vista tiene las columnas de parámetros (para el WHERE) y las de salida.
--  Cuando un parámetro obliga a contar después de filtrar (un rango de fechas, por
--  ejemplo), la vista deja el detalle y el reporte es la consulta «Uso» de su
--  comentario, con GROUP BY. web/server.js ejecuta esas mismas consultas.
--  Las listas (categorías, eventos, rutas) van separadas por «; ».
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
