*TARDE 4 · LABORATORIO 8*

# Tres fallos y el recorrido completo

_Alguien ha roto tu servicio. No sabes qué ha cambiado: solo ves el síntoma. Lo diagnosticas con el mismo método tres veces, lo arreglas desde tus manifiestos y terminas repasando el recorrido completo del curso para llevártelo a tu equipo._

> **Estado: sin probar.** Depende del piloto (pasos 10 y 10.5: Ingress HTTPS, texto literal de los eventos y vistas del Portal) ◇. Tiempos pendientes de medir en el ensayo.

- **Objetivo:** diagnosticar y corregir tres fallos reales de un servicio en AKS con el método síntoma → dónde mirar → evidencia → causa → corrección, verificarlo en el Portal y dejar escrita tu pauta del recorrido para un servicio de tu equipo.
- **Tiempo:** 75 min en un bloque continuo, con control del formador en los min 15, 30, 45 y 60.
- **Resultado:** tu servicio vuelve a funcionar tras cada fallo, tu tabla de evidencias está completa y tu pauta del recorrido está en tu repositorio.
- **Coste:** ningún recurso nuevo. Los fallos se siembran en **tu** namespace y no afectan al resto del grupo.

> **Cómo usar esta guía: hoy es un reto.** Cada fallo te da solo el **síntoma**. Debajo hay dos niveles de ayuda plegados: **Pista 1** (dónde mirar) y **Pista 2** (el comando que da la evidencia). La **solución completa** va plegada al final de cada fallo. Abre solo lo que necesites, en ese orden. No leas el interior de `scripts/sembrar-fallo.sh`: los fallos van codificados a propósito.

> **Dónde se trabaja.** Comandos en la **terminal 1** del Codespace. Tu web, en el navegador habitual. El Portal, en la **ventana privada** con tu usuario del curso.

> **Terminal:** las chuletas de la terminal y de `kubectl` están al principio de los laboratorios 3 y 5. Nuevo hoy: `kubectl logs <pod> --previous` muestra los logs del contenedor **anterior** de un pod que se ha reiniciado (el que falló).

## Prerrequisitos

| Elemento | Cómo se comprueba |
|---|---|
| Laboratorio 7 terminado | Tu web en Static Web Apps muestra los datos y `Clave configurada: sí` |
| Tus manifiestos rellenados en `k8s/` | `grep -n "image:\|CORS_ORIGIN" k8s/deployment.yaml k8s/configmap.yaml` muestra tu registro, `v2` y tu URL de Static Web Apps |
| Variables cargadas | `echo $ALUMNO $FQDN $SWA_URL` muestra los tres valores |

## Material de partida

| Archivo | Qué es |
|---|---|
| `scripts/sembrar-fallo.sh` | Siembra el fallo 1, 2, 3 o 4 en tu namespace |
| `k8s/*.yaml` | Tus manifiestos buenos: son la referencia para corregir |
| `labs/pauta-recorrido.md` | La pauta de una página que rellenas al final |

### El método de hoy

**Concepto:** diagnosticar es ir del **síntoma** a la **evidencia** antes de cambiar nada. Siempre en este orden:

| Paso | Pregunta | Dónde se mira |
|---|---|---|
| 1. Síntoma | ¿Qué ve quien usa el servicio? | Tu web, `curl` |
| 2. Dónde mirar | ¿Qué pieza del recorrido puede causarlo? | Diagrama: Static Web Apps → Ingress → Service → pods → imagen |
| 3. Evidencia | ¿Qué dice esa pieza? | `kubectl get` · `describe` (al final, **Events**) · `logs` · Portal |
| 4. Causa | ¿Qué ha cambiado respecto a tu manifiesto? | Comparar con `k8s/*.yaml` |
| 5. Corrección | ¿Cómo vuelves al estado bueno? | `kubectl apply -f k8s/…` (el archivo manda) |

Apunta cada fallo en esta tabla (en papel o en un archivo `diagnostico.md` en la raíz de tu repositorio):

| Fallo | Síntoma | Dónde miré | Evidencia (texto literal) | Causa | Corrección |
|---|---|---|---|---|---|
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |

---

## Antes de romper nada

> **Para qué.** Saber cómo es tu servicio cuando está bien. Sin esa foto, no hay con qué comparar.

### 1. Haz la foto del estado bueno

**Objetivo:** anotar cómo responde tu servicio sano.
**Acción:** en la **terminal 1**:

```bash
# Ir a la raíz de tu repositorio (sirve con cualquier nombre) y cargar tus variables
cd "$(git rev-parse --show-toplevel)" && source curso.env
# Comprobar que kubectl sigue conectado a tu namespace
kubectl get deployment api
# Ver tus pods sanos: todos Running y READY 1/1
kubectl get pods -l app=api
# Ver la respuesta buena de tu API por HTTPS
curl -s https://$FQDN/$ALUMNO/api/info
```

**Resultado esperado:** `api 3/3`, 3 pods `Running` con `1/1`, y un JSON con `"version":"v2"`, tu mensaje y `"claveConfigurada":true`. Abre también tu web publicada y deja la pestaña abierta.
Si `kubectl` da `Forbidden`, ejecuta `./scripts/conectar-cluster.sh` y repite.

---

## Fallo 1

### 2. Siembra el fallo 1

**Acción:** en la **terminal 1**:

```bash
# Sembrar el fallo 1 en tu namespace
./scripts/sembrar-fallo.sh 1
```

**Resultado esperado:** `Fallo 1 sembrado. Vuelve a la guía y empieza por el síntoma.`

### 3. Diagnostica y corrige el fallo 1

**Síntoma:** «Han desplegado una versión nueva. Desde entonces, `kubectl rollout status deployment/api --timeout=30s` no termina bien. La web, curiosamente, sigue funcionando.»
**Tu tarea:** rellena la fila 1 de la tabla y deja el Deployment como dice tu `k8s/deployment.yaml`.

<details>
<summary>Pista 1: dónde mirar</summary>

La web funciona, así que el Ingress y el Service están bien. Mira los **pods**: ¿alguno no está `Running`? Después, sus **eventos**.

</details>

<details>
<summary>Pista 2: el comando que da la evidencia</summary>

```bash
# Ver el estado de cada pod
kubectl get pods -l app=api
# Leer los eventos del pod que no arranca (sustituye <nombre> por el suyo)
kubectl describe pod <nombre>
```

Lee la columna **STATUS** y, en `describe`, la sección **Events** del final.

</details>

<details>
<summary>Solución completa (despliega si la necesitas)</summary>

**Evidencia:** uno o varios pods en `ErrImagePull` o `ImagePullBackOff`; en **Events**, `Failed to pull image "…/alumnoNN/api:v3"` y `not found` ◇.
**Causa:** el Deployment pide la etiqueta `v3`, que no existe en tu repositorio del registro (compruébalo con `kubectl get deployment api -o yaml | grep -n "image:"`).
**Por qué la web sigue funcionando:** la actualización progresiva no retira un pod antiguo hasta que el nuevo está listo (`readinessProbe`). El nuevo nunca lo está, así que los de `v2` siguen atendiendo. Es la predicción de la reflexión de ayer.

```bash
# Confirmar que v3 no existe en tu repositorio del registro
az acr repository show-tags -n $ACR --repository $ALUMNO/api -o table
# Volver al estado de tu manifiesto (v2): el archivo manda
kubectl apply -f k8s/deployment.yaml
# Esperar a que el cambio termine
kubectl rollout status deployment/api
# Comprobar que no quedan pods en ImagePullBackOff
kubectl get pods -l app=api
```

**Resultado esperado:** `show-tags` muestra `v1` y `v2` (no `v3`); `successfully rolled out`; 3 pods `Running`.

</details>

### 4. Ve el fallo 1 en el Portal ◇

