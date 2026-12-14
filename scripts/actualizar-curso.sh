#!/usr/bin/env bash
# Trae a tu Codespace las guías y los archivos nuevos del curso desde la plantilla pública.
# Actualiza: labs/, recuperacion/, scripts/ y k8s/ (si existen en la plantilla) y el valor de FQDN.
# NO toca: curso.env (salvo la línea FQDN), api/, front/ ni nada que hayas escrito tú.
# Uso: ./scripts/actualizar-curso.sh
set -euo pipefail
cd "$(dirname "$0")/.."

PLANTILLA="${PLANTILLA:-cholung/curso-azure-plantilla}"
RAMA="${RAMA:-main}"
URL="${URL_PLANTILLA:-https://codeload.github.com/$PLANTILLA/tar.gz/refs/heads/$RAMA}"
CARPETAS="labs recuperacion scripts k8s"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Descargando la plantilla $PLANTILLA ($RAMA)..."
if ! curl -fsSL "$URL" | tar -xz -C "$TMP" --strip-components=1; then
  echo "ERROR: no se ha podido descargar la plantilla. Avisa al formador."; exit 1
fi

for c in $CARPETAS; do
  [ -d "$TMP/$c" ] || continue
  mkdir -p "$c"
  # El propio script se copia al final, para no reescribirlo mientras se ejecuta.
  if [ "$c" = scripts ]; then
    find "$TMP/scripts" -maxdepth 1 -type f ! -name actualizar-curso.sh -exec cp {} scripts/ \;
    chmod +x scripts/*.sh
  elif [ "$c" = k8s ]; then
    # Tus manifiestos ya rellenados no se sobrescriben: solo se añaden los archivos nuevos.
    cp -rn "$TMP/k8s"/. k8s/
  else
    cp -r "$TMP/$c"/. "$c"/
  fi
  echo "OK     $c/"
done

# FQDN del Ingress del curso: lo publica el formador en clase.env de la plantilla.
if [ -f "$TMP/clase.env" ] && [ -f curso.env ]; then
  NUEVO_FQDN="$(grep -E '^export FQDN=' "$TMP/clase.env" | cut -d= -f2- || true)"
  if [ -n "$NUEVO_FQDN" ]; then
    sed -i "s|^export FQDN=.*|export FQDN=$NUEVO_FQDN|" curso.env
    echo "OK     FQDN=$NUEVO_FQDN en curso.env (ejecuta: source curso.env)"
  fi
fi

echo "CURSO ACTUALIZADO. Revisa qué ha cambiado con: git status"
# Último paso: sustituir este script con mv (archivo nuevo), seguro aunque se esté ejecutando.
if [ -f "$TMP/scripts/actualizar-curso.sh" ]; then
  cp "$TMP/scripts/actualizar-curso.sh" scripts/.actualizar-nuevo.sh
  chmod +x scripts/.actualizar-nuevo.sh
  mv -f scripts/.actualizar-nuevo.sh scripts/actualizar-curso.sh
fi
