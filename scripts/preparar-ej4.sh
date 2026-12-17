#!/usr/bin/env bash
# Deja listo el ejercicio 4 de la tarde 4 aunque ayer no hicieras el L6:
# crea tu tabla items (si no existe), la carga con los datos de la API y deja SRV-003 como al principio.
# Es repetible: puedes ejecutarlo las veces que quieras.
# Requisitos: curso.env con tu número (source curso.env) y haber hecho az login.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ALUMNO:?Falta ALUMNO: ejecuta source curso.env}"
echo "1/4 Comprobando sesión de Azure..."
az account show -o none || { echo "ERROR: haz az login --use-device-code y repite."; exit 1; }
echo "2/4 Creando tu tabla items si no existe..."
./scripts/psql.sh -c "CREATE TABLE IF NOT EXISTS items (id text PRIMARY KEY, nombre text, equipo text, estado text);"
echo "3/4 Cargando los datos de la API..."
./scripts/psql.sh -f sql/cargar-items.sql
echo "4/4 Dejando SRV-003 en su valor inicial y borrando la caché..."
./scripts/psql.sh -c "UPDATE items SET estado = 'en revisión' WHERE id = 'SRV-003';"
./scripts/redis.sh DEL "$ALUMNO:items"
echo "LISTO: ya puedes empezar el ejercicio 4."