**Objetivo:** reconocer en el Portal un pod que no puede descargar su imagen.
**Cuenta y ventana:** Azure, tu usuario del curso, en la **ventana privada**.
**Acción** (si ya lo corregiste, siémbralo otra vez con `./scripts/sembrar-fallo.sh 1`, míralo y vuelve a corregirlo):
1. Abre `aks-curso` en el Portal (buscador de arriba › **Resources**).
2. En el menú de la izquierda, **Kubernetes resources** › **Workloads** ⚠, pestaña **Pods**, filtro de namespace **alumnoNN** ⚠.
3. Localiza el pod con estado `ImagePullBackOff` y púlsalo.
4. Pestaña **Events** ⚠: busca el mismo `Failed to pull image` que viste en la terminal.

**Resultado esperado:** la misma evidencia que en `kubectl describe`.

> ◆ **Control del formador (min 15):** cada persona dice la evidencia literal del fallo 1 y enseña `successfully rolled out`.

> **Lo que acabas de hacer.** Has visto que un error de imagen no tumba el servicio si el Deployment tiene `readinessProbe`: la versión anterior sigue atendiendo. La evidencia estaba en los **Events** del pod, en la terminal y en el Portal.

---

## Fallo 2

### 5. Siembra el fallo 2

**Acción:** en la **terminal 1**:

```bash
# Sembrar el fallo 2 en tu namespace
./scripts/sembrar-fallo.sh 2
```

### 6. Diagnostica y corrige el fallo 2

**Síntoma:** «Nadie ha tocado la imagen. Han cambiado algo de configuración y han reiniciado la API. Ahora hay un pod que se reinicia una y otra vez.»
**Tu tarea:** rellena la fila 2 y deja la configuración como dice tu `k8s/configmap.yaml`.

<details>
<summary>Pista 1: dónde mirar</summary>

El pod **arranca y se cae**: la imagen se descarga bien, el problema está dentro del contenedor. Mira la columna **RESTARTS** y lo que el contenedor escribió **antes de caerse**.

</details>

<details>
<summary>Pista 2: el comando que da la evidencia</summary>

```bash
# Ver el estado y los reinicios de cada pod
kubectl get pods -l app=api
# Leer lo que escribió el contenedor que falló (sustituye <nombre> por el del pod que se reinicia)
kubectl logs <nombre> --previous
```

</details>

<details>
<summary>Solución completa (despliega si la necesitas)</summary>

**Evidencia:** un pod en `CrashLoopBackOff` (o `Error`) con **RESTARTS** creciendo; en `logs --previous`: `ERROR: no se puede leer DATA_FILE=/app/data/nada.json: …`.
**Causa:** el ConfigMap `api-config` apunta `DATA_FILE` a un archivo que no existe en la imagen.
**Por qué los demás pods siguen atendiendo:** igual que en el fallo 1, el pod nuevo nunca está listo y los antiguos (arrancados con la configuración buena) no se retiran.

```bash
# Ver el valor que tiene ahora el ConfigMap en el clúster
kubectl get configmap api-config -o yaml
# Volver a tu ConfigMap bueno: el archivo manda
kubectl apply -f k8s/configmap.yaml
# Crear pods nuevos que lean la configuración corregida
kubectl rollout restart deployment/api
# Esperar a que el cambio termine
kubectl rollout status deployment/api
```

**Resultado esperado:** `DATA_FILE: /app/data/nada.json` en el primer comando; después `successfully rolled out` y 3 pods `Running` con `RESTARTS 0`.

</details>

### 7. Ve los logs en el Portal ◇

**Objetivo:** encontrar en el Portal los logs de tu API.
**Cuenta y ventana:** Azure, tu usuario del curso, en la **ventana privada**.
**Acción:**
1. En `aks-curso`, **Kubernetes resources** › **Workloads** ⚠, pestaña **Pods**, namespace **alumnoNN**.
2. Pulsa uno de tus pods `api-…` y, en su página, **Live logs** ⚠.
3. En otra pestaña, recarga tu web y pulsa **Consultar la API**.

**Resultado esperado:** aparecen líneas `GET /api/items 200` en directo. Los logs de un contenedor que ya se cayó **no** se ven aquí: para eso está `kubectl logs --previous`.

> ◆ **Control del formador (min 30):** cada persona dice la línea `ERROR` del fallo 2 y enseña 3 pods con `RESTARTS 0`. Quien no haya llegado, abre ahora la **Pista 2** del fallo 2.

