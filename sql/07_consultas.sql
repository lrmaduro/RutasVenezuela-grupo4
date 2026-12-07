-- =============================================================================
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  07_consultas.sql · Vistas de las 7 consultas de valor agregado (vc01 a vc07)
--  y vistas de lectura de la aplicación (va_*).
--  Los parámetros de cada consulta son el WHERE que se aplica sobre la vista;
--  cada una trae un ejemplo de uso. Si el parámetro es una posición libre (C03 y
--  C05), el cálculo va en la consulta que ejecuta web/server.js sobre la vista.
--  Las vistas no muestran contraseñas. Las que tienen datos de un actor
--  (va_perfil_*, va_mis_rutas, va_historial, va_credencial) las filtra el servidor con la
--  sesión iniciada.
-- =============================================================================

-- RR-44: incidencias vigentes: activas cuya fecha límite (la prórroga o, si no
-- hay, la fecha estimada) no ha pasado. La usan v_parada_via y los reportes.
-- Autor: Mauricio
CREATE VIEW v_incidencia_vigente AS
SELECT numero_reporte, severidad, fecha_hora_deteccion, hito_estado, hito_municipio, hito_parroquia, hito_nombre,
       via_estado, via_municipio, via_nombre
  FROM incidencia
 WHERE estado = 'activo'
   AND ((fecha_prorroga IS NULL AND fecha_estimada_resolucion >= CURRENT_DATE)   -- excepción: CURRENT_DATE para comparar con hoy
     OR fecha_prorroga >= CURRENT_DATE);   -- excepción: CURRENT_DATE para comparar con hoy

-- Vías adyacentes a cada parada, su estado y sus incidencias vigentes. La usan
-- vc06, vr07 y fn_parada_habilitada.
-- Autor: Carlota
CREATE VIEW v_parada_via AS
SELECT a.codigo_terminal, a.via_estado, a.via_municipio, a.via_nombre, v.estado_habilitacion,
       (SELECT COUNT(*) FROM v_incidencia_vigente i
         WHERE i.via_estado = a.via_estado AND i.via_municipio = a.via_municipio
           AND i.via_nombre = a.via_nombre) AS incidencias_vigentes
  FROM adyacente_a a
  JOIN via v
    ON v.nombre_estado = a.via_estado AND v.nombre_municipio = a.via_municipio AND v.nombre = a.via_nombre;

-- =============================================================================
-- 1. CONSULTAS DE VALOR AGREGADO
-- =============================================================================

-- C01 · RF-VA-01: ficha de un hito (ubicación, estado, categorías) y las rutas
-- donde está incluido. Una fila por cada categoría y ruta.
-- Uso: SELECT * FROM vc01_ficha_hito WHERE hito = 'Catedral de Caracas';
-- Autor: Mauricio
CREATE VIEW vc01_ficha_hito AS
SELECT h.nombre_estado AS estado, h.nombre_municipio AS municipio, h.nombre_parroquia AS parroquia,
       h.nombre AS hito, h.latitud, h.longitud, h.elevacion, h.estado_operativo, h.libre_acceso,
       c.nombre_categoria AS categoria,
       i.ruta_estado, i.ruta_municipio, i.ruta_nombre, i.orden AS orden_en_ruta
  FROM hito h
  LEFT JOIN clasificado_en c
    ON c.hito_estado = h.nombre_estado AND c.hito_municipio = h.nombre_municipio
   AND c.hito_parroquia = h.nombre_parroquia AND c.hito_nombre = h.nombre
  LEFT JOIN incluye_hito i
    ON i.hito_estado = h.nombre_estado AND i.hito_municipio = h.nombre_municipio
   AND i.hito_parroquia = h.nombre_parroquia AND i.hito_nombre = h.nombre
 ORDER BY h.nombre, h.nombre_estado, c.nombre_categoria, i.ruta_nombre;

-- C01 · RF-VA-01: horario de visita del hito, una fila por día.
-- Uso: SELECT * FROM vc01_horario_hito WHERE hito = 'Catedral de Caracas';
-- Autor: Mauricio
CREATE VIEW vc01_horario_hito AS
SELECT hito_estado AS estado, hito_municipio AS municipio, hito_parroquia AS parroquia, hito_nombre AS hito,
       dia_semana, hora_apertura, hora_cierre
  FROM horario_visita;

