// Une los scripts 01 a 09 de ../sql en rutasvenezuela_completo.sql (para pgAdmin).
// Uso: npm run sql:unir     Autor: Luis
import { readFileSync, readdirSync, writeFileSync } from "node:fs";

const dir = new URL("../../sql/", import.meta.url);
const partes = readdirSync(dir).filter((f) => /^0[1-9]_.*\.sql$/.test(f)).sort();
const linea = "-- " + "=".repeat(77);

const encabezado = `${linea}
--  RutasVenezuela · Sistemas de Bases de Datos (INFO-02012) · NRC 16375 · Grupo 4
--  rutasvenezuela_completo.sql · Todo el proyecto en un solo archivo (01 a 09).
--  Cómo ejecutarlo en pgAdmin:
--    1. Crear la base de datos rutas_venezuela (Databases > Create > Database).
--    2. Con esa base seleccionada, abrir Tools > Query Tool.
--    3. Abrir este archivo (Open File) y presionar F5.
--  No se edita a mano: se cambia el script de origen y se ejecuta npm run sql:unir.
${linea}
`;

const cuerpo = partes.map((f) => {
  const sql = readFileSync(new URL(f, dir), "utf8").replace(/\r\n/g, "\n").trim();
  if (/^\\/m.test(sql)) throw new Error(`${f} tiene órdenes de psql (\\); pgAdmin no las ejecuta.`);
  return `\n-- >>>>> ${f}\n\n${sql}\n`;
});

writeFileSync(new URL("rutasvenezuela_completo.sql", dir), encabezado + cuerpo.join(""));
console.log(`rutasvenezuela_completo.sql: ${partes.length} archivos unidos.`);