> **Lo que acabas de hacer.** Has separado un fallo de **imagen** (no se descarga: `ImagePullBackOff`, se ve en **Events**) de un fallo de **arranque** (se descarga y se cae: `CrashLoopBackOff`, se ve en `logs --previous`). La configuración también se despliega, y también se rompe.

---

## Fallo 3

### 8. Siembra el fallo 3

**Acción:** en la **terminal 1**:

```bash
# Sembrar el fallo 3 en tu namespace
./scripts/sembrar-fallo.sh 3
```

### 9. Diagnostica y corrige el fallo 3

**Síntoma:** «Tu web dice "No se pudo conectar con la API". Y sin embargo todos los pods están `Running` y `1/1`.»
**Tu tarea:** rellena la fila 3 y deja el Service como dice tu `k8s/service.yaml`.

<details>
<summary>Pista 1: dónde mirar</summary>

Los pods están bien, así que el problema está **entre** el Ingress y los pods. Recorre el diagrama hacia atrás: ¿qué responde la ruta HTTPS? ¿A qué pods envía tráfico el **Service**?

</details>

<details>
<summary>Pista 2: el comando que da la evidencia</summary>

```bash
# Ver el código HTTP de tu ruta pública (solo la primera línea)
curl -sI https://$FQDN/$ALUMNO/api/health | head -1
# Ver a qué pods envía tráfico el Service
kubectl get endpointslices -l kubernetes.io/service-name=api
```

Compara la columna **ENDPOINTS** con lo que viste en el laboratorio 5.

</details>

<details>
<summary>Solución completa (despliega si la necesitas)</summary>

**Evidencia:** `HTTP/2 503` ◇ en la ruta pública, y el EndpointSlice del Service sin direcciones (`ENDPOINTS <unset>`) ◇.
**Causa:** el selector del Service busca pods con la label `app: api-web`; tus pods tienen `app: api`. El Service no encuentra ningún pod y el Ingress no tiene a quién pasar la petición.

```bash
# Comparar el selector del Service con las labels de tus pods
kubectl get service api -o yaml | grep -A1 selector
# Ver las labels de tus pods
kubectl get pods --show-labels
# Volver a tu Service bueno: el archivo manda
kubectl apply -f k8s/service.yaml
# Comprobar que el Service vuelve a tener pods detrás
kubectl get endpointslices -l kubernetes.io/service-name=api
# Comprobar la ruta pública
curl -s https://$FQDN/$ALUMNO/api/health
```

**Resultado esperado:** `app: api-web` frente a `app=api`; después, 3 direcciones en **ENDPOINTS** y `{"estado":"ok"}`. Tu web vuelve a mostrar los datos (**F5**).

</details>

> ◆ **Control del formador (min 45):** cada persona tiene las 3 filas de la tabla rellenas y su web funcionando.

> **Lo que acabas de hacer.** Has diagnosticado un fallo en el que **todo parece sano** pieza a pieza: el error está en la conexión entre dos piezas (una label). En los tres fallos la corrección ha sido la misma: volver a aplicar tu manifiesto. Por eso los manifiestos se guardan en el repositorio.

---

## El recorrido completo

> **Para qué.** Repasar de punta a punta lo que has construido en cuatro tardes y verlo en Azure, antes de llevártelo a tu equipo.

### 10. Recorre tu servicio de punta a punta

**Objetivo:** comprobar cada tramo del recorrido con un comando.
**Acción:** en la **terminal 1**:

```bash
# Tramo registro: tus imágenes en el ACR
az acr repository show-tags -n $ACR --repository $ALUMNO/api -o table
# Tramo despliegue: Deployment, pods, Service e Ingress en tu namespace
kubectl get deployment,pods,service,ingress
# Tramo configuración: ConfigMap y Secret
kubectl get configmap api-config && kubectl get secret api-secretos
# Tramo entrada HTTPS: la API por la entrada compartida
curl -s https://$FQDN/$ALUMNO/api/info
# Tramo CORS: la API solo autoriza a tu web
curl -sI -H "Origin: $SWA_URL" https://$FQDN/$ALUMNO/api/items | grep -i access-control-allow-origin
```