-- C02 · RF-VA-02: rutas de una categoría dentro de un estado o municipio.
-- Uso: SELECT * FROM vc02_rutas_categoria WHERE categoria = 'histórico' AND estado = 'Mérida';
-- Autor: Carlota
CREATE VIEW vc02_rutas_categoria AS
SELECT c.nombre_categoria AS categoria, r.nombre_estado AS estado, r.nombre_municipio AS municipio,
       r.nombre AS ruta, r.nivel_dificultad, r.duracion_estimada, r.mejor_horario_inicio,
       (SELECT COUNT(*) FROM incluye_hito i
         WHERE i.ruta_estado = r.nombre_estado AND i.ruta_municipio = r.nombre_municipio
           AND i.ruta_nombre = r.nombre) AS hitos,
       (SELECT COUNT(*) FROM incluye_parada p
         WHERE p.ruta_estado = r.nombre_estado AND p.ruta_municipio = r.nombre_municipio
           AND p.ruta_nombre = r.nombre) AS paradas
  FROM ruta r
  JOIN categoriza c
    ON c.ruta_estado = r.nombre_estado AND c.ruta_municipio = r.nombre_municipio AND c.ruta_nombre = r.nombre
 ORDER BY c.nombre_categoria, r.nombre_estado, r.nombre_municipio, r.nombre;

-- Apoyo de C03: distancia de cada servicio a cada hito de cada ruta.
-- Autor: Luis
CREATE VIEW v_servicio_hito_ruta AS
SELECT i.ruta_estado, i.ruta_municipio, i.ruta_nombre, i.hito_nombre, s.rif_comercio, s.nombre AS servicio,
       s.tipologia, c.razon_social, c.latitud, c.longitud, c.hora_apertura, c.hora_cierre,
       fn_distancia_km(c.latitud, c.longitud, h.latitud, h.longitud) AS distancia_km
  FROM incluye_hito i
  JOIN hito h
    ON h.nombre_estado = i.hito_estado AND h.nombre_municipio = i.hito_municipio
   AND h.nombre_parroquia = i.hito_parroquia AND h.nombre = i.hito_nombre
 CROSS JOIN servicio s
  JOIN comercio c ON c.rif = s.rif_comercio;

-- C03 · RF-VA-03: servicios de una tipología a lo largo de una ruta. Muestra el
-- hito de la ruta más cercano al servicio (distancia_km) y la distancia y el
-- tiempo estimado de llegada desde el inicio de la ruta, que es su hito de orden 1.
-- Uso: SELECT * FROM vc03_servicios_recorrido
--       WHERE ruta_nombre = 'Ruta Colonial de Coro' AND tipologia = 'alojamiento' AND distancia_km <= 5;
-- Desde la posición actual (latitud 11.40, longitud -69.67):
--      SELECT servicio, comercio,
--             fn_distancia_km(11.40, -69.67, latitud, longitud) AS distancia_km_desde_posicion,
--             fn_minutos_traslado(fn_distancia_km(11.40, -69.67, latitud, longitud)) AS tiempo_estimado_min_desde_posicion
--        FROM vc03_servicios_recorrido
--       WHERE ruta_nombre = 'Ruta Colonial de Coro' AND tipologia = 'alojamiento'
--       ORDER BY distancia_km_desde_posicion;
-- Autor: Luis
CREATE VIEW vc03_servicios_recorrido AS
SELECT x.ruta_estado, x.ruta_municipio, x.ruta_nombre, x.tipologia, x.servicio, x.rif_comercio,
       x.razon_social AS comercio, x.latitud, x.longitud, x.hora_apertura, x.hora_cierre,
       x.hito_nombre AS hito_mas_cercano, x.distancia_km, i.hito_nombre AS hito_inicio,
       fn_distancia_km(h.latitud, h.longitud, x.latitud, x.longitud) AS distancia_km_desde_inicio,
       fn_minutos_traslado(fn_distancia_km(h.latitud, h.longitud, x.latitud, x.longitud)) AS tiempo_estimado_min_desde_inicio
  FROM v_servicio_hito_ruta x
  LEFT JOIN incluye_hito i
    ON i.ruta_estado = x.ruta_estado AND i.ruta_municipio = x.ruta_municipio AND i.ruta_nombre = x.ruta_nombre
   AND i.orden = 1
  LEFT JOIN hito h
    ON h.nombre_estado = i.hito_estado AND h.nombre_municipio = i.hito_municipio
   AND h.nombre_parroquia = i.hito_parroquia AND h.nombre = i.hito_nombre
 WHERE x.distancia_km <= ALL (SELECT y.distancia_km FROM v_servicio_hito_ruta y
                               WHERE y.ruta_estado = x.ruta_estado AND y.ruta_municipio = x.ruta_municipio
                                 AND y.ruta_nombre = x.ruta_nombre AND y.rif_comercio = x.rif_comercio
                                 AND y.servicio = x.servicio)
 ORDER BY x.ruta_nombre, distancia_km_desde_inicio;

