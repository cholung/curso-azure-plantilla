#!/usr/bin/env bash
# Diagnóstico de caché en una sola pantalla: qué dice PostgreSQL (la verdad), qué dice Redis (la copia)
# y qué está viendo el cliente ahora mismo. Solo lee: no cambia nada.
# Uso: ./scripts/comparar-cache.sh [id]   (por defecto SRV-003)
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ALUMNO:?Falta ALUMNO: ejecuta source curso.env}"
ID="${1:-SRV-003}"
CLAVE="$ALUMNO:items"
echo "Consultando PostgreSQL y Redis (tarda unos segundos)..."
EN_PG="$(./scripts/psql.sh -At -c "SELECT estado FROM items WHERE id = '$ID';" </dev/null)"
COPIA="$(./scripts/redis.sh --raw GET "$CLAVE" </dev/null)"
TTL="$(./scripts/redis.sh TTL "$CLAVE" </dev/null | tr -dc '0-9-')"
if [ -n "$COPIA" ]; then
  EN_REDIS="$(printf '%s' "$COPIA" | grep -o "\"$ID\"[^}]*" | sed -n 's/.*"estado":"\([^"]*\)".*/\1/p')"
else
  EN_REDIS=""
fi
linea() { printf '  %-34s %s\n' "$1" "$2"; }
echo
echo "  ¿Qué dice cada pieza sobre $ID?"
echo "  ------------------------------------------------------------"
linea "PostgreSQL (la verdad):" "${EN_PG:-no existe}"
if [ -n "$COPIA" ]; then
  linea "Redis, clave $CLAVE (la copia):" "$EN_REDIS   · caduca en ${TTL} s"
  linea "Lo que ve el cliente ahora:" "$EN_REDIS   (lo sirve Redis: HIT)"
else
  linea "Redis, clave $CLAVE (la copia):" "no hay copia"
  linea "Lo que ve el cliente ahora:" "${EN_PG:-?}   (irá a PostgreSQL: MISS)"
fi
echo "  ------------------------------------------------------------"
if [ -z "$COPIA" ]; then
  echo "  VEREDICTO: sin copia en caché. La próxima lectura irá a PostgreSQL y traerá el dato bueno."
elif [ "$EN_PG" = "$EN_REDIS" ]; then
  echo "  VEREDICTO: COINCIDEN. La caché dice la verdad."
else
  echo "  VEREDICTO: NO COINCIDEN. El cliente verá «$EN_REDIS» durante ${TTL} s más,"
  echo "             o hasta que alguien borre la clave $CLAVE (eso es invalidar la caché)."
fi
