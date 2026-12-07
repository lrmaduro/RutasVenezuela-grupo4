# Pruebas complementarias

Fecha: 6 y 7 de diciembre de 2026. Versión probada: rama `Mauricio` con los cambios locales aún sin commit.

- **BD:** cada prueba se ejecutó en la base de `web/.env` (siempre con `ROLLBACK`) y en una copia con el código actual. Solo cambió un resultado: la ruta con un solo hito da RR-22 en la copia y un error de NOT NULL en la base local, que tiene una versión anterior de `05_integridad.sql`.
- **UI:** se probó en copias de la app con su propia base, porque guardar desde la pantalla cambia los datos.
- **Sin pantalla:** la app no ofrece esa alta o edición, así que solo se probó la base. No cuenta como fallo del caso; ver el punto 2 de la lista de fallos.
- Un caso cuenta como fallido si falla en la BD o en la UI.

## Resultados

| # | Caso | BD | UI | Evidencia o mensaje obtenido | Hallazgo |
|---|---|---|---|---|---|
| 1 | Latitud y longitud fuera de rango (RR-05) | pasa | falla | `dom_hito_latitud`, `dom_hito_longitud` y sus equivalentes en parada, comercio y anclaje. Los límites exactos ±90 y ±180 se aceptan | En Realidad aumentada, el origen de la búsqueda acepta latitud 95 sin aviso y calcula 9.283,94 km |
| 2 | Estado operativo del hito (RR-03) | pasa | sin pantalla | `dom_hito_estado_operativo`; los 4 valores válidos se aceptan | — |
| 3 | Franja de visita (RR-04) | pasa | sin pantalla | `exp_horario_visita_r_04` con apertura igual o mayor que el cierre; `dom_horario_visita_dia_semana` con día inválido | — |
| 4 | Hito de libre acceso y hito con horario | pasa | pasa | Plaza Bolívar de Caracas: «Libre acceso». Catedral de Caracas: «lunes 07:00–18:00 · …» | — |
| 5 | Hito sin categoría (RR-07) | falla | sin pantalla | Quitar la última categoría: «RR-07: el hito Plaza Altamira debe conservar al menos una categoría». `sp_registrar_hito` sin categoría: se rechaza por NOT NULL | Un INSERT directo del hito sin categoría se acepta |
| 6 | Evento: fechas (RR-06) e hito programado (RR-08) | falla | sin pantalla | RR-06: `exp_evento_r_06`. Quitar el único hito: «RR-08: el evento Feria de la Chinita debe programarse en al menos un hito». `sp_registrar_evento` sin hito: NOT NULL | RR-06 se cumple. Un INSERT directo del evento sin hito se acepta |
| 7 | Anclaje con todos sus parámetros | pasa | pasa (lectura) | La vista `vc05_anclajes` devuelve los mismos valores guardados; la ficha de RA-CCS-PLZ-001 coincide con la base | No hay pantalla para crear anclajes |
| 8 | Hipervínculos de un anclaje | pasa | pasa | 2 enlaces en `vc05_anclajes`; en la ficha son enlaces reales que abren en otra pestaña | — |
| 9 | Vía: estado (RR-10) y modalidad (RR-12) | falla | pasa | RR-10: `dom_via_estado_habilitacion`. Quitar la última: «RR-12: la vía Línea 1 del Metro de Caracas debe permitir al menos una modalidad» | RR-10 se cumple. Un INSERT directo de la vía sin modalidad se acepta. En la UI el mensaje es poco claro: «Falta el dato: nombre modalidad.» |
| 10 | Vía con tridimensionalidad | pasa | pasa | Escalinata, puente y desnivel guardados; la ficha muestra «Puente» y «Túnel» después de guardar | La base acepta cualquier texto como tridimensionalidad |
| 11 | Parada: horario y estado (RR-11) | pasa | sin pantalla | `exp_parada_r_11` y `dom_parada_estado_operativo`; los 3 estados válidos se aceptan | — |
| 12 | Cerrar la única vía de una parada activa | pasa | falla | Hoy se rechaza y la parada no cambia: «RR-14: cerrar la vía Av. Los Médanos deja una parada activa sin vía habilitada» | Antes de guardar, la pantalla avisa que «las paradas que usan esta vía dejan de estar habilitadas», pero el cierre se rechaza |
| 13 | Parada con todos sus atributos | pasa | pasa (lectura) | MTR-CCS-01: «Bs. 15,00», 4 min, aforo 400, techo, iluminación, taquilla y vigilancia, igual que en la base | No hay pantalla para crear paradas |
| 14 | Ruta: dificultad (RR-16), hitos (RR-18) y vías (RR-19) | falla | pasa | RR-16: `dom_ruta_nivel_dificultad`. Quitar el último hito o la última vía: RR-18 y RR-19. UI: «Elige al menos dos hitos para la ruta.» | RR-16 se cumple. Un INSERT directo de una ruta con su tipo, pero sin hitos ni vías, se acepta. «extrema» se rechaza por longitud (VARCHAR(5)), no por RR-16 |
| 15 | Ruta dinámica sin preferencia (RR-20) y «mis rutas» | falla | falla | Quitar la única preferencia: RR-20. UI: «Elige al menos una preferencia de transporte.» La ruta creada guarda el orden elegido | Un INSERT directo de una ruta dinámica sin preferencia se acepta. No existe «mis rutas»: la ruta solo aparece en la lista para registrar un recorrido |
| 16 | Guías y categorías de una ruta [ACUERDO] | pasa | pasa | «RNT-2630 · LG-9030» en la Ruta Histórica de Ciudad Bolívar; «Aventura, Histórico, Naturaleza» en Mérida Colonial y Teleférico | Comportamiento actual: `sp_crear_ruta_fija` la pueden ejecutar la institución y la cuenta de la aplicación, pero no hay pantalla para hacerlo |
| 17 | Consulta 3: tiempo de llegada | pasa | pasa | Desde 11,40, -69,67 hasta «Menú larense»: 152,88 km y 5 h 06 min; el cálculo a mano da 305,76 min | Usa el supuesto del equipo: 30 km/h en línea recta |
| 18 | Consulta 6: vía cerrada o con incidencia | falla | falla | Incidencia: BUS-MCB-02 por Av. 5 de Julio sale «No habilitada · 1 incidencia vigente». Vía cerrada: «RR-15: la vía Calle Carabobo es la vía compartida de una parada de transbordo; no se puede cerrar» | Con incidencia funciona. Con vía cerrada no se puede llegar al caso, ni con la parada fuera de servicio. La consulta está bien: con el trigger apagado marca la parada como no disponible |
| 19 | Consulta 7: experiencias vigentes | pasa | pasa | Salen la que activa hoy y la que vence hoy; no salen la vencida ayer ni la que activa mañana. Se ven «-10%» y «2026-12-06 al 2026-12-31» | — |
| 20 | Hito ajeno a la ruta (RR-33) y código promocional | pasa | pasa | «RR-33: el hito Teatro Baralt no forma parte de la ruta de la experiencia…». Con código: «PROMO10»; sin código: «—» | — |
| 21 | Emitir credencial de hito | pasa | pasa | CRD-2026-0026, «Emitido», Bs. 1.500,00; aparece en las credenciales del visitante | — |
| 22 | Credencial cancelada, sin beneficiarios, estado inválido o sin datos (RR-34) | pasa | pasa | «La credencial CRD-2026-0026 no se puede canjear: está cancelado»; «La credencial necesita al menos un beneficiario.»; NOT NULL en visitante y validador | — |
| 23 | Severidad y estado de la incidencia (RR-40) | pasa | pasa | `dom_incidencia_severidad` y `dom_incidencia_estado`; la pantalla solo ofrece los 3 valores | — |
| 24 | Resolución anterior a la detección (RR-41) | pasa | falla | `exp_incidencia_r_41` | La UI muestra un mensaje que no corresponde: «La prórroga necesita una justificación y una fecha posterior a la estimada.» |
| 25 | Incidencia activa vencida sin prórroga (RR-44) [ACUERDO] | pasa | falla | Crearla o activarla vencida: «RR-44: la incidencia… no puede estar activa: pasó su fecha de resolución sin prórroga vigente» | Comportamiento actual: si vence con el tiempo, sigue «activo» en la tabla y deja de contar como vigente. La UI la suma en «Vencidas sin prórroga», pero su fila dice «Activo» |
| 26 | Incidencia de una institución [ACUERDO] y tramo de vía (RR-52) | pasa | falla | Tramo con inicio distinto del fin: se guarda. Inicio igual al fin: `exp_incidencia_r_52` | Comportamiento actual: la de una institución entra directo como «activo», verificada por ella misma. Con inicio igual al fin, la UI dice «Indica el inicio y el fin del tramo de vía afectado.» aunque ambos estén llenos |
| 27 | Evaluación: fechas (RR-47, RR-48), ruta o hito (RR-45) y visitante | pasa | pasa | «RR-47: el visitante no ha realizado la ruta…», «RR-48: …», `exp_evaluacion_r_45`, NOT NULL. El visitante sale de la sesión | El historial acepta un recorrido con fecha futura y responde «Ya puedes reseñarlo», pero la reseña se rechaza |
| 28 | Registro de actores (RR-25, RR-26, RR-27, RR-51) | falla | pasa | Cédula y pasaporte se registran y el perfil muestra los mismos datos. Repetido: «Ya existe una cuenta con ese documento.» RR-25 y RR-26: `ak_comercio_razon_social` y `ak_institucion_denominacion`. Mismo registro turístico con otra licencia: se acepta | Un INSERT directo de un guía sin idioma se acepta; `sp_registrar_guia` lo rechaza por NOT NULL, no con RR-27. La UI solo registra visitantes |
| 29 | Reportes vacíos y con textos especiales | pasa | pasa | «Sin resultados para esta búsqueda…» y totales en 0 en los 3 reportes. Nombre de 102 caracteres con ñ, tilde y emoji completo; los nulos salen como «—» | Los nombres largos quedan en una columna estrecha, en muchas líneas |
| 30 | Fechas, listas y scripts | pasa | pasa | Fechas iguales en pantalla y base con el navegador en Caracas, Tokio y Los Ángeles. Las listas se actualizan sin recargar. `10_pruebas.sql`: 118 de 118. Carga en base vacía: sin errores | `00_ejecutar_todo.sql` ya no existe: se cargaron 01 a 09 con `npm run db:setup`. La fecha de la reseña y la del canje son las del servidor |

