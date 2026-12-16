*TARDE 4 · LABORATORIO 7*

# Front y API conectados

_Tu front publicado en Static Web Apps llama a tu API en el clúster por HTTPS. Restringes quién puede llamarla, sacas su configuración a un ConfigMap y su clave a un Secret, sin construir ninguna imagen nueva._

> **Estado: sin probar.** Depende del piloto (pasos 9, 10 y 10.5: Static Web Apps, Ingress HTTPS y vistas del Portal) ◇. Tiempos pendientes de medir en el ensayo.

- **Objetivo:** comprobar el recorrido completo navegador → Static Web Apps → Ingress → Service → pods, restringir CORS a tu web con un ConfigMap, añadir una clave con un Secret y verlo todo en el Portal.
- **Tiempo:** 75 min en un bloque continuo, con control del formador en los min 15, 30, 45 y 60. Empieza con un recorrido de 5 min del formador por `k8s/configmap.yaml`.
- **Resultado:** tu front en `https://<nombre>.azurestaticapps.net` muestra los datos de tu API, con `Clave configurada: sí`, y la API solo autoriza a tu web.
- **Coste:** ningún recurso nuevo. Tu Static Web App (tarde 2) y el clúster ya existen.

> **Cómo usar esta guía.** Como en la tarde 3: **objetivo** y **pista** con el comando clave en cada paso, y la **solución completa** plegada debajo. Los pasos con un concepto nuevo empiezan con una línea **Concepto**.

> **Dónde se trabaja.** Comandos en la **terminal 1** del Codespace. Tu web, en el navegador habitual (con sus herramientas de desarrollador, **F12**). El Portal (pasos 12 y 13), en la **ventana privada** con tu usuario del curso.

> **Terminal:** la chuleta de `$(…)`, `|`, `grep -i` y `curl -sI` está al principio del laboratorio 3; la de `kubectl`, al principio del laboratorio 5. Nuevo hoy: `read -s VARIABLE` pide un valor por teclado **sin mostrarlo** y lo guarda en la variable.

## Prerrequisitos

| Elemento | Cómo se comprueba |
|---|---|
| Laboratorio 6 terminado: 3 réplicas de `v2` | `kubectl get deployment api` muestra `3/3` |
| Tu Static Web App de la tarde 2 | `az staticwebapp show -n swa-$ALUMNO -g $RG --query defaultHostname -o tsv` |
| Tu ruta HTTPS de la tarde 3 | `curl -s https://$FQDN/$ALUMNO/api/health` devuelve `{"estado":"ok"}` |

## Material de partida

| Archivo | Qué es |
|---|---|
| `k8s/configmap.yaml` | La configuración de la API: `CORS_ORIGIN`, `MENSAJE` y `DATA_FILE` (llega con `actualizar-curso.sh`) |
| `k8s/deployment.yaml` | Ya carga `api-config` y `api-secretos` con `envFrom` desde la tarde 3; no se cambia |
| `front/config.js` | `API_URL` con tu ruta HTTPS (la pusiste en la tarde 2) |

---

## Tu front ya habla con tu API

> **Para qué.** El martes, tu front publicado decía «No se pudo conectar con la API» porque la API aún no estaba en Azure. Desde ayer, tu API responde en tu ruta HTTPS. Vas a comprobar el recorrido completo y a descubrir por qué funciona… y por qué no es seguro tal como está.

### 1. Actualiza el curso y conecta con el clúster

**Objetivo:** traer los archivos de hoy, cargar tus variables y conectar `kubectl` a tu namespace.
**Acción:** en la **terminal 1**:

```bash
# Ir a la raíz de tu repositorio (sirve con cualquier nombre de repositorio)
cd "$(git rev-parse --show-toplevel)"
# Traer las guías, scripts y manifiestos de hoy (no toca tus manifiestos ya rellenados)
./scripts/actualizar-curso.sh
# Cargar tus variables
source curso.env
# Conectar kubectl al clúster y a tu namespace
./scripts/conectar-cluster.sh
# Comprobar que tu API sigue en marcha tras la parada nocturna
kubectl get deployment api
```

**Resultado esperado:** `CURSO ACTUALIZADO`, `kubectl conectado a aks-curso…` y `api 3/3`. Los pods tienen nombres nuevos: el clúster se detuvo anoche y el Deployment los ha recreado.

