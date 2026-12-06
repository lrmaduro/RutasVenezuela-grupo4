# RutasVenezuela · Grupo 4

Plataforma de rutas turísticas y culturales de Venezuela. Proyecto de Sistemas de Bases de Datos (INFO-02012), UCAB, NRC 16375.
Integrantes: Mauricio Añez, Luis Maduro y Carlota Redondo.

Base de datos transaccional en PostgreSQL y aplicación web conectada a ella.

## Dónde queda cada cosa

```
docs/                          Documentos de las entregas
  entrega1/                    Documento maestro e impresos 1 y 2 de la Entrega 1
  entrega2/                    Guía del script SQL y reparto de tareas
sql/
  sql_archivos_completos/      VERSIÓN VIGENTE del SQL (se ejecuta esta)
  00_ejecutar_todo.sql         Ejecuta en orden los archivos de sql_archivos_completos (psql)
  rutasvenezuela_create.sql    Create original hecho a partir de las correcciones del ER
  (resto de sql/)              Versiones anteriores por integrante, solo de referencia
web/                           Aplicación web
```

## Qué hace cada archivo

### sql/sql_archivos_completos (vigente)

| Archivo | Qué hace |
|---|---|
| `01_drop.sql` | Borra vistas, funciones, procedimientos y las 48 tablas para poder volver a ejecutar todo. |
| `02_create.sql` | Crea las 48 tablas con sus claves primarias, alternas, foráneas y restricciones de dominio. |
| `03_alter.sql` | Agrega valores por defecto y las restricciones explícitas de tabla (`exp_<tabla>_r_<n>`). |
| `04_indices.sql` | Índices para acelerar las búsquedas de la aplicación. |
| `05_integridad.sql` | Triggers, funciones y procedimientos que aplican las restricciones RR que no caben en un CHECK. |
| `06_insert.sql` | Datos de prueba de todos los módulos. |
| `07_consultas.sql` | Consultas de valor agregado C01–C07. |
| `08_reportes.sql` | Reportes REP-01 a REP-07 (vistas y funciones). |
| `09_seguridad.sql` | Roles, usuarios y privilegios por actor, y vistas públicas sin datos sensibles. |
| `10_pruebas.sql` | Pruebas: casos que deben aceptarse y casos que deben rechazarse por cada restricción. |

### sql (raíz, referencia)

| Archivo | Qué es |
|---|---|
| `rutasvenezuela_create.sql` | Create completo basado en el modelo relacional corregido; `02_create.sql` + `03_alter.sql` salen de él. |
| `01_create.sql`, `02_integridad_*`, `03_insert_*`, `04_consultas_*`, `05_reportes_*`, `06_seguridad.sql`, `07_pruebas_*` | Partes de cada integrante antes de unificarlas. |
| `rutasvenezuela_carlotaredondo.sql`, `rv*_crb.sql` | Versión de Carlota de create, inserts, integridad, consultas, reportes y pruebas. |

### web

| Archivo | Qué hace |
|---|---|
| `public/app.html` | Interfaz completa (pantallas, tablas con búsqueda, orden y paginado). |
| `src/app/api/datos/route.ts` | Devuelve al navegador los datos que muestra cada pantalla. |
| `src/app/api/accion/route.ts` | Recibe las acciones de escritura (registrar, editar, canjear, etc.). |
| `src/app/api/health/route.ts` | Comprueba que la base responde. |
| `src/lib/db.ts` | Conexión a PostgreSQL (lee `DATABASE_URL`). |
| `src/lib/datos.ts` | Consultas de lectura de la aplicación. |
| `src/lib/acciones.ts` | Escrituras: SQL parametrizado y llamadas a los procedimientos `sp_*`. |
| `src/lib/actor.ts` | Inicio de sesión y datos del usuario que entra. |
| `scripts/db-setup.mjs` | Crea la base y carga el SQL. |
| `scripts/db-check.mjs` | Prueba la conexión con la base. |
| `.env.example` | Plantilla de la variable de conexión. |

## Cómo ejecutarlo (Windows y Mac)

Requisitos: PostgreSQL 16 o superior (con pgAdmin) y Node.js 20 o superior.

### 1. Base de datos

Con pgAdmin:
1. Crear una base llamada `rutas_venezuela`.
2. Abrir el Query Tool sobre esa base.
3. Abrir y ejecutar (F5), en este orden, los archivos de `sql/sql_archivos_completos/`: `01_drop.sql` … `10_pruebas.sql`.

Con psql (desde la carpeta `sql/sql_archivos_completos`):

```
psql -U postgres -d rutas_venezuela -f 01_drop.sql
psql -U postgres -d rutas_venezuela -f 02_create.sql
...
psql -U postgres -d rutas_venezuela -f 10_pruebas.sql
```

### 2. Aplicación web

```
cd web
npm install
```

Copiar `.env.example` como `.env.local` y poner la conexión real:

```
DATABASE_URL=postgresql://postgres:CONTRASEÑA@localhost:5432/rutas_venezuela
```

Luego:

```
npm run db:check     # comprueba la conexión
npm run dev          # abre http://localhost:3000
```

## Estado conocido

- `05_integridad.sql` se detiene en `sp_vencer_credenciales_expiradas` (un parámetro `OUT` con valor por defecto). Hasta corregirlo, ese procedimiento y su prueba fallan.
- `00_ejecutar_todo.sql` y `npm run db:setup` buscan los archivos en `sql/`, pero están en `sql/sql_archivos_completos/`; por ahora conviene ejecutar los archivos en orden como se indica arriba.
- `00_ejecutar_todo.sql` usa comandos de psql (`\ir`), por lo que no funciona en pgAdmin.
