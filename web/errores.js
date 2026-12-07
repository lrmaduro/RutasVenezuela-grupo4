// RutasVenezuela · Traduce los errores de PostgreSQL a mensajes para el usuario.
// Los mensajes RAISE EXCEPTION de la base (código P0001) ya están en español.
// Autor: Mauricio

// Nombre repetido (PRIMARY KEY o UNIQUE), según la tabla.
const REPETIDO = {
  estado: "Ya existe un estado con ese nombre.",
  municipio: "Ya existe un municipio con ese nombre en ese estado.",
  parroquia: "Ya existe una parroquia con ese nombre en ese municipio.",
  hito: "Ya existe un hito con ese nombre en esa parroquia.",
  via: "Ya existe una vía con ese nombre en ese municipio.",
  modalidad: "Esa modalidad ya está en el catálogo.",
  idioma: "Ese idioma ya está en el catálogo.",
  ruta: "Ya existe una ruta con ese nombre en ese municipio.",
  incluye_hito: "Un mismo hito no puede estar dos veces en la ruta.",
  servicio: "Tu comercio ya tiene un servicio con ese nombre.",
  experiencia: "Ya existe una experiencia con ese título y esa fecha de activación.",
  visitante: "Ya existe una cuenta con ese documento.",
  comercio: "Ya existe un comercio con esa razón social.",
  institucion: "Ya existe una institución con esa denominación oficial.",
  realiza_fecha_hora: "Ya registraste esa ruta en esa fecha y hora.",
  registra_fecha_hora: "Ya registraste ese hito en esa fecha y hora.",
};

// Qué impide borrar un registro, según la tabla que lo usa.
const EN_USO = {
  hito: "hitos", via: "vías", ruta: "rutas", parada: "paradas", adyacente_a: "paradas", transcurrido: "rutas",
  permite: "vías", prefiere: "rutas", domina: "guías", visitante: "visitantes", incidencia: "incidencias",
  credencial: "credenciales", integra: "experiencias", evaluacion: "reseñas",
};

// CHECK de las tablas. Los de latitud y longitud se reconocen por el final del nombre.
const NO_PERMITIDO = {
  dom_visitante_tipo_documento: "El tipo de documento es cédula de identidad o pasaporte.",
  dom_visitante_grupo_sanguineo: "El grupo sanguíneo no es válido.",
  dom_guia_anios_trayectoria: "Los años de trayectoria no pueden ser negativos.",
  dom_guia_tarifa_horaria: "La tarifa por hora no puede ser negativa.",
  dom_comercio_aforo: "El aforo no puede ser negativo.",
  dom_via_estado_habilitacion: "El estado de la vía es habilitada o cierre total por mantenimiento.",
  dom_ruta_nivel_dificultad: "La dificultad es baja, media o alta.",
  dom_ruta_duracion_estimada: "La duración de la ruta debe ser mayor que cero.",
  dom_experiencia_cupo_maximo: "El cupo máximo debe ser al menos 1.",
  dom_experiencia_porcentaje_descuento: "El descuento debe estar entre 0 y 100.",
  dom_experiencia_precio_total: "El precio no puede ser negativo.",
  dom_credencial_cantidad_beneficiarios: "La credencial necesita al menos un beneficiario.",
  dom_credencial_monto_abonado: "El monto abonado no puede ser negativo.",
  dom_incidencia_severidad: "La severidad es bajo, medio o crítico.",
  dom_evaluacion_calificacion: "La calificación debe estar entre 1 y 5.",
  dom_evaluacion_indice_seguridad: "El índice de seguridad debe estar entre 1 y 5.",
  exp_experiencia_r_30: "La fecha de vencimiento debe ser posterior a la de activación.",
  exp_credencial_r_36: "La credencial solo se canjea el día de su visita.",
  exp_credencial_r_38: "La credencial es para un hito o para un servicio, uno de los dos.",
  exp_incidencia_r_39: "La incidencia afecta a un hito o a una vía, uno de los dos.",
  exp_incidencia_r_41: "La prórroga necesita una justificación y una fecha posterior a la estimada.",
  exp_incidencia_r_43: "Solo una institución puede cerrar la incidencia.",
  exp_incidencia_r_52: "El tramo necesita un inicio y un fin, con latitud entre -90 y 90 y longitud entre -180 y 180.",
  exp_evaluacion_r_45: "La reseña es de una ruta o de un hito, uno de los dos.",
};

// proc es el procedimiento que falló: al borrar, una clave foránea significa «está en uso».
export function traducir(err, proc = "") {
  const { code, table, column, constraint = "", message } = err;
  if (code === "P0001") return message;
  if (code === "23505") return REPETIDO[table] ?? "Ya existe un registro con esos datos.";
  if (code === "23503" || code === "23001")
    return /eliminar|quitar/.test(proc)
      ? `No se puede eliminar: tiene ${EN_USO[table] ?? "registros"} que dependen de él.`
      : "Uno de los datos elegidos no existe.";
  if (code === "23514") {
    if (constraint.endsWith("_latitud")) return "La latitud debe estar entre -90 y 90.";
    if (constraint.endsWith("_longitud")) return "La longitud debe estar entre -180 y 180.";
    return NO_PERMITIDO[constraint] ?? "Uno de los valores no está permitido.";
  }
  if (code === "23502") return `Falta el dato: ${String(column).replaceAll("_", " ")}.`;
  if (code === "22001") return `Un texto es demasiado largo: admite ${/\((\d+)\)/.exec(message)?.[1] ?? "menos"} caracteres.`;
  if (code === "22003") return "Un número es demasiado grande.";
  if (["22P02", "22007", "22008"].includes(code)) return "Un número o una fecha no están bien escritos.";
  if (code === "42501") return "Tu cuenta no tiene permiso para hacer esto.";
  return "La base de datos no pudo completar la operación.";
}