**Resultado esperado:** `v1` y `v2`; `api 3/3`, 3 pods, `service/api` y `ingress/api`; `api-config` y `api-secretos`; JSON con `"version":"v2"` y `"claveConfigurada":true`; y la cabecera con tu URL de Static Web Apps.

### 11. Recorre tu servicio en el Portal

**Objetivo:** ver en Azure las cuatro piezas del recorrido.
**Cuenta y ventana:** Azure, tu usuario del curso, en la **ventana privada**.
**Acción:**
1. Busca tu Static Web App `swa-alumnoNN` › **Overview**: abre su **URL** y comprueba que muestra tus datos.
2. Busca el registro (nombre `acrcurso…`) › **Services** › **Repositories** ⚠ › `alumnoNN/api`: etiquetas `v1` y `v2`.
3. Busca `aks-curso` › **Kubernetes resources** › **Workloads** ⚠ (namespace **alumnoNN**): Deployment `api` con 3/3.
4. En `aks-curso`, **Services and ingresses** ⚠: tu Service `api` y, en la pestaña **Ingresses**, tu ruta `/alumnoNN`.

**Resultado esperado:** las cuatro piezas localizadas: **Static Web Apps → ACR → AKS (Deployment) → Service e Ingress**.

> ◆ **Control del formador (min 60):** cada persona enseña su web funcionando y una de las vistas del Portal que pida el formador.

> **Lo que acabas de hacer.** Has comprobado, por línea de comandos y en el Portal, el recorrido completo del curso: **Codespace → imagen → ACR → AKS → Ingress HTTPS → Static Web Apps**.

### 12. Escribe tu pauta para un servicio de tu equipo

**Objetivo:** dejar por escrito cómo llevarías un servicio real de tu equipo por el mismo recorrido.
**Acción:**
1. En la **terminal 1**:

   ```bash
   # Copiar la pauta a la raíz de tu repositorio (la de labs/ se puede actualizar)
   cp labs/pauta-recorrido.md mi-pauta.md
   # Abrirla en el editor
   code mi-pauta.md
   ```

2. Piensa en **un** servicio de tu equipo (una API, un front, un proceso).
3. Rellena la columna **Tu servicio** de cada tramo con una frase: qué tendrías que hacer o qué ya tenéis. Si un tramo no aplica, escribe `no aplica` y por qué.
4. Guarda con **Ctrl+S**.

**Resultado esperado:** las 11 filas de la columna **Tu servicio** con contenido. La usarás en la reflexión final.

### 13. Paso opcional: choca con la cuota ◇

Si no te da tiempo, sáltalo: no hace falta para el cierre.
**Síntoma:** «Piden 8 réplicas para aguantar más carga, pero nunca pasan de 6.»

```bash
# Sembrar el fallo 4 (opcional)
./scripts/sembrar-fallo.sh 4
```

<details>
<summary>Pista 1: dónde mirar</summary>

Los pods que faltan **no existen**, así que no tienen eventos propios. ¿Quién debería haberlos creado?

</details>

<details>
<summary>Pista 2: el comando que da la evidencia</summary>

```bash
# Ver el ReplicaSet que debería crear los pods
kubectl get replicasets
# Leer sus eventos (sustituye <nombre> por el del ReplicaSet con DESIRED 8)
kubectl describe replicaset <nombre>
# Ver la cuota de tu namespace
kubectl describe resourcequota
```

</details>

<details>
<summary>Solución completa (despliega si la necesitas)</summary>

**Evidencia:** en los eventos del ReplicaSet, `FailedCreate` con `exceeded quota` ◇ (texto literal pendiente del piloto); en la cuota, `pods 6/6`.
**Causa:** la **ResourceQuota** de tu namespace limita los pods a 6. No es un fallo de los nodos: el pod ni siquiera se crea (no es `Pending`).

```bash
# Volver a tu Deployment bueno (3 réplicas)
kubectl apply -f k8s/deployment.yaml
# Comprobar que vuelven a ser 3
kubectl get deployment api
```

**Resultado esperado:** `api 3/3`.

</details>