### 2. Abre tu front publicado

**Objetivo:** cargar la URL de tu web en una variable y abrirla.
**Pista:** la misma variable `SWA_URL` del laboratorio 4: `export SWA_URL=https://$(az staticwebapp show … --query defaultHostname -o tsv)`.

<details>
<summary>Solución completa (despliega si la necesitas)</summary>

```bash
# Guardar la URL de tu Static Web App en una variable
export SWA_URL=https://$(az staticwebapp show -n swa-$ALUMNO -g $RG --query defaultHostname -o tsv)
# Mostrarla para abrirla en el navegador
echo $SWA_URL
```

</details>

**Acción:** abre esa URL en el navegador habitual y pulsa **Consultar la API**.
**Resultado esperado:** `Versión: v2`, `Mensaje: Hola desde la API del curso`, `Responde: api-…`, `Clave configurada: no`, y la tabla de elementos.
**Si sigue diciendo «No se pudo conectar»:** despliega el bloque siguiente.

<details>
<summary>Si tu front no conecta: revisa y republica <code>config.js</code></summary>

```bash
# Ver a qué dirección apunta tu front
cat front/config.js
```

Debe decir `API_URL: 'https://<FQDN>/alumnoNN'` con tu FQDN y tu número. Si está vacía o le falta el FQDN, abre el archivo con el editor, corrígela y guarda con **Ctrl+S**:

```bash
# Abrir config.js en el editor
code front/config.js
```

Después, vuelve a publicar como en el laboratorio 4:

```bash
# Cargar el token de despliegue de tu web (no se muestra)
export SWA_CLI_DEPLOYMENT_TOKEN=$(az staticwebapp secrets list -n swa-$ALUMNO -g $RG --query properties.apiKey -o tsv)
# Publicar de nuevo el front
swa deploy ./front --env production
```

Recarga tu web con **Ctrl+Shift+R** y pulsa **Consultar la API**.

</details>

### 3. Mira la llamada en el navegador

**Concepto:** **CORS**. Tu front está en `*.azurestaticapps.net` y tu API en `<FQDN>`: son dos **orígenes** distintos. El navegador solo entrega la respuesta a la página si la API la autoriza con la cabecera `Access-Control-Allow-Origin` ⚠.
**Objetivo:** encontrar esa cabecera en la respuesta de tu API.
**Cuenta y ventana:** el navegador habitual, en la pestaña de tu web.
**Acción:**
1. Pulsa **F12** para abrir las herramientas de desarrollador.
2. Abre la pestaña **Network** (en español, **Red**).
3. Pulsa **Consultar la API** en tu web.
4. En la lista, pulsa la petición **info**.
5. En **Headers**, baja hasta **Response Headers** y localiza `access-control-allow-origin`.

**Resultado esperado:** `access-control-allow-origin: *`. La petición va a `https://<FQDN>/alumnoNN/api/info`: el navegador habla directamente con tu API; Static Web Apps no reenvía nada.

**Predice antes de seguir:** con `*`, ¿quién puede llamar a tu API desde un navegador? ¿Y con `curl`?

<details>
<summary>Respuesta a la predicción</summary>

Con `*`, cualquier web puede usar tu API desde un navegador. Y con `curl`, cualquiera, siempre: CORS lo aplica el navegador, no la API ni la red. CORS no es autenticación: sirve para que otras webs no usen tu API desde el navegador de sus visitantes.

</details>

### 4. Comprueba la cabecera desde la terminal

**Objetivo:** ver la misma cabecera con `curl`, simulando una llamada desde otra web.
**Pista:** `curl -sI -H "Origin: https://ejemplo.com"` a tu `/api/info` y filtra con `grep -i access-control`.

<details>
<summary>Solución completa (despliega si la necesitas)</summary>

```bash
# Pedir solo las cabeceras, haciéndose pasar por otra web, y filtrar las de CORS
curl -sI -H "Origin: https://ejemplo.com" https://$FQDN/$ALUMNO/api/info | grep -i access-control
```

**Resultado esperado:** `access-control-allow-origin: *` (y las de métodos y cabeceras permitidas).

</details>

> ◆ **Control del formador (min 15):** todo el grupo ve sus datos en su web publicada y la cabecera `*` en **Network**.

