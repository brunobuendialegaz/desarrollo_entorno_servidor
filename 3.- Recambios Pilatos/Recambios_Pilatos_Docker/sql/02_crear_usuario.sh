#!/bin/sh
# ============================================================================
# RECAMBIOS PILATOS - USUARIO DE APLICACIÓN
# ============================================================================
# La imagen oficial de PostgreSQL ejecuta este script en la primera creación
# del volumen, después de 01_esquema_y_datos.sql (orden alfabético).
#
# Es un script de shell, no un archivo SQL, porque necesita leer la contraseña
# APP_DB_PASSWORD proporcionada mediante Docker Compose.
#
# IMPORTANTE: conservar finales de línea LF (Unix) y permiso de ejecución.
# ============================================================================

# -e: detenerse ante errores. -u: fallar si se usa una variable no definida.
set -eu

# Exige que APP_DB_PASSWORD esté definida y no sea una cadena vacía.
: "${APP_DB_PASSWORD:?Configura APP_DB_PASSWORD en el archivo .env}"

# Ejecutamos psql como el administrador postgres en la base recién creada.
# -v ON_ERROR_STOP=1: un error SQL detiene el proceso de inicialización.
# --set=app_pass=...: transmite la contraseña como variable de psql.
#
# El heredoc entre comillas ('SQL') impide que el shell expanda su contenido.
# En psql, :'app_pass' inserta el valor escapado como literal SQL seguro.
psql -v ON_ERROR_STOP=1 \
    --username "$POSTGRES_USER" \
    --dbname "$POSTGRES_DB" \
    --set=app_pass="$APP_DB_PASSWORD" <<'SQL'

-- Usuario de aplicación con capacidad de iniciar sesión.
CREATE ROLE pilatos_app LOGIN PASSWORD :'app_pass';

-- Puede conectarse a la base de Recambios Pilatos.
GRANT CONNECT ON DATABASE recambios_pilatos TO pilatos_app;

-- Puede utilizar los objetos del esquema public.
GRANT USAGE ON SCHEMA public TO pilatos_app;

-- Permisos CRUD sobre las tablas existentes (sin poder crearlas o borrarlas).
GRANT SELECT, INSERT, UPDATE, DELETE
ON ALL TABLES IN SCHEMA public TO pilatos_app;

-- Permisos sobre las secuencias usadas para generar identificadores.
GRANT USAGE, SELECT
ON ALL SEQUENCES IN SCHEMA public TO pilatos_app;
SQL