-- C04 · RF-VA-04: calificación y seguridad promedio de cada ruta evaluada.
-- Uso: SELECT * FROM vc04_promedio_ruta WHERE ruta_nombre = 'Ruta Colonial de Coro';
-- Autor: Luis
CREATE VIEW vc04_promedio_ruta AS
SELECT ruta_estado, ruta_municipio, ruta_nombre, COUNT(*) AS evaluaciones,
       AVG(calificacion) AS calificacion_promedio, AVG(indice_seguridad) AS seguridad_promedio
  FROM evaluacion
 WHERE ruta_nombre IS NOT NULL
 GROUP BY ruta_estado, ruta_municipio, ruta_nombre;

-- C04 · RF-VA-04: cada valoración de la ruta junto a los promedios.
-- Uso: SELECT * FROM vc04_valoraciones_ruta WHERE ruta_nombre = 'Ruta Colonial de Coro';
-- Autor: Luis
CREATE VIEW vc04_valoraciones_ruta AS
SELECT e.ruta_estado, e.ruta_municipio, e.ruta_nombre, e.codigo_resena, e.fecha_emision, e.calificacion,
       e.indice_seguridad, e.opinion, e.verificacion_recorrido,
       p.evaluaciones, p.calificacion_promedio, p.seguridad_promedio
  FROM evaluacion e
  JOIN vc04_promedio_ruta p
    ON p.ruta_estado = e.ruta_estado AND p.ruta_municipio = e.ruta_municipio AND p.ruta_nombre = e.ruta_nombre
 ORDER BY e.fecha_emision DESC, e.codigo_resena;

-- C05 · RF-VA-05: realidad aumentada. Una fila por anclaje e hipervínculo, con los
-- datos que necesita la cámara. El origen es una posición libre (latitud, longitud
-- y elevación): la distancia se calcula en la consulta, no en la vista.
-- Uso (origen 10.5061, -66.9146, elevación 900 m, hasta 1000 m de distancia):
--      SELECT id_recurso_3d, hito, hipervinculo,
--             fn_distancia_km(10.5061, -66.9146, latitud, longitud) * 1000 AS distancia_m,
--             900 - altitud_suelo AS diferencia_elevacion_m,
--             fn_distancia_km(10.5061, -66.9146, latitud, longitud) * 1000 <= radio_activacion AS dentro_radio
--        FROM vc05_anclajes
--       WHERE fn_distancia_km(10.5061, -66.9146, latitud, longitud) * 1000 <= 1000
--       ORDER BY distancia_m;
-- Autor: Mauricio
CREATE VIEW vc05_anclajes AS
SELECT a.id_recurso_3d, a.hito_estado AS estado, a.hito_municipio AS municipio, a.hito_parroquia AS parroquia,
       a.hito_nombre AS hito, a.latitud, a.longitud, a.altitud_suelo, a.azimut, a.inclinacion, a.rotacion,
       a.radio_activacion, a.escala, l.hipervinculo
  FROM anclaje a
  LEFT JOIN anclaje_hipervinculo l ON l.id_recurso_3d = a.id_recurso_3d
 ORDER BY a.id_recurso_3d, l.hipervinculo;

-- Apoyo de C06: vías que comparten una parada y una ruta.
-- Autor: Carlota
CREATE VIEW v_via_compartida AS
SELECT t.ruta_estado, t.ruta_municipio, t.ruta_nombre, v.codigo_terminal, v.via_nombre,
       v.estado_habilitacion, v.incidencias_vigentes
  FROM v_parada_via v
  JOIN transcurrido t
    ON t.via_estado = v.via_estado AND t.via_municipio = v.via_municipio AND t.via_nombre = v.via_nombre;