> **Lo que acabas de hacer.** Has comprobado el recorrido completo del curso: tu navegador descarga el front de **Static Web Apps** y llama a tu API por el **Ingress** HTTPS, que la pasa a tu **Service** y a uno de tus pods en **AKS**. Funciona, pero la API acepta llamadas desde cualquier web: es lo próximo que corriges.

---

## La configuración, en el clúster

> **Para qué.** El origen autorizado (`CORS_ORIGIN`) es configuración: cambia según el entorno y no debe obligar a construir otra imagen. Lo sacas a un **ConfigMap**, un objeto del clúster que el Deployment carga como variables de entorno. Es la misma idea del `-e` de la tarde 1, ahora en Kubernetes.

### 5. Rellena y lee tu ConfigMap

**Concepto:** un **ConfigMap** guarda pares clave-valor de configuración en el clúster. Tu Deployment ya lo carga con `envFrom` desde ayer (opcional: si no existe, se ignora).
**Objetivo:** poner la URL de tu web en `k8s/configmap.yaml` y leerlo.
**Pista:** con `SWA_URL` cargada (paso 2), `./scripts/preparar-k8s.sh` rellena el ConfigMap. Después, ábrelo con `code`.

<details>
<summary>Solución completa (despliega si la necesitas)</summary>

```bash
# Rellenar los manifiestos que aún tengan marcadores (hoy, el ConfigMap)
./scripts/preparar-k8s.sh
# Abrir el ConfigMap en el editor para leerlo
code k8s/configmap.yaml
```

**Resultado esperado:** la línea `CORS_ORIGIN: "https://<tu web>.azurestaticapps.net"` (sin barra final), `MENSAJE: "Hola desde AKS (alumnoNN)"` y `DATA_FILE`. Si sale el aviso de `SWA_URL` vacía, repite el paso 2 y este.

</details>

**Alternativa manual:** en el editor, sustituye `SWA_URL_CURSO` por el valor de `echo $SWA_URL` y `alumnoNN` por tu número, y guarda con **Ctrl+S**.

### 6. Aplica el ConfigMap

**Objetivo:** crear el ConfigMap en tu namespace y comprobar su contenido.
**Pista:** `kubectl apply -f k8s/configmap.yaml` y `kubectl get configmap api-config -o yaml`.

<details>
<summary>Solución completa (despliega si la necesitas)</summary>

```bash
# Crear el ConfigMap en tu namespace
kubectl apply -f k8s/configmap.yaml
# Ver su contenido tal como lo guarda el clúster
kubectl get configmap api-config -o yaml
```

**Resultado esperado:** `configmap/api-config created` y, en `data`, tus tres valores.

</details>

### 7. ¿Ha cambiado algo?

**Predice antes de ejecutar:** el ConfigMap ya existe. ¿La API devuelve ya tu web en la cabecera CORS?
**Acción:** en la **terminal 1**:

```bash
# Volver a pedir la cabecera CORS
curl -sI -H "Origin: https://ejemplo.com" https://$FQDN/$ALUMNO/api/info | grep -i access-control-allow-origin
```

<details>
<summary>Respuesta a la predicción</summary>

Sigue saliendo `*`. Las variables de entorno se leen al **arrancar** el contenedor: los pods que ya corren no se enteran del cambio. Hay que crear pods nuevos.

</details>

### 8. Reinicia la API sin construir imagen

**Concepto:** `kubectl rollout restart` crea pods nuevos con un rolling update (como el cambio a v2 de ayer). Los pods nuevos leen la configuración actual. La imagen no cambia.
**Objetivo:** reiniciar la API y comprobar la cabecera nueva.
**Pista:** `kubectl rollout restart deployment/api`, después `kubectl rollout status deployment/api`, y repite el `curl` del paso 7.

<details>
<summary>Solución completa (despliega si la necesitas)</summary>

```bash
# Crear pods nuevos que lean la configuración actual
kubectl rollout restart deployment/api
# Esperar a que el cambio termine
kubectl rollout status deployment/api
# Comprobar la cabecera CORS
curl -sI -H "Origin: https://ejemplo.com" https://$FQDN/$ALUMNO/api/info | grep -i access-control-allow-origin
# Comprobar el mensaje nuevo
curl -s https://$FQDN/$ALUMNO/api/info
```