## Ruta avanzada (opcional, si terminas antes)

1. Para cada fallo, escribe en `diagnostico.md` qué alerta o comprobación automática lo habría detectado antes que tú (por ejemplo, un `rollout status` en la canalización de despliegue).
2. Con `kubectl rollout history deployment/api`, cuenta cuántas revisiones ha dejado hoy tu Deployment y explica cuál creó cada fallo.
3. ¿Qué cambiarías en el fallo 2 para que la API no arrancara nunca con un `DATA_FILE` erróneo sin que nadie se enterara? (Pista: ¿qué hace la API hoy cuando no puede leerlo?)

---

## Cierre del laboratorio (todos, hayas hecho o no los opcionales)

> **Para qué.** Dejar tu servicio sano y tu trabajo guardado en tu repositorio.

1. En la **terminal 1**:

   ```bash
   # Comprobar el estado final: 3 réplicas sanas
   kubectl get deployment api
   # Comprobar la respuesta final por HTTPS
   curl -s https://$FQDN/$ALUMNO/api/info
   # Comprobar que la clave no está en ningún archivo antes de guardar
   git status
   ```

   **Resultado esperado:** `api 3/3`, `"version":"v2"`, y en `git status` solo `mi-pauta.md` y `diagnostico.md` (si lo creaste). Ningún archivo con claves ni tokens.
2. **No borres nada todavía:** el formador puede pedirte que enseñes tu servicio en la reflexión. La limpieza va en **Al terminar la tarde**.

> **Lo que tienes al acabar:** tu servicio completo funcionando, tu tabla de diagnóstico y tu pauta del recorrido, guardados en tu repositorio.

## Al terminar la tarde (última tarde del curso)

1. **Guarda** los archivos abiertos (**File** › **Save All**).
2. **Guarda tu trabajo en GitHub.** En la terminal:

   ```bash
   # Preparar todos tus cambios para guardarlos
   git add -A
   # Guardarlos con un mensaje
   git commit -m "Fin del curso"
   # Subirlos a tu repositorio de GitHub
   git push
   ```

   **Resultado esperado:** la última línea del `push` termina en `main -> main`. `curso.env` no se sube (está en `.gitignore`); nunca subas un token ni una contraseña.
3. **Limpia lo que has creado** (cuando lo indique el formador, tras el cierre). Es el hábito de cualquier entorno de pruebas:

   ```bash
   # Borrar tu Deployment, Service, Ingress y ConfigMap (los mismos archivos que los crearon)
   kubectl delete -f k8s/
   # Borrar tu Secret (no está en ningún archivo)
   kubectl delete secret api-secretos
   # Comprobar que tu namespace queda vacío
   kubectl get all
   ```

   **Resultado esperado:** líneas `… deleted` y `No resources found in alumnoNN namespace.` Tu namespace lo borra el formador (tu rol no puede).