-- C06 · RF-VA-06: todas las paradas de una ruta y la verificación de la vía que
-- comparten con ella (RR-14, RR-15 y RR-44). Está habilitada para transbordo si la
-- parada está activa y esa vía está habilitada y sin incidencias vigentes. Si
-- comparten varias vías sale una fila por vía; si no comparten ninguna, la vía
-- sale NULL y la parada no está habilitada. Una vía compartida con cierre total
-- nunca habilita el transbordo (RR-15).
-- Uso: SELECT * FROM vc06_paradas_ruta WHERE ruta_nombre = 'Ruta Colonial de Coro';
-- Autor: Carlota
CREATE VIEW vc06_paradas_ruta AS
SELECT i.ruta_estado, i.ruta_municipio, i.ruta_nombre, i.orden, p.codigo_terminal, p.nombre AS parada,
       p.nombre_modalidad, p.estado_operativo, p.hora_apertura, p.hora_cierre, p.tarifa_basica,
       p.adecuacion_discapacidad, p.estado_operativo = 'activa' AS parada_activa, w.via_nombre AS via_compartida,
       (w.via_nombre IS NOT NULL AND w.estado_habilitacion = 'habilitada') AS via_habilitada,
       w.incidencias_vigentes,
       (p.estado_operativo = 'activa' AND w.via_nombre IS NOT NULL AND w.estado_habilitacion = 'habilitada'
        AND w.incidencias_vigentes = 0) AS habilitada_transbordo
  FROM incluye_parada i
  JOIN parada p ON p.codigo_terminal = i.codigo_terminal
  LEFT JOIN v_via_compartida w
    ON w.ruta_estado = i.ruta_estado AND w.ruta_municipio = i.ruta_municipio AND w.ruta_nombre = i.ruta_nombre
   AND w.codigo_terminal = i.codigo_terminal
 ORDER BY i.ruta_nombre, i.orden, w.via_nombre;

-- C07 · RF-VA-07: datos de una credencial por su código y si se puede canjear.
-- Uso: SELECT * FROM vc07_credencial WHERE codigo_verificacion = 'CRD-2026-0004';
-- Autor: Luis
CREATE VIEW vc07_credencial AS
SELECT c.codigo_verificacion, c.estado, c.fecha_hora_visita, v.primer_nombre, v.primer_apellido,
       c.hito_nombre, m.razon_social AS comercio, c.nombre_servicio, c.cantidad_beneficiarios, c.monto_abonado,
       mv.razon_social AS validador_comercio, g.num_registro_turistico AS validador_guia,
       fn_validar_credencial(c.codigo_verificacion) AS canjeable
  FROM credencial c
  JOIN visitante v ON v.tipo_documento = c.tipo_doc_visitante AND v.numero_documento = c.num_doc_visitante
  LEFT JOIN comercio m ON m.rif = c.rif_comercio
  LEFT JOIN comercio mv ON mv.id_validador = c.id_validador
  LEFT JOIN guia g ON g.id_validador = c.id_validador;

-- C07 · RF-VA-07: experiencias vigentes hoy en un recorrido.
-- Uso: SELECT * FROM vc07_experiencias_vigentes WHERE ruta_nombre = 'Ruta Colonial de Coro';
-- Autor: Luis
CREATE VIEW vc07_experiencias_vigentes AS
SELECT e.ruta_estado, e.ruta_municipio, e.ruta_nombre, e.titulo, e.descripcion, e.precio_total,
       e.porcentaje_descuento, e.cupo_maximo, e.fecha_activacion, e.fecha_vencimiento, e.codigo_promocional,
       c.razon_social AS comercio
  FROM experiencia e
  JOIN comercio c ON c.rif = e.rif_comercio
 WHERE e.fecha_activacion <= CURRENT_DATE   -- excepción: CURRENT_DATE para comparar con hoy
   AND (e.fecha_vencimiento IS NULL OR e.fecha_vencimiento >= CURRENT_DATE)   -- excepción: CURRENT_DATE para comparar con hoy
 ORDER BY e.fecha_activacion DESC, e.titulo;

-- =============================================================================
-- 2. VISTAS DE LA APLICACIÓN
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 2.1 Territorio y catálogos
-- -----------------------------------------------------------------------------
-- Autor: Mauricio
CREATE VIEW va_territorio AS
SELECT nombre_estado AS estado, nombre_municipio AS municipio, nombre AS parroquia
  FROM parroquia
 ORDER BY nombre_estado, nombre_municipio, nombre;

-- Autor: Mauricio
CREATE VIEW va_categoria AS
SELECT nombre FROM categoria ORDER BY nombre;

