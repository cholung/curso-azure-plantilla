#!/usr/bin/env bash
# Punto de recuperación: copia al repositorio los archivos de solución de un laboratorio.
# Uso: ./scripts/recuperar.sh 02
set -e
LAB="lab$1"
ORIGEN="$(dirname "$0")/../recuperacion/$LAB"
[ -d "$ORIGEN" ] || { echo "No hay punto de recuperación para $LAB"; exit 1; }
cp -rv "$ORIGEN"/. "$(dirname "$0")/.."
echo "Recuperación de $LAB aplicada. Revisa los cambios con: git status"