## Fallos, por prioridad

1. **Reglas de «al menos uno» que un INSERT directo se salta** (RR-07, RR-08, RR-12, RR-18, RR-19, RR-20, RR-27; casos 5, 6, 9, 14, 15 y 28). Los procedimientos impiden crear el registro incompleto y los triggers impiden borrar el último, pero la tabla acepta el registro solo. Arreglo: triggers diferidos, como los que ya tienen RR-13 y RR-17, y mensajes con su RR en los procedimientos cuando falta el dato.
2. **Altas y ediciones sin pantalla** (RF-CRUD del documento maestro). Faltan hitos y sus horarios, eventos, anclajes, paradas y rutas fijas; modificar y eliminar rutas dinámicas y experiencias; y el registro de guías, comercios e instituciones. El enunciado pide el CRUD en la aplicación.
3. **No se puede cerrar una vía que comparten una parada y una ruta** (RR-15, pantalla Red de vías; casos 12 y 18). RF-CRUD-15 pide poder cerrarla para que deje de ofrecerse como transbordo. Hay que decidir: permitir el cierre y marcar la parada como no disponible, o mantener el rechazo y corregir el aviso de la pantalla.
4. **No existe «mis rutas»** (pantalla Diseñar ruta, RF-CRUD-20; caso 15). El visitante no puede ver el orden de la ruta que guardó.
5. **Una incidencia vencida se ve como «Activo»** (RR-44, pantalla Verificación; caso 25). Arreglo: mostrar «Vencida» en la fila y en la ficha.
6. **Dos mensajes que no corresponden al error** (RR-41 y RR-52, pantalla Reportar incidencia; casos 24 y 26). Arreglo en `web/errores.js`: «La fecha estimada no puede ser anterior a la detección» y «El inicio y el fin del tramo no pueden ser el mismo punto».
7. **La latitud del origen no se valida** (pantalla Realidad aumentada; caso 1). Solo afecta a la búsqueda: no se guarda.

Detalles menores, que no cuentan como fallo:

- Los mensajes de los triggers muestran al usuario el código «RR-xx:».
- El historial acepta fechas futuras (caso 27).
- La cuenta de base `u_visitante` puede registrar una reseña con el documento de otro visitante. La app no lo permite, porque toma el documento de la sesión.

## Resumen

Pasan 18 casos (2, 3, 4, 7, 8, 10, 11, 13, 16, 17, 19, 20, 21, 22, 23, 27, 29 y 30); fallan 12 (1, 5, 6, 9, 12, 14, 15, 18, 24, 25, 26 y 28); [ACUERDO]: la ruta fija la registra la institución, sin pantalla (16); la incidencia vencida sin prórroga sigue «activo» pero no vigente (25); la incidencia de una institución entra como «activo» (26).