-- Autor: Carlota
CREATE VIEW va_modalidad AS
SELECT m.nombre, (SELECT COUNT(*) FROM prefiere p WHERE p.nombre_modalidad = m.nombre) AS rutas
  FROM modalidad m
 ORDER BY m.nombre;

-- Autor: Luis
CREATE VIEW va_idioma AS
SELECT i.nombre,
       (SELECT COUNT(*) FROM visitante v WHERE v.idioma_nativo = i.nombre) AS visitantes,
       (SELECT COUNT(*) FROM domina d WHERE d.nombre_idioma = i.nombre) AS guias
  FROM idioma i
 ORDER BY i.nombre;

-- -----------------------------------------------------------------------------
-- 2.2 Patrimonio (los anclajes de realidad aumentada se leen con vc05_anclajes)
-- -----------------------------------------------------------------------------
-- Autor: Mauricio
CREATE VIEW va_hito_evento AS
SELECT p.hito_estado, p.hito_municipio, p.hito_parroquia, p.hito_nombre, e.nombre, e.fecha_inicio, e.fecha_fin
  FROM programa p
  JOIN evento e ON e.nombre = p.nombre_evento
 ORDER BY e.fecha_inicio;

-- Autor: Carlota
CREATE VIEW va_hito_parada AS
SELECT c.hito_estado, c.hito_municipio, c.hito_parroquia, c.hito_nombre, p.nombre, p.nombre_modalidad,
       fn_distancia_km(h.latitud, h.longitud, p.latitud, p.longitud) * 1000 AS distancia_m
  FROM cercana_a c
  JOIN parada p ON p.codigo_terminal = c.codigo_terminal
  JOIN hito h
    ON h.nombre_estado = c.hito_estado AND h.nombre_municipio = c.hito_municipio
   AND h.nombre_parroquia = c.hito_parroquia AND h.nombre = c.hito_nombre
 ORDER BY distancia_m;

-- -----------------------------------------------------------------------------
-- 2.3 Red de movilidad
-- -----------------------------------------------------------------------------
-- Autor: Carlota
CREATE VIEW va_parada AS
SELECT p.codigo_terminal, p.nombre, p.tarifa_basica, p.adecuacion_discapacidad, p.latitud, p.longitud,
       p.elevacion, p.hora_apertura, p.hora_cierre, p.estado_operativo, p.frecuencia_min, p.aforo_maximo,
       p.techo, p.iluminacion, p.taquilla, p.vigilancia, p.estacionamiento, p.resguardo_bicicletas,
       p.nombre_modalidad, a.via_nombre
  FROM parada p
  LEFT JOIN adyacente_a a ON a.codigo_terminal = p.codigo_terminal
 ORDER BY p.nombre, p.codigo_terminal, a.via_nombre;

-- Autor: Carlota
CREATE VIEW va_via AS
SELECT nombre_estado AS estado, nombre_municipio AS municipio, nombre, tipo_via, condicion_terreno,
       estado_habilitacion
  FROM via
 ORDER BY nombre;

-- Autor: Carlota
CREATE VIEW va_via_modalidad AS
SELECT via_estado, via_municipio, via_nombre, nombre_modalidad
  FROM permite
 ORDER BY nombre_modalidad;

-- Autor: Carlota
CREATE VIEW va_via_tridimensionalidad AS
SELECT via_estado, via_municipio, via_nombre, tridimensionalidad
  FROM via_tridimensionalidad
 ORDER BY tridimensionalidad;

-- -----------------------------------------------------------------------------
-- 2.4 Rutas
-- -----------------------------------------------------------------------------
-- Autor: Carlota
CREATE VIEW va_ruta AS
SELECT r.nombre_estado AS estado, r.nombre_municipio AS municipio, r.nombre, r.duracion_estimada,
       r.mejor_horario_inicio, r.nivel_dificultad, 'Fija' AS tipo,
       (SELECT COUNT(*) FROM realiza_fecha_hora x
         WHERE x.ruta_estado = r.nombre_estado AND x.ruta_municipio = r.nombre_municipio
           AND x.ruta_nombre = r.nombre) AS recorridos
  FROM ruta r
  JOIN fija f
    ON f.ruta_estado = r.nombre_estado AND f.ruta_municipio = r.nombre_municipio AND f.ruta_nombre = r.nombre
