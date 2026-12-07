# RutasVenezuela — Grupo 4

Proyecto de **Sistemas de Bases de Datos (UCAB)**: plataforma de turismo patrimonial, movilidad y experiencias en Venezuela, implementada sobre **PostgreSQL 18** con una aplicación web en **Node.js**.

## Estructura del repositorio

```text
RutasVenezuela-grupo4/
├── sql/                            # Scripts de la base, numerados en orden de ejecución
│   ├── 01_drop.sql                 # Borra las tablas
│   ├── 02_create.sql               # Crea las tablas y sus claves
│   ├── 03_alter.sql                # Valores por defecto y restricciones
│   ├── 04_indices.sql              # Índices
│   ├── 05_integridad.sql           # Triggers, funciones y procedimientos
│   ├── 06_insert.sql               # Datos de prueba
│   ├── 07_consultas.sql            # Vistas de las consultas
│   ├── 08_reportes.sql             # Vistas de los 3 reportes
│   ├── 09_seguridad.sql            # Roles, cuentas y privilegios
│   └── 10_pruebas.sql              # Pruebas
└── web/                            # Aplicación web
    ├── .env.example                # Plantilla de configuración
    ├── server.js                   # Servidor: entrega la interfaz y consulta la base
    ├── consultas.js                # Consultas con parámetros
    ├── tablas.js                   # Búsqueda, orden y paginado de las tablas
    ├── errores.js                  # Mensajes de error en español
    ├── public/app.html             # Interfaz web
    └── scripts/                    # Carga y verificación de la base (db:setup, db:check)
```

---

## Requisitos previos

- **PostgreSQL 18** corriendo localmente (es la versión en la que se probó).
- **Node.js 20.6+** (necesario para `--env-file`) y **npm**.
- *(Opcional)* `psql` o pgAdmin si deseas ejecutar los scripts SQL manualmente.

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

Crea el archivo `web/.env` copiando `web/.env.example`:

```bash
cp .env.example .env
```

Edita `web/.env`:

```env
DATABASE_URL=postgresql://u_app:CLAVE_DE_LA_APP@localhost:5432/rutas_venezuela
DATABASE_ADMIN_URL=postgresql://postgres:CLAVE_DE_POSTGRES@localhost:5432/rutas_venezuela
SESSION_SECRET=TEXTO_LARGO_Y_ALEATORIO
PORT=3000
```

- **`DATABASE_URL`:** cuenta de la aplicación. Escoge la contraseña que quieras: `db:setup` se la asigna a `u_app`.
- **`DATABASE_ADMIN_URL`:** tu usuario administrador de PostgreSQL. Solo lo usa `db:setup`.
- **`SESSION_SECRET`:** firma las sesiones. Para crear uno:

```bash
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

> **Nota:** `.env` está ignorado por Git y no se sube al repositorio.

---

## 3. Crear y poblar la base de datos

### Opción A — Automática con Node (recomendada)

Desde la carpeta `web/`:

```bash
# Crea la base de datos (si no existe) y carga los scripts 01 a 09 en orden
npm run db:setup

# Lo mismo, y además ejecuta las pruebas de 10_pruebas.sql
npm run db:setup -- --con-pruebas
```

> **Importante:** Cada ejecución de `db:setup` reinicia las tablas y recarga los datos de prueba desde cero.

Para verificar que la base de datos responde:

```bash
npm run db:check
```

### Opción B — Manual con `psql`

Crea la base de datos si aún no existe y ejecuta los scripts de `sql/` en orden:

```bash
createdb -U postgres rutas_venezuela

cd sql
export PGCLIENTENCODING=UTF8
psql -U postgres -d rutas_venezuela -v ON_ERROR_STOP=1 \
  -f 01_drop.sql \
  -f 02_create.sql \
  -f 03_alter.sql \
  -f 04_indices.sql \
  -f 05_integridad.sql \
  -f 06_insert.sql \
  -f 07_consultas.sql \
  -f 08_reportes.sql \
  -f 09_seguridad.sql
```

Después, asigna a `u_app` la misma contraseña que pusiste en `DATABASE_URL`:

```bash
psql -U postgres -d rutas_venezuela -c "ALTER USER u_app WITH PASSWORD 'CLAVE_DE_LA_APP'"
```

Las pruebas van aparte, porque provocan errores a propósito:

```bash
psql -U postgres -d rutas_venezuela -f 10_pruebas.sql
```

En pgAdmin es igual: abre y ejecuta los archivos 01 a 09 en ese orden, y luego el `ALTER USER`.

---

## 4. Ejecutar la aplicación web

Desde la carpeta `web/`:

```bash
npm start
```

Abre en el navegador `http://localhost:3000`.

### Cómo iniciar sesión

La aplicación soporta los 4 roles del modelo. Todas las cuentas de prueba usan la contraseña `Prueba2026`:

| Rol | Cuenta de prueba |
| :--- | :--- |
| Visitante | Cédula de identidad `V-18234567` |
| Guía | Registro turístico `RNT-2301` y licencia `LG-9001` |
| Comercio | RIF `J-30456721-0` |
| Ente público | RIF `G-20000101-0` |

- También puedes registrar una nueva cuenta de **Visitante** en la pestaña **Crear cuenta**.
- Los reportes solo los ve el **Ente público**.

---

## 5. Comandos disponibles (desde `web/`)

| Comando | Descripción |
| :--- | :--- |
| `npm start` | Inicia la aplicación en el puerto de `PORT` (por defecto `3000`) |
| `npm run db:setup` | Crea/reinicia la BD y carga los scripts SQL |
| `npm run db:check` | Comprueba la conexión con la cuenta de la aplicación |

---

## Solución de problemas comunes

- **`Contraseña rechazada`:** revisa el usuario y la contraseña de `DATABASE_ADMIN_URL` en `web/.env`.
- **`No hay servidor en ese puerto`:** verifica que el servicio de PostgreSQL esté encendido y escuchando en el puerto configurado (por defecto `5432`).
- **`Faltan DATABASE_URL o SESSION_SECRET`:** completa esos valores en `web/.env`.
- **`role "rol_..." cannot be dropped`:** otra base del mismo servidor usa los roles del proyecto. Bórrala si ya no la necesitas y repite la carga.