**Resultado esperado:** `successfully rolled out`; `access-control-allow-origin: https://<tu web>.azurestaticapps.net`; y `"mensaje":"Hola desde AKS (alumnoNN)"`.

</details>

**Acción:** en tu web, recarga con **F5** y pulsa **Consultar la API**.
**Resultado esperado:** sigue mostrando los datos, ahora con `Mensaje: Hola desde AKS (alumnoNN)`. Tu web es el origen autorizado, así que el navegador acepta la respuesta.

> ◆ **Control del formador (min 30):** cada persona enseña la cabecera con su URL de Static Web Apps y el mensaje nuevo en su web.

> **Lo que acabas de hacer.** Has cambiado el comportamiento de la API sin tocar su código ni su imagen: la configuración vive en un **ConfigMap** del clúster y llega a los pods al arrancar. Tu API ya solo autoriza a tu web publicada en **Static Web Apps**.

---

## Lo sensible, aparte

> **Para qué.** Las claves y contraseñas no van en el código, ni en la imagen, ni en un archivo del repositorio. En Kubernetes van en un **Secret**, un objeto parecido al ConfigMap pero pensado para datos sensibles, con su propio control de acceso.

### 9. Crea tu Secret sin escribir la clave en ningún archivo

**Concepto:** un **Secret** se carga en el pod igual que un ConfigMap. Se guarda codificado en base64, que **no es cifrado**: lo protege quién tiene permiso de lectura ⚠. En producción se usa Azure Key Vault (solo se nombra).
**Objetivo:** crear el Secret `api-secretos` con una clave inventada, sin que quede escrita en ningún sitio.
**Acción:** en la **terminal 1**:

```bash
# Pedir la clave por teclado sin mostrarla (escribe una inventada, por ejemplo clave-de-prueba-07, y pulsa Intro)
read -s CLAVE_API
# Crear el Secret a partir de la variable (el valor no aparece en el comando ni en el historial)
kubectl create secret generic api-secretos --from-literal=CLAVE_API="$CLAVE_API"
# Ver el Secret: muestra el tamaño del dato, no su valor
kubectl describe secret api-secretos
```

**Resultado esperado:** al escribir la clave no se ve nada (es lo normal); `secret/api-secretos created`; y en `describe`, `CLAVE_API: <n> bytes`, sin el valor.
**Nunca** uses una contraseña real: es un curso con datos sintéticos.

### 10. Haz que la API lea la clave

**Objetivo:** que tu API vea la clave y lo muestre tu web.
**Pista:** el mismo reinicio del paso 8 (flecha ↑ en la terminal), y después consulta `/api/info`.

<details>
<summary>Solución completa (despliega si la necesitas)</summary>

```bash
# Crear pods nuevos que lean también el Secret
kubectl rollout restart deployment/api
# Esperar a que el cambio termine
kubectl rollout status deployment/api
# Comprobar que la API ve la clave (sin mostrarla)
curl -s https://$FQDN/$ALUMNO/api/info
```

**Resultado esperado:** `"claveConfigurada":true`. En tu web, tras **F5** y **Consultar la API**: `Clave configurada: sí`.

</details>

### 11. Comprueba que la clave no está en tu repositorio

**Objetivo:** demostrar que ni la clave ni ningún token han llegado a tus archivos.
**Acción:** en la **terminal 1**:

```bash
# Buscar el valor de la clave en todos los archivos del repositorio
git grep -F "$CLAVE_API" || echo "La clave no está en el repositorio"
# Ver qué archivos has cambiado hoy
git status
```

**Resultado esperado:** `La clave no está en el repositorio`. En `git status`, solo `k8s/configmap.yaml` (y `front/config.js` si lo corregiste): ninguno lleva secretos.

> ◆ **Control del formador (min 45):** cada persona enseña `Clave configurada: sí` en su web y el resultado de `git grep`.

> **Lo que acabas de hacer.** Tu API tiene una clave que no está en el código, ni en la imagen, ni en el repositorio: solo en un **Secret** del clúster. Es el mismo criterio que el token de despliegue de la tarde 2: lo secreto nunca va en el código.

---

## Lo que has configurado, visto en el Portal

> **Para qué.** Comprobar en Azure lo que has configurado por línea de comandos: el ConfigMap y el Secret dentro del clúster, y lo que publica tu web.

### 12. Verifica la configuración del clúster en el Portal ◇