UNION ALL
SELECT r.nombre_estado, r.nombre_municipio, r.nombre, r.duracion_estimada,
       r.mejor_horario_inicio, r.nivel_dificultad, 'Dinámica',
       (SELECT COUNT(*) FROM realiza_fecha_hora x
         WHERE x.ruta_estado = r.nombre_estado AND x.ruta_municipio = r.nombre_municipio
           AND x.ruta_nombre = r.nombre)
  FROM ruta r
  JOIN dinamica d
    ON d.ruta_estado = r.nombre_estado AND d.ruta_municipio = r.nombre_municipio AND d.ruta_nombre = r.nombre
 ORDER BY 3, 1;

-- Autor: Carlota
CREATE VIEW va_ruta_hito AS
SELECT ruta_estado, ruta_municipio, ruta_nombre, orden, hito_estado, hito_municipio, hito_parroquia, hito_nombre
  FROM incluye_hito
 ORDER BY ruta_estado, ruta_municipio, ruta_nombre, orden;

-- Autor: Carlota
CREATE VIEW va_ruta_parada AS
SELECT ruta_estado, ruta_municipio, ruta_nombre, orden, codigo_terminal
  FROM incluye_parada
 ORDER BY ruta_estado, ruta_municipio, ruta_nombre, orden;

-- Autor: Carlota
CREATE VIEW va_ruta_via AS
SELECT ruta_estado, ruta_municipio, ruta_nombre, via_estado, via_municipio, via_nombre
  FROM transcurrido
 ORDER BY via_nombre;

-- Autor: Carlota
CREATE VIEW va_ruta_modalidad AS
SELECT ruta_estado, ruta_municipio, ruta_nombre, nombre_modalidad
  FROM prefiere
 ORDER BY nombre_modalidad;

-- Rutas dinámicas con su autor y su secuencia (RR-21): una fila por hito o parada,
-- en orden. El servidor la filtra con el documento del visitante en sesión.
-- Autor: Carlota
CREATE VIEW va_mis_rutas AS
SELECT d.tipo_doc_autor, d.num_doc_autor, r.nombre_estado AS estado, r.nombre_municipio AS municipio, r.nombre,
       r.nivel_dificultad, r.duracion_estimada, i.orden, 'Hito' AS tipo_elemento, i.hito_nombre AS elemento,
       NULL AS codigo_terminal
  FROM dinamica d
  JOIN ruta r
    ON r.nombre_estado = d.ruta_estado AND r.nombre_municipio = d.ruta_municipio AND r.nombre = d.ruta_nombre
  JOIN incluye_hito i
    ON i.ruta_estado = d.ruta_estado AND i.ruta_municipio = d.ruta_municipio AND i.ruta_nombre = d.ruta_nombre
UNION ALL
SELECT d.tipo_doc_autor, d.num_doc_autor, r.nombre_estado, r.nombre_municipio, r.nombre,
       r.nivel_dificultad, r.duracion_estimada, i.orden, 'Parada', p.nombre, p.codigo_terminal
  FROM dinamica d
  JOIN ruta r
    ON r.nombre_estado = d.ruta_estado AND r.nombre_municipio = d.ruta_municipio AND r.nombre = d.ruta_nombre
  JOIN incluye_parada i
    ON i.ruta_estado = d.ruta_estado AND i.ruta_municipio = d.ruta_municipio AND i.ruta_nombre = d.ruta_nombre
  JOIN parada p ON p.codigo_terminal = i.codigo_terminal
 ORDER BY 3, 4, 5, 8;

-- Autor: Carlota
CREATE VIEW va_ruta_guia AS
SELECT ruta_estado, ruta_municipio, ruta_nombre, guia_registro, guia_licencia
  FROM adscrito_a
 ORDER BY guia_registro;

-- -----------------------------------------------------------------------------
-- 2.5 Actores
-- -----------------------------------------------------------------------------
-- Autor: Luis
CREATE VIEW va_guia AS
SELECT num_registro_turistico, codigo_licencia, acreditacion, anios_trayectoria, tarifa_horaria,
       zona_asignada, id_validador
  FROM guia
 ORDER BY num_registro_turistico;

-- Autor: Luis
CREATE VIEW va_guia_idioma AS
SELECT guia_registro, guia_licencia, nombre_idioma
  FROM domina
 ORDER BY nombre_idioma;

