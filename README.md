# RutasVenezuela — Grupo 4

Proyecto de **Sistemas de Bases de Datos (UCAB)**: plataforma de turismo patrimonial, movilidad y experiencias en Venezuela, implementada sobre **PostgreSQL 16** con aplicación web en **Next.js 15**.

## Estructura del repositorio

```text
RutasVenezuela-grupo4/
├── docs/                           # Documentación de entregas (ER-E, relacional, guías)
├── sql/
│   ├── 00_ejecutar_todo.sql        # Índice del orden de ejecución de los scripts
│   └── sql_archivos_completos/     # Scripts unificados del proyecto (01_drop a 10_pruebas)
└── web/                            # Aplicación web (Next.js 15 + API + PostgreSQL)
    ├── .env.example                # Plantilla de conexión a la base de datos
    ├── public/app.html             # Interfaz web (SPA)
    ├── scripts/                    # Scripts de carga y verificación de BD (db:setup, db:check)
    └── src/                        # Endpoints API (/api/datos, /api/accion, /api/health)
```

---

## Requisitos previos

- **PostgreSQL 16** (o superior) corriendo localmente.
- **Node.js 20.6+** (necesario para `--env-file`) y **npm**.
- *(Opcional)* `psql` si deseas ejecutar los scripts SQL manualmente desde terminal.

---

## 1. Instalar dependencias

Desde la raíz del repositorio:

```bash
cd web
npm ci
```

*(Si prefieres `npm install`, también funciona.)*

---

## 2. Configurar la conexión a PostgreSQL

Crea el archivo `web/.env.local` copiando `web/.env.example`:

```bash
cp .env.example .env.local
```

Edita `web/.env.local` con las credenciales de tu servidor PostgreSQL local:

```env
DATABASE_URL=postgresql://postgres:TU_PASSWORD@localhost:5432/rutas_venezuela
```

> **Notas:**
> - El nombre de la base de datos debe estar en `snake_case` (por ejemplo, `rutas_venezuela`).
> - Si tu usuario local de PostgreSQL no tiene contraseña, usa `postgresql://TU_USUARIO@localhost:5432/rutas_venezuela`.
> - `.env.local` está ignorado por Git y no se sube al repositorio.

---

## 3. Crear y poblar la base de datos

### Opción A — Automática con Node (recomendada)

Desde la carpeta `web/`:

```bash
# Crea la base de datos (si no existe) y carga esquema, integridad, datos, consultas y reportes
npm run db:setup
```

Opciones adicionales de `db:setup`:

```bash
# Incluir roles, cuentas y privilegios de 09_seguridad.sql
npm run db:setup -- --con-seguridad

# Incluir la batería de pruebas de 10_pruebas.sql
npm run db:setup -- --con-pruebas

# Ejecutar todo (seguridad + pruebas)
npm run db:setup -- --con-seguridad --con-pruebas
```

> **Importante:** Cada ejecución de `db:setup` reinicia las tablas y recarga los datos de prueba desde cero.

Para verificar que la base de datos responde:

```bash
npm run db:check
```

### Opción B — Manual con `psql`

Crea la base de datos si aún no existe y ejecuta los scripts de `sql/sql_archivos_completos/` en orden:

```bash
createdb -U postgres rutas_venezuela

cd sql/sql_archivos_completos
psql -U postgres -d rutas_venezuela -v ON_ERROR_STOP=1 \
  -f 01_drop.sql \
  -f 02_create.sql \
  -f 03_alter.sql \
  -f 04_indices.sql \
  -f 05_integridad.sql \
  -f 06_insert.sql \
  -f 07_consultas.sql \
  -f 08_reportes.sql \
  -f 09_seguridad.sql \
  -f 10_pruebas.sql
```

---

## 4. Ejecutar la aplicación web

Desde la carpeta `web/`:

```bash
npm run dev
```

Abre en el navegador:

- **Aplicación principal:** `http://localhost:3000` (redirige a `/app.html`)
- **Verificación de estado (API + BD):** `http://localhost:3000/api/health`

### Cómo iniciar sesión en desarrollo

La aplicación soporta los 4 roles del modelo: **Visitante**, **Guía**, **Comercio** y **Ente público**.

- En la pantalla de inicio puedes elegir el rol y pulsar **"Entrar con la primera cuenta de prueba"** para acceder directo sin contraseña (modo desarrollo local).
- También puedes registrar una nueva cuenta de **Visitante** en la pestaña **Crear cuenta** e iniciar sesión con tu documento y contraseña.

---

## 5. Otros comandos útiles (desde `web/`)

| Comando | Descripción |
| :--- | :--- |
| `npm run dev` | Inicia el servidor de desarrollo en el puerto `3000` |
| `npm run build` | Compila la aplicación para producción |
| `npm run start` | Inicia la versión compilada de producción |
| `npm run typecheck` | Verifica los tipos de TypeScript (`tsc --noEmit`) |
| `npm run lint` | Ejecuta ESLint sobre `web/src/` |
| `npm run db:setup` | Crea/reinicia la BD y carga los scripts SQL |
| `npm run db:check` | Comprueba la conexión a PostgreSQL (`SELECT 1`) |

---

## Solución de problemas comunes

- **`Autenticación fallida (28P01)`:** revisa el usuario y la contraseña en `DATABASE_URL` dentro de `web/.env.local`.
- **`ECONNREFUSED`:** verifica que el servicio de PostgreSQL esté encendido y escuchando en el puerto configurado (por defecto `5432`).
- **`Nombre de base no válido`:** el nombre al final de `DATABASE_URL` debe usar solo minúsculas, números y guiones bajos (`snake_case`).
