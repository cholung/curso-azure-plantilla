#!/usr/bin/env bash
# Comprueba que el Codespace tiene las herramientas del curso.
fallos=0
for herramienta in az docker kubectl kubelogin node swa; do
  if command -v "$herramienta" >/dev/null 2>&1; then
    printf "OK     %s\n" "$herramienta"
  else
    printf "FALTA  %s\n" "$herramienta"; fallos=$((fallos+1))
  fi
done
docker info >/dev/null 2>&1 && echo "OK     docker en marcha" || { echo "FALTA  docker no responde"; fallos=$((fallos+1)); }
if [ -f curso.env ]; then echo "OK     curso.env"; else echo "FALTA  curso.env (cp curso.env.example curso.env)"; fallos=$((fallos+1)); fi
case "${ALUMNO:-}" in
  alumno[0-9][0-9]) echo "OK     ALUMNO=$ALUMNO" ;;
  *) echo "FALTA  ALUMNO=${ALUMNO:-vacío}: edita curso.env, pon tu número (alumno07), guarda y repite source curso.env"; fallos=$((fallos+1)) ;;
esac
[ "$fallos" -eq 0 ] && echo "ENTORNO OK" || echo "ENTORNO CON $fallos FALLOS: avisa al formador"