-- Autor: Luis
CREATE VIEW va_guia_especialidad AS
SELECT guia_registro, guia_licencia, especialidad
  FROM guia_especialidad
 ORDER BY especialidad;

-- Autor: Luis
CREATE VIEW va_comercio AS
SELECT rif, razon_social, categoria_comercial, latitud, longitud, hora_apertura, hora_cierre, id_validador
  FROM comercio
 ORDER BY razon_social;

-- Cuenta que inició sesión: clave del actor, nombre para mostrar e
-- identificadores de generador y validador. El servidor la filtra siempre por
-- la cuenta de la sesión.
-- Autor: Luis
CREATE VIEW va_sesion AS
SELECT 'guia' AS rol, num_registro_turistico || ' ' || codigo_licencia AS identificador, num_registro_turistico AS clave1,
       codigo_licencia AS clave2, num_registro_turistico AS etiqueta, codigo_licencia AS etiqueta2,
       id_generador, id_validador
  FROM guia
UNION ALL
SELECT 'visitante', tipo_documento || ' ' || numero_documento, tipo_documento, numero_documento, primer_nombre, primer_apellido,
       id_generador, NULL
  FROM visitante
UNION ALL
SELECT 'comercio', rif, rif, NULL, razon_social, NULL, NULL, id_validador
  FROM comercio
UNION ALL
SELECT 'ente', rif_institucional, rif_institucional, NULL, denominacion_oficial, NULL, id_generador, NULL
  FROM institucion;

-- Autor: Luis
CREATE VIEW va_perfil_visitante AS
SELECT tipo_documento, numero_documento, primer_nombre, segundo_nombre, primer_apellido, segundo_apellido,
       pais_origen, telefono_emergencia, grupo_sanguineo, idioma_nativo
  FROM visitante;

-- Autor: Luis
CREATE VIEW va_perfil_accesibilidad AS
SELECT tipo_documento, numero_documento, accesibilidad
  FROM visitante_accesibilidad
 ORDER BY accesibilidad;

-- Autor: Luis
CREATE VIEW va_perfil_comercio AS
SELECT rif, razon_social, categoria_comercial, aforo, permiso_sanitario, latitud, longitud, elevacion,
       hora_apertura, hora_cierre, cuenta_bancaria
  FROM comercio;

-- Autor: Luis
CREATE VIEW va_perfil_institucion AS
SELECT rif_institucional, denominacion_oficial, nivel_territorial, enlace_primer_nombre, enlace_segundo_nombre,
       enlace_primer_apellido, enlace_segundo_apellido, decreto_adscripcion
  FROM institucion;

-- Historial del visitante: recorridos de rutas (R) y pasos por hitos (H).
-- Autor: Carlota
CREATE VIEW va_historial AS
SELECT tipo_doc_visitante, num_doc_visitante, 'R' AS tipo, ruta_estado AS estado, ruta_municipio AS municipio,
       NULL AS parroquia, ruta_nombre AS nombre, fecha_hora
  FROM realiza_fecha_hora
UNION ALL
SELECT tipo_doc_visitante, num_doc_visitante, 'H', hito_estado, hito_municipio, hito_parroquia, hito_nombre,
       fecha_hora
  FROM registra_fecha_hora
 ORDER BY 8 DESC;

-- -----------------------------------------------------------------------------
-- 2.6 Oferta y acceso
-- -----------------------------------------------------------------------------
-- Autor: Luis
CREATE VIEW va_servicio AS
SELECT s.rif_comercio, c.razon_social, s.nombre, s.tipologia,
       (SELECT COUNT(*) FROM credencial x
         WHERE x.rif_comercio = s.rif_comercio AND x.nombre_servicio = s.nombre) AS credenciales,
       (SELECT COUNT(*) FROM credencial x
         WHERE x.rif_comercio = s.rif_comercio AND x.nombre_servicio = s.nombre
           AND x.estado = 'canjeado') AS canjeadas,
       (SELECT COUNT(*) FROM credencial x
         WHERE x.rif_comercio = s.rif_comercio AND x.nombre_servicio = s.nombre
           AND x.estado = 'emitido') AS emitidas
  FROM servicio s
  JOIN comercio c ON c.rif = s.rif_comercio
 ORDER BY c.razon_social, s.nombre;