**Objetivo:** encontrar tu ConfigMap y tu Secret en el recurso del clúster.
**Cuenta y ventana:** Azure, tu usuario del curso, en la **ventana privada** del navegador.
**Acción:**
1. Abre [portal.azure.com](https://portal.azure.com) y busca `aks-curso` en el buscador de arriba; pulsa el resultado de **Resources**.
2. En el menú de la izquierda, **Kubernetes resources** › **Configuration** ⚠.
3. Elige tu namespace **alumnoNN** en el filtro de arriba ⚠.
4. Pestaña **Config maps** ⚠: pulsa `api-config` y comprueba `CORS_ORIGIN` y `MENSAJE`.
5. Pestaña **Secrets** ⚠: localiza `api-secretos`. El valor no se muestra en claro ◇.
6. En el menú de la izquierda, **Workloads** › pestaña **Pods**: tus 3 pods tienen la edad del último reinicio.

**Resultado esperado:** los mismos valores que en la terminal.

### 13. Verifica tu web en el Portal y lo que publica

**Objetivo:** ver tu Static Web App y comprobar qué configuración es pública.
**Acción:**
1. En la **ventana privada**, busca `swa-alumnoNN` (con tu número) en el buscador de arriba y pulsa el resultado de **Resources**.
2. En **Overview**, comprueba la **URL**.
3. En el navegador habitual, abre tu URL seguida de `/config.js` (por ejemplo, `https://<tu web>.azurestaticapps.net/config.js`).

**Resultado esperado:** `config.js` muestra tu `API_URL`. Es público, y está bien: no lleva ninguna clave. La clave está en el Secret, dentro del clúster.

> ◆ **Control del formador (min 60):** cada persona enseña en el Portal su ConfigMap y su Secret.

> **Lo que acabas de hacer.** Has visto la configuración en su sitio: la pública (`config.js`) en **Static Web Apps**; la de la API (ConfigMap) y la sensible (Secret) en el clúster **AKS**. Todo lo que el laboratorio 8 va a romper está ahora en marcha y localizado.

> **Siguiente:** si te queda tiempo, el paso 14 y la ruta avanzada (opcionales). Si no, ve directamente a **Cierre del laboratorio**.

### 14. Paso opcional: llama a tu API desde otra web

> **Opcional.** Si no te da tiempo, sáltalo y ve a **Cierre del laboratorio**.

**Objetivo:** ver el bloqueo de CORS desde un origen que no es tu web.
**Acción:**
1. En la **terminal 2** (menú **Terminal** › **New Terminal**):

   ```bash
   # Servir el front desde el Codespace (otro origen distinto de tu web publicada)
   node "$(git rev-parse --show-toplevel)/scripts/servir-front.js"
   ```

2. En la pestaña **Ports** del Codespace, en la fila del puerto **8080**, pulsa el icono del globo (**Open in Browser**).
3. En esa pestaña, pulsa **F12** › **Console** y después **Consultar la API**.
4. Al terminar, en la **terminal 2**, pulsa **Ctrl+C**.

**Resultado esperado:** la web dice «No se pudo conectar con la API» y la consola muestra un error `blocked by CORS policy`. Es el mismo front y la misma API: solo cambia el origen.

## Ruta avanzada (opcional, si terminas antes)

1. Cambia `MENSAJE` en `k8s/configmap.yaml`, aplícalo y comprueba que tu web no lo muestra hasta el `rollout restart`.
2. Ejecuta `kubectl get secret api-secretos -o yaml`: ¿ves el valor en base64? ¿Qué implica para quien tenga permiso de lectura sobre Secrets?
3. Con `curl` y la cabecera `Origin` de otra web, ¿obtienes los datos? Explica por qué CORS no protege la API.

---

## Cierre del laboratorio (todos, hayas hecho o no los opcionales)

> **Para qué.** Dejar todo en marcha para el laboratorio 8, que lo va a romper a propósito.

1. Comprueba que en la **terminal 2** no queda nada en marcha (si lo hay, **Ctrl+C**).
2. En la **terminal 1**:

   ```bash
   # Comprobar el estado: Deployment, ConfigMap y Secret
   kubectl get deployment,configmap,secret
   # Guardar en tu repositorio el ConfigMap (no lleva secretos)
   git add k8s front
   # Crear el commit
   git commit -m "Laboratorio 7: front y API conectados"
   # Subirlo a GitHub
   git push
   ```

   **Resultado esperado:** `api 3/3`, `api-config` y `api-secretos`; la última línea del `push` termina en `main -> main`.

> **Lo que tienes al acabar:** el recorrido completo funcionando, con la configuración en un ConfigMap y la clave en un Secret. **No borres nada:** el laboratorio 8 parte de aquí.

## Control de cierre

| Control de cierre | Cómo se comprueba | Pasa / No pasa |
|---|---|---|
| Front conectado | Tu web en `azurestaticapps.net` muestra los datos de tu API | ☐ Pasa ☐ No pasa |
| CORS restringido | `curl -sI` devuelve `access-control-allow-origin` con tu URL de Static Web Apps | ☐ Pasa ☐ No pasa |
| Configuración sin imagen nueva | `"mensaje":"Hola desde AKS (alumnoNN)"`; la imagen sigue siendo `v2` | ☐ Pasa ☐ No pasa |
| Secret en uso | `"claveConfigurada":true` | ☐ Pasa ☐ No pasa |
| Secretos fuera del repositorio | `git grep` no encuentra la clave | ☐ Pasa ☐ No pasa |
| Visto en el Portal | ConfigMap y Secret localizados en **Configuration** | ☐ Pasa ☐ No pasa |

## Reflexión (10 min, en parejas y después en común)

**Dinámica de hoy: trasladar a tu equipo.** Responde la pregunta 3 pensando en un proyecto real tuyo.

1. ¿Qué has construido y qué pieza de Azure interviene (Static Web Apps, Ingress, ConfigMap, Secret)?
2. ¿Dónde lo has comprobado en el Portal?
3. En tu equipo, ¿qué configuración tenéis hoy dentro del código o de la imagen que debería ir a un ConfigMap o a un Secret? ¿Qué pasaría si se filtrara?

---

## Si algo falla

### Errores frecuentes

| Síntoma | Causa | Solución |
|---|---|---|
| `Forbidden` | Contexto de `kubectl` o sesión caducada | `./scripts/conectar-cluster.sh` |
| `kubectl get deployment api` no encuentra nada | La API no está desplegada (no terminaste la tarde 3) | **Punto de recuperación** |
| El front dice «No se pudo conectar» (paso 2) | `API_URL` vacía o incompleta desde la tarde 2 | Bloque desplegable del paso 2 |
| El front dice «No se pudo conectar» tras el paso 8 | `CORS_ORIGIN` con otra URL, con barra final o con `SWA_URL_CURSO` | `kubectl get configmap api-config -o yaml`; corregir `k8s/configmap.yaml`, `apply` y `rollout restart` |
| La cabecera sigue con `*` tras aplicar el ConfigMap | Falta el `rollout restart` | Paso 8 |
| `preparar-k8s.sh` avisa de `SWA_URL` vacía | Terminal nueva sin la variable | Paso 2 y repetir el paso 5 |
| `secret "api-secretos" already exists` | Se creó antes | `kubectl delete secret api-secretos` y repetir el paso 9 |
| `Clave configurada: no` tras el paso 10 | Falta el `rollout restart` o la variable estaba vacía | `kubectl describe secret api-secretos` (si son `0 bytes`, borrar y repetir el paso 9) |
| `swa deploy` pide token | Terminal nueva | Comando `export SWA_CLI_DEPLOYMENT_TOKEN=…` del bloque del paso 2 |
| La web muestra datos antiguos | Caché del navegador | **Ctrl+Shift+R** |

### Punto de recuperación

Si tu API no está en el clúster (no terminaste la tarde 3):

```bash
# Recuperar los manifiestos de la tarde 3 (3 réplicas, v2)
./scripts/recuperar.sh 06
# Rellenarlos con tus datos (con SWA_URL cargada, también el ConfigMap)
./scripts/preparar-k8s.sh
# Desplegar la API, su Service y su Ingress
kubectl apply -f k8s/deployment.yaml -f k8s/service.yaml -f k8s/ingress.yaml
```

Si tu imagen no existe en el registro, cambia en `k8s/deployment.yaml` la parte `alumnoNN/api:v2` por `curso/api:v2`, guarda y vuelve a aplicar. Después, sigue desde el paso 2.
