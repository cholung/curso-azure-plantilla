# Pauta del recorrido · Tu propio servicio en Azure

Una página para repetir lo del curso con un servicio de tu equipo. Rellena la columna **Tu servicio** en el laboratorio 8 (min 45-60) y guárdala en tu repositorio.

| # | Tramo | Qué hiciste en el curso | Comprobación | Tu servicio |
|---|---|---|---|---|
| 1 | Código y contenedor | `api/Dockerfile`, `docker build -t api:v1` | `docker run` + `curl /api/health` | |
| 2 | Configuración fuera de la imagen | Variables de entorno (`-e`, ConfigMap) | La misma imagen con otra configuración | |
| 3 | Registro | `docker push` a `<ACR>.azurecr.io/alumnoNN/api:v1` | `az acr repository show-tags` · Portal › **Repositories** | |
| 4 | Despliegue | `k8s/deployment.yaml` (réplicas, imagen, readinessProbe, recursos) | `kubectl get deployment` · Portal › **Workloads** | |
| 5 | Dirección estable | `k8s/service.yaml` (ClusterIP) | `kubectl get endpointslices -l kubernetes.io/service-name=api` | |
| 6 | Entrada pública HTTPS | `k8s/ingress.yaml` (ruta en una entrada compartida) | `curl https://<FQDN>/<ruta>/api/health` | |
| 7 | Secretos | `kubectl create secret generic …` (nunca en el repositorio) | `kubectl describe secret` no muestra el valor; `git grep` no lo encuentra | |
| 8 | Front | Static Web Apps + `config.js` con `API_URL` | El front muestra los datos; CORS restringido a su URL | |
| 9 | Versión nueva | Cambiar la etiqueta en el manifiesto + `apply` | `kubectl rollout status` | |
| 10 | Diagnóstico | Síntoma → dónde mirar → evidencia → causa → corrección | `get pods` · `describe` · `logs --previous` · `get endpointslices` | |
| 11 | Limpieza | `kubectl delete -f k8s/`, borrar recursos de prueba | Portal: el grupo de recursos sin recursos de prueba | |

**Lo que en tu equipo se haría de otra forma (solo para situarte):** los pasos 1, 3 y 9 los automatiza una canalización de CI/CD (por ejemplo, GitHub Actions); los recursos de Azure se crean con infraestructura como código (Bicep o Terraform); los secretos viven en Azure Key Vault; y la observabilidad (logs y métricas) se centraliza (Container Insights ⚠).