-- Autor: Luis
CREATE VIEW va_experiencia AS
SELECT e.titulo, e.fecha_activacion, e.fecha_vencimiento, e.descripcion, e.precio_total, e.cupo_maximo,
       e.porcentaje_descuento, e.codigo_promocional, e.rif_comercio, c.razon_social, e.guia_registro,
       e.guia_licencia, e.ruta_estado, e.ruta_municipio, e.ruta_nombre
  FROM experiencia e
  JOIN comercio c ON c.rif = e.rif_comercio
 ORDER BY e.fecha_activacion DESC, e.titulo;

-- Autor: Luis
CREATE VIEW va_experiencia_hito AS
SELECT exp_titulo, exp_fecha_activacion, hito_estado, hito_municipio, hito_parroquia, hito_nombre
  FROM incluye
 ORDER BY hito_nombre;

-- Autor: Luis
CREATE VIEW va_experiencia_servicio AS
SELECT exp_titulo, exp_fecha_activacion, rif_comercio, nombre_servicio
  FROM integra
 ORDER BY nombre_servicio;

-- Autor: Luis
CREATE VIEW va_credencial AS
SELECT c.codigo_verificacion, c.fecha_hora_visita, c.monto_abonado, c.cantidad_beneficiarios, c.estado,
       c.fecha_hora_canje, c.tipo_doc_visitante, c.num_doc_visitante, v.primer_nombre, v.primer_apellido,
       c.hito_nombre, c.rif_comercio, m.razon_social AS comercio, c.nombre_servicio, c.id_validador,
       mv.razon_social AS validador_comercio, g.num_registro_turistico AS validador_guia
  FROM credencial c
  JOIN visitante v ON v.tipo_documento = c.tipo_doc_visitante AND v.numero_documento = c.num_doc_visitante
  LEFT JOIN comercio m ON m.rif = c.rif_comercio
  LEFT JOIN comercio mv ON mv.id_validador = c.id_validador
  LEFT JOIN guia g ON g.id_validador = c.id_validador
 ORDER BY c.fecha_hora_visita DESC;

-- -----------------------------------------------------------------------------
-- 2.7 Incidencias y evaluaciones
-- -----------------------------------------------------------------------------
-- No muestra el documento del visitante que reporta. estado_mostrado dice «vencida»
-- si la incidencia sigue activa y pasó su fecha límite: la prórroga o, si no hay,
-- la fecha estimada (RR-44).
-- Autor: Mauricio
CREATE VIEW va_incidencia AS
SELECT i.numero_reporte, i.fecha_hora_deteccion, i.fecha_estimada_resolucion, i.fecha_prorroga, i.justificacion,
       i.narrativa, i.estado,
       CASE WHEN i.estado = 'activo' AND i.fecha_prorroga < CURRENT_DATE THEN 'vencida'   -- excepción: CURRENT_DATE para comparar con hoy
            WHEN i.estado = 'activo' AND i.fecha_prorroga IS NULL
             AND i.fecha_estimada_resolucion < CURRENT_DATE THEN 'vencida'   -- excepción: CURRENT_DATE para comparar con hoy
            ELSE i.estado END AS estado_mostrado,
       i.severidad, i.hito_estado, i.hito_municipio, i.hito_parroquia, i.hito_nombre,
       i.via_estado, i.via_municipio, i.via_nombre,
       g.num_registro_turistico AS reporta_guia, n.denominacion_oficial AS reporta_institucion,
       iv.denominacion_oficial AS verifica, ic.denominacion_oficial AS cierra
  FROM incidencia i
  LEFT JOIN guia g ON g.id_generador = i.id_generador
  LEFT JOIN institucion n ON n.id_generador = i.id_generador
  LEFT JOIN institucion iv ON iv.rif_institucional = i.rif_verifica
  LEFT JOIN institucion ic ON ic.rif_institucional = i.rif_cierra
 ORDER BY i.numero_reporte DESC;

-- Autor: Luis
CREATE VIEW va_evaluacion AS
SELECT e.codigo_resena, e.calificacion, e.indice_seguridad, e.fecha_emision, e.opinion, e.verificacion_recorrido,
       e.ruta_estado, e.ruta_municipio, e.ruta_nombre,
       e.hito_estado, e.hito_municipio, e.hito_parroquia, e.hito_nombre,
       v.primer_nombre, v.pais_origen
  FROM evaluacion e
  JOIN visitante v ON v.tipo_documento = e.tipo_doc_visitante AND v.numero_documento = e.num_doc_visitante
 ORDER BY e.fecha_emision DESC, e.codigo_resena DESC;
