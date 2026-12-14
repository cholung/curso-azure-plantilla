#!/usr/bin/env bash
# Prepara kubectl para trabajar en tu namespace del clúster compartido.
# Requiere: source curso.env y sesión de Azure (az login).
set -e
: "${AKS_RG:?Falta AKS_RG: ejecuta source curso.env}"
: "${AKS:?Falta AKS: ejecuta source curso.env}"
: "${ALUMNO:?Falta ALUMNO: ejecuta source curso.env}"
az aks get-credentials -g "$AKS_RG" -n "$AKS" --overwrite-existing
kubelogin convert-kubeconfig -l azurecli
kubectl config set-context --current --namespace="$ALUMNO" >/dev/null
echo "kubectl conectado a $AKS, namespace por defecto: $ALUMNO"