4. **Para tu Codespace.** Parado no gasta horas de tu cuota gratuita de GitHub ⚠. Dos formas; usa una:
   - **Desde dentro del Codespace:** abajo a la izquierda, pulsa el botón **Codespaces: …** (con el nombre de tu Codespace).

     ![Botón Codespaces abajo a la izquierda](img/AlTerminar-1-boton-codespaces.png)

     En el menú que se abre arriba, pulsa **Stop Current Codespace**.

     ![Stop Current Codespace](img/AlTerminar-2-stop-current-codespace.png)

   - **Desde GitHub:** [github.com/codespaces](https://github.com/codespaces) › **⋯** junto a tu Codespace › **Stop codespace**.
5. **Qué pasa después del curso:**
   - **Tu repositorio de GitHub es tuyo** y se queda con todo tu trabajo (código, manifiestos, guías, pauta).
   - **Tu acceso a Azure termina:** tras la última tarde, el formador elimina tu usuario del curso, el clúster, el registro, tu Static Web App y todos los recursos. Nada de lo que desplegaste seguirá en marcha.
   - **Tu Codespace:** cuando hayas comprobado que el `push` llegó a GitHub, puedes borrarlo en [github.com/codespaces](https://github.com/codespaces) › **⋯** › **Delete**. Un Codespace parado también ocupa almacenamiento de tu cuota ⚠.

## Control de cierre

| Control de cierre | Cómo se comprueba | Pasa / No pasa |
|---|---|---|
| Fallo 1 corregido | Evidencia `ImagePullBackOff` anotada; `rollout status` termina en `successfully rolled out` | ☐ Pasa ☐ No pasa |
| Fallo 2 corregido | Línea `ERROR: no se puede leer DATA_FILE…` anotada; 3 pods con `RESTARTS 0` | ☐ Pasa ☐ No pasa |
| Fallo 3 corregido | EndpointSlice sin direcciones anotado; la ruta HTTPS devuelve `{"estado":"ok"}` | ☐ Pasa ☐ No pasa |
| Recorrido completo | Los comandos del paso 10 dan los resultados esperados y tu web muestra los datos | ☐ Pasa ☐ No pasa |
| Visto en el Portal | Las cuatro piezas del paso 11 localizadas | ☐ Pasa ☐ No pasa |
| Pauta escrita | `mi-pauta.md` con la columna **Tu servicio** rellena, subido a GitHub | ☐ Pasa ☐ No pasa |

## Reflexión y cierre del curso (15 min, en parejas y después en común)

**Dinámica de hoy: trasladar a tu equipo.** Usa tu `mi-pauta.md` para responder.

1. ¿Qué has construido en el curso y qué pieza de Azure interviene en cada tramo?
2. ¿Dónde lo has comprobado en el Portal?
3. En tu equipo, ¿cuál de los tres fallos de hoy es el más probable, cómo lo diagnosticarías y qué tramo de tu pauta harías primero el lunes que viene?

---

## Si algo falla

### Errores frecuentes

| Síntoma | Causa | Solución |
|---|---|---|
| `Forbidden` | Contexto de `kubectl` o sesión caducada | `./scripts/conectar-cluster.sh` |
| `Falta ALUMNO` o `Falta ACR` al sembrar | Terminal nueva sin variables | `source curso.env` |
| `kubectl apply -f k8s/deployment.yaml` no corrige el fallo 1 | Tu archivo también tiene `v3`, o no tiene tu registro (`ACR_LOGIN`) | Revisar la línea `image:`; si es necesario, **Punto de recuperación** |
| Tras el fallo 2, el pod sigue cayéndose | Se aplicó el ConfigMap pero falta el reinicio | `kubectl rollout restart deployment/api` |
| `k8s/configmap.yaml` tiene `SWA_URL_CURSO` | Se rellenó sin la variable `SWA_URL` | Laboratorio 7, paso 2 (exportar `SWA_URL`) y `./scripts/preparar-k8s.sh` |
| `kubectl logs --previous` dice que no hay contenedor anterior | El pod aún no se ha reiniciado | Esperar unos segundos y repetir, o `kubectl logs <nombre>` |
| La web sigue fallando tras corregir el fallo 3 | Caché del navegador | **Ctrl+Shift+R** |
| `git status` muestra un archivo con una clave | Se escribió la clave en un archivo | No hacer `commit`; borrar la línea, guardar y pedir ayuda al formador |

### Punto de recuperación

Si tus manifiestos se han estropeado y no sabes cuál es el estado bueno:

```bash
# Recuperar los manifiestos de la tarde 4 (3 réplicas, v2 y ConfigMap)
./scripts/recuperar.sh 07
# Rellenarlos con tus datos (necesita SWA_URL cargada)
./scripts/preparar-k8s.sh
# Aplicar todo tu servicio: Deployment, Service, Ingress y ConfigMap
kubectl apply -f k8s/deployment.yaml -f k8s/service.yaml -f k8s/ingress.yaml -f k8s/configmap.yaml
# Crear pods nuevos con la configuración buena
kubectl rollout restart deployment/api
```

El Secret no se recupera desde archivos (no está en ninguno): si falta, repite el paso 9 del laboratorio 7. Si tu imagen `v2` no existe en el registro, cambia en `k8s/deployment.yaml` la parte `alumnoNN/api:v2` por `curso/api:v2`, guarda y vuelve a aplicar.
