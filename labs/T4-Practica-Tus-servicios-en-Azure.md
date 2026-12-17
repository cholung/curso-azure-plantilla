# Tarde 4 · Práctica: tus servicios en Azure

> **Estado:** ejercicios 1-3 probados con `alumno99` (17 dic); ejercicios 4-7 sin probar. Tiempos pendientes de medir en clase.

## Objetivo

Entender, recurso a recurso, qué ofrece cada servicio que usa un equipo de desarrollo en Azure y hacer una acción real en cada uno desde el Portal: encontrar tus permisos, llamar a la API en Container Apps, subir un archivo a Storage, diagnosticar una caché desactualizada, leer un secreto de Key Vault, enviar mensajes a Service Bus y encontrar tu petición en los logs.

## Cómo se usa esta guía

Esta guía **no se hace de principio a fin**. Son **7 ejercicios independientes**, uno por bloque de la tarde, y cada uno sigue el mismo ritmo:

1. **Explicación** del formador (slides): qué es el servicio y para qué sirve.
2. **Demo** del formador en el Portal: lo ves antes de tocarlo.
3. **Práctica** tuya: el ejercicio de esta guía.
4. **Pregunta para el grupo**, en voz alta, y la respuesta en la siguiente slide.

Reglas:

- Empieza un ejercicio **solo cuando el formador lo indique**. No adelantes.
- Ningún ejercicio depende de otro. Si no terminas uno, déjalo: en el siguiente bloque empiezas de cero con el resto del grupo.
- Cada ejercicio abre con **Por qué lo hacemos** (qué te llevas) y **En tu stack** (dónde aparece en tu trabajo real). Léelos antes de los pasos.
- Las capturas son de `alumno99`. Tú verás tu número.

| Ejercicio | Bloque | Dónde | Tiempo |
|---|---|---|---|
| 1 | Organización | Portal | 5 min |
| 2 | Cómputo | Portal + navegador | 10 min |
| 3 | Storage | Portal | 5 min |
| 4 | Caché desactualizada | Codespace | 10 min |
| 5 | Key Vault | Portal | 5 min |
| 6 | Service Bus | Portal | 10 min |
| 7 | Observabilidad | Portal | 10 min |

## Prerrequisitos

- Tu usuario `alumnoNN` y el Authenticator en el móvil.
- Portal abierto en [portal.azure.com](https://portal.azure.com) con tu usuario.
- Para el ejercicio 4: tu Codespace abierto, con sesión de Azure iniciada (`az login --use-device-code`) y los archivos del curso al día: ejecuta `./scripts/actualizar-curso.sh` **dos veces seguidas** (la primera actualiza el propio script). No hace falta haber terminado el L6: el paso 4.0 lo prepara todo.

## Material de partida

Todos los recursos están en el grupo de recursos **`rg-curso-mapa`**. Los ha creado el formador. Tú no creas ni borras nada. Tienes:

| Recurso | Nombre | Lo que puedes hacer |
|---|---|---|
| Grupo de recursos | `rg-curso-mapa` | Ver todo (Reader) |
| Container App | `ca-curso-api` | Ver y llamar a su URL |
| Storage account | `stcursomapa7413` | Subir y leer archivos **solo** en el container `alumnoNN` |
| Key Vault | `kv-curso-mapa-7413` | Leer el secreto `api-clave-ejemplo` |
| Service Bus | `sb-curso-mapa-7413` | Enviar y recibir mensajes **solo** en `cola-alumnoNN` |
| Log Analytics | `law-curso-mapa` | Lanzar consultas |
| Application Insights | `appi-curso-mapa` | Ver |

En toda la guía, cambia `NN` por tu número (por ejemplo, `alumno07`).

---

## Ejercicio 1 · Organización: encuentra tus permisos (5 min)

**Por qué lo hacemos.** En Azure todo vive en un grupo de recursos, y lo que puedes hacer con cada recurso lo decide un rol asignado en **Access control (IAM)**. Hay dos tipos de permiso: los que te dejan **ver y gestionar el recurso** (plano de control, como Reader) y los que te dejan **tocar sus datos** (plano de datos, como leer un secreto). Saber dónde mirarlo te ahorra la mitad de los «no me deja» del día a día.

**En tu stack.** Los entornos que despliega vuestro pipeline de IaC en Azure DevOps (pre-producción, producción) suelen ser grupos de recursos distintos, con permisos distintos: la *service connection* del pipeline tiene un rol para desplegar y las personas, a menudo, solo Reader en producción. Las etiquetas (Tags) sirven para saber de qué entorno o equipo es cada recurso, y un bloqueo (Lock) evita borrar producción por error. Es lo mismo que viste en la tarde 1 con tu grupo de recursos y en la tarde 3 con PostgreSQL: Reader en el Portal y un permiso aparte dentro del servicio.

#### Paso 1.1

**Haz:** En el buscador superior del Portal escribe `rg-curso-mapa` y ábrelo.

**Verás:** **Overview** (Información general) con la lista de recursos del curso, en **Sweden Central** y **Global**.

![Overview de rg-curso-mapa con los recursos del curso](img/T4-1-1-rg-overview.png)

#### Paso 1.2

**Haz:** Pulsa el filtro **Type equals all** › en **Value** marca solo **Storage account** › **Apply**.

**Verás:** Queda 1 recurso: `stcursomapa7413`.

![Filtro Type: solo Storage account marcado](img/T4-1-2-filtro-tipo.png)

![Resultado del filtro: un solo recurso, stcursomapa7413](img/T4-1-3-filtro-storage.png)

#### Paso 1.3

**Haz:** Quita el filtro con la **X** del filtro.

**Verás:** Vuelven a salir todos los recursos.

#### Paso 1.4

**Haz:** En el menú izquierdo, abre **Tags** (Etiquetas).

**Verás:** `curso: azure-dev` y `tarde: 4`.

#### Paso 1.5

**Haz:** Abre **Settings** › **Locks** (Bloqueos).

**Verás:** Un bloqueo `no-borrar-curso` de tipo **Delete**.

#### Paso 1.6

**Haz:** Abre **Access control (IAM)** › pestaña **Check access** › **View my access**. **No hagas clic en el nombre del rol**: abre una pantalla de permisos técnicos que no necesitas.

**Verás:** Tus asignaciones en el grupo: **Reader**.

#### Paso 1.7

**Haz:** Abre el Key Vault `kv-curso-mapa-7413` › **Access control (IAM)** › **Check access** › **View my access**.

**Verás:** Dos filas: **Key Vault Secrets User** con alcance **This resource** y **Reader** con alcance **Resource group (Inherited)**.

![Key Vault › IAM › View my access: Key Vault Secrets User en This resource y Reader heredado del grupo](img/T4-1-6-kv-view-my-access.png)

Tienes un permiso heredado del grupo (Reader) y otro puesto directamente sobre el recurso (el rol de datos). Los demás roles de datos los encontrarás igual, en el IAM de cada recurso, en los ejercicios 3, 6 y 7.

**Pregunta para el grupo:** ¿por qué el Reader del grupo no basta para subir un archivo?

---

## Ejercicio 2 · Cómputo: la API en Container Apps (10 min)

**Por qué lo hacemos.** Container Apps ejecuta contenedores sin que gestiones un clúster: tú das la imagen, la configuración y cuántas réplicas, y Azure pone el resto (balanceo, HTTPS, escalado, revisiones). Es la opción más directa entre «una app web» (App Service) y «Kubernetes completo» (AKS).

**En tu stack.** Es la **misma imagen** `curso/api:v1` que construiste en la tarde 2 y subiste al ACR, y que en la tarde 3 ejecutaste en AKS con tres manifiestos. Aquí no hay Deployment, Service ni Ingress: los sustituyen unos campos del recurso. Una API Spring empaquetada en contenedor se despliega igual, y cada despliegue de vuestro pipeline crea una **revisión** nueva. Las **Environment variables** son donde vivirían vuestros `SPRING_PROFILES_ACTIVE` o la URL de PostgreSQL, distinta en pre y en producción.

#### Paso 2.1

**Haz:** En `rg-curso-mapa`, abre **`ca-curso-api`**.

**Verás:** **Overview** de la Container App: **Status Running** y un **Application Url**.

![Overview de ca-curso-api: Running, Application Url y entorno cae-curso-mapa](img/T4-2-1-ca-overview.png)

#### Paso 2.2

**Haz:** Copia el **Application Url** y ábrelo en una pestaña nueva añadiendo `/api/info` al final.

**Verás:** Un JSON con `"version":"v1"`, `"mensaje":"Hola desde Azure Container Apps"` y un campo `pod`.

![Respuesta de /api/info con version, mensaje y pod](img/T4-2-2-api-info.png)

#### Paso 2.3

**Haz:** Recarga la página 3 veces y fíjate en el campo `pod`.

**Verás:** `pod` es el nombre de la **réplica** (la copia de la app que te responde): `ca-curso-api--0000001-…`, donde `0000001` es la **revisión**. Con 1 réplica el valor no cambia. Lo verás otra vez en el paso 2.7.

#### Paso 2.4

**Haz:** En la misma pestaña cambia el final por `/api/alumnoNN` (tu número). Si la URL queda con `//api`, quita una barra.

**Verás:** `{"error":"Ruta no encontrada: /api/alumnoNN"}`. Es intencionado: deja una huella tuya en los logs que buscarás en el ejercicio 7.

![Respuesta de /api/alumno99: Ruta no encontrada](img/T4-2-4-api-404.png)

#### Paso 2.5

**Haz:** Vuelve a la pestaña del Portal, al **Overview** de `ca-curso-api`. Pulsa el enlace del banner azul **Now you can manage this application in the Azure Container Apps portal**. Se abre el **portal de Azure Container Apps** (`containerapps.azure.com`) en otra pestaña, con tu misma cuenta.

**Verás:** La página **Live Overview** de `ca-curso-api`: **Running · Ready for traffic** y cuatro **LIVE VITALS**: **CPU**, **Memory**, **Requests** (peticiones por segundo y latencia media) y **Replicas** (1, con **Min: 1 / Max: 2**). Debajo, **Essentials**: imagen, revisión e ingress. Los botones **Stop** y **Delete** aparecen, pero con tu rol no funcionan. No los pulses.

![Portal de Azure Container Apps: Live Overview con CPU, Memory, Requests y Replicas](img/T4-2-5-aca-live-overview.png)

#### Paso 2.6

**Haz:** Repite el paso 2.4 varias veces en la pestaña de la API y vuelve al portal de Container Apps. Después baja hasta el final de la página y pulsa **Pull up for full logs & metrics**.

**Verás:** **Requests** se actualiza solo (marca **live**). Se abre un panel con las pestañas **Logs** y **Metrics**. En **Logs** verás «Log stream error: 401» y «403»: los logs en directo necesitan permisos de escritura y tú eres Reader. Es lo esperado. El formador te los ha enseñado en la demo; tu `404` lo encontrarás en el ejercicio 7.

![Panel de logs del portal de Container Apps: Log stream error 401 y 403 con rol Reader](img/T4-2-6-aca-logs-401.png)

#### Paso 2.7

**Haz:** Vuelve a la pestaña del Portal de siempre (`portal.azure.com`), dentro de **`ca-curso-api`**: menú izquierdo, sección **App**, abre **Revisions and replicas** (Revisiones y réplicas).

**Verás:** Una revisión activa `ca-curso-api--0000001` con **Traffic** al 100 % y 1 réplica: el mismo nombre que viste en `pod`. El aviso «You do not have write permissions on this container app» es normal: eres Reader.

![Revisions and replicas: una revisión activa con el 100 % del tráfico y aviso de que no tienes permisos de escritura](img/T4-2-7-revisions.png)

#### Paso 2.8

**Haz:** Sigue dentro de **`ca-curso-api`**: sección **App** › **Containers**. Mira la pestaña **Properties** y después la pestaña **Environment variables**. No cambies nada.

**Verás:** **Properties**: registro `acrcursoazure7413.azurecr.io`, imagen `curso/api`, tag `v1`, autenticación con **Managed identity**. **Environment variables**: `APP_VERSION = v1` y `MENSAJE`. El botón **Save as a new revision** está desactivado.

![Containers › Properties: registro del ACR, imagen curso/api y tag v1](img/T4-2-8-containers-properties.png)

![Containers › Environment variables: APP_VERSION y MENSAJE](img/T4-2-8-containers-env.png)

**Pregunta para el grupo:** es la misma imagen que ejecutaste en AKS. ¿Qué no has tenido que escribir aquí?

---

## Ejercicio 3 · Storage: sube un archivo a tu container (5 min)

**Por qué lo hacemos.** Storage guarda archivos (blobs) en containers, además de colas, tablas y carpetas compartidas. Es donde una aplicación deja adjuntos, documentos, exportaciones o copias. Con Microsoft Entra, cada persona o aplicación tiene acceso solo a lo suyo, sin repartir la clave de la cuenta.

**En tu stack.** Los adjuntos y documentos de vuestra aplicación, o los ficheros que se generan en un proceso, irían aquí. Desde Spring, la aplicación accede con su identidad gestionada y un rol de datos, como la Container App del ejercicio 2 accede al ACR sin contraseña. Es el mismo modelo que PostgreSQL en la tarde 3: ves el recurso porque eres Reader, pero el contenido solo si tienes permiso sobre él.

#### Paso 3.1

**Haz:** En `rg-curso-mapa`, abre **`stcursomapa7413`** › **Storage browser** (Explorador de almacenamiento).

**Verás:** Un resumen con **Blob containers** (22), **Classic file shares**, **Queues** y **Tables**.

![Storage browser: resumen de Blob containers, Classic file shares, Tables y Queues](img/T4-3-1-storage-browser.png)

#### Paso 3.2

**Haz:** Abre **Blob containers**.

**Verás:** Una lista con `$logs` (lo crea Azure), `alumno01`… `alumno20`, `alumno99` y `ejemplo`.

![Blob containers: $logs, un container por alumno y ejemplo](img/T4-3-2-blob-containers.png)

#### Paso 3.3

**Haz:** Abre **tu** container `alumnoNN`. Comprueba que **Authentication method** dice **Microsoft Entra user account**. Si dijera **Access key**, pulsa **Switch to Microsoft Entra user account**.

**Verás:** El container vacío: **Showing all 0 items**.

#### Paso 3.4

**Haz:** En tu ordenador, crea un archivo de texto `prueba-alumnoNN.txt` con una línea inventada (por ejemplo `hola desde alumnoNN`). En el Portal pulsa **Upload** › **Browse for files**, elige el archivo y pulsa **Upload**.

**Verás:** Aparece `prueba-alumnoNN.txt` en la lista (**Block blob**, **Hot**). Si no se ve, pulsa **Refresh**.

![Upload blob con prueba-alumno99.txt seleccionado](img/T4-3-4-upload.png)

![El archivo subido en el container alumno99](img/T4-3-4-archivo-subido.png)

#### Paso 3.5

**Haz:** Marca tu archivo, pulsa los **…** de su fila › **View/edit** y mira la pestaña **Edit**. No pulses **Save**.

**Verás:** Un panel a la derecha con el contenido del archivo. Arriba, las pestañas **Overview**, **Versions**, **Snapshots** y **Generate SAS**; el menú **…** ofrece además **Download**, **Copy URL** y **Change tier**.

![Menú … del archivo con View/edit, Download, Copy URL, Change tier y Generate SAS](img/T4-3-5-view-edit-menu.png)

![Panel del blob en la pestaña Edit con el contenido del archivo](img/T4-3-5-edit.png)

#### Paso 3.6

**Haz:** Vuelve a **Blob containers** y abre el container de otra persona (por ejemplo, `alumno01`).

**Verás:** Un banner rojo: «You do not have permissions to list the data using your user account with Microsoft Entra ID». Ves el nombre del container, pero no su contenido, y no puedes subir nada.

![Container alumno01: banner rojo de falta de permisos para listar los datos](img/T4-3-6-error-otro-container.png)

**Pregunta para el grupo:** ves el nombre del container de otra persona, pero no su contenido. ¿Qué permiso te deja ver el nombre y cuál te deja leer y escribir?

---

## Ejercicio 4 · Datos: diagnostica una caché desactualizada (10 min)

**Por qué lo hacemos.** Ayer montaste una caché (cache-aside): la API busca primero en Redis y, si no está, lee PostgreSQL y guarda una copia. Hoy provocas el problema que contó vuestro CTO: **el dato cambia en la base, pero el cliente sigue viendo el viejo**. Lo importante no es el comando, es saber **en qué pieza está cada versión del dato y cuánto tiempo va a durar la mentira**.

**En tu stack.** En Spring, `@Cacheable` hace lo que hace aquí `cache-aside.sh` (leer de Redis o, si no está, de PostgreSQL y guardar la copia) y `@CacheEvict` hace lo del paso 4.5 (borrar la copia cuando el dato cambia). Si una escritura se olvida del `@CacheEvict`, o la hace otro servicio que no sabe que hay caché, pasa exactamente esto. Las consultas que enviáis a Elastic son el sitio donde verías el «después» de este diagnóstico.

**La historia en 4 momentos** (es lo que vas a provocar):

```
1. Leer      Cliente → Redis: ¿tienes items?  NO (MISS) → PostgreSQL → guarda copia en Redis 300 s
2. Cambiar   Alguien cambia SRV-003 en PostgreSQL. Redis no se entera.
3. Leer      Cliente → Redis: ¿tienes items?  SÍ (HIT)  → devuelve la copia VIEJA
4. Arreglar  Borrar la copia en Redis (@CacheEvict) → la próxima lectura vuelve a PostgreSQL
```

Todo se hace en la **terminal de tu Codespace**. Cada comando va en su caja: cópialo entero, con el comentario (la línea con `#` no se ejecuta).

#### Paso 4.0 · Preparar

**Haz:**

```bash
# Ir a la raíz del repositorio y cargar tus variables (ALUMNO=alumnoNN)
cd "$(git rev-parse --show-toplevel)" && source curso.env
```

```bash
# Dejar tus datos como al principio: crea la tabla si falta, pone SRV-003 en «en revisión» y borra la caché
./scripts/preparar-ej4.sh
```

**Verás:** `LISTO: ya puedes empezar el ejercicio 4.`

#### Paso 4.1 · Momento 1: primera lectura

**Haz:**

```bash
# Leer la lista como lo haría la API, con una caché de 300 segundos
./scripts/cache-aside.sh 300
```

**Verás:** `MISS → PostgreSQL … caduca en 299 s` y la lista, con `SRV-003` en `"en revisión"`. **Qué ha pasado:** Redis no tenía copia, se ha leído PostgreSQL y se ha guardado una copia que vivirá 300 s.

#### Paso 4.2 · Momento 2: el dato cambia en la base

**Haz:**

```bash
# Cambiar SRV-003 en PostgreSQL, como haría otra parte de la aplicación
./scripts/psql.sh -c "UPDATE items SET estado = 'activo' WHERE id = 'SRV-003';"
```

**Verás:** `UPDATE 1`. **Qué ha pasado:** la verdad ha cambiado, pero nadie ha avisado a Redis.

#### Paso 4.3 · Momento 3: el cliente vuelve a leer

**Haz:**

```bash
# Leer otra vez, igual que en el paso 4.1
./scripts/cache-aside.sh 300
```

**Verás:** `HIT → Redis` y `SRV-003` **todavía** en `"en revisión"`. **Qué ha pasado:** Redis tenía copia y la ha servido sin mirar PostgreSQL. Este es el bug que ve el cliente.

#### Paso 4.4 · Diagnosticar: ¿quién dice qué?

**Haz:**

```bash
# Comparar en una sola pantalla lo que dice PostgreSQL, lo que dice Redis y lo que ve el cliente (solo lee)
./scripts/comparar-cache.sh SRV-003
```

**Verás:** una tabla así:

```
  ¿Qué dice cada pieza sobre SRV-003?
  ------------------------------------------------------------
  PostgreSQL (la verdad):            activo
  Redis, clave alumnoNN:items (la copia): en revisión   · caduca en 263 s
  Lo que ve el cliente ahora:        en revisión   (lo sirve Redis: HIT)
  ------------------------------------------------------------
  VEREDICTO: NO COINCIDEN. El cliente verá «en revisión» durante 263 s más,
             o hasta que alguien borre la clave alumnoNN:items (eso es invalidar la caché).
```

**Qué ha pasado:** acabas de responder las tres primeras preguntas del diagnóstico de la slide: qué dice la base, qué dice la caché y cuánto le queda.

#### Paso 4.5 · Momento 4: arreglarlo

En Spring esto lo hace `@CacheEvict` al escribir. Aquí lo haces a mano.

**Haz:**

```bash
# Borrar la copia de Redis (invalidar la caché)
./scripts/redis.sh DEL "$ALUMNO:items"
```

**Verás:** `1` (se ha borrado una clave).

#### Paso 4.6 · Comprobar el arreglo

**Haz:**

```bash
# Volver a comparar: ya no debe haber copia
./scripts/comparar-cache.sh SRV-003
```

```bash
# Leer como la API: ahora debe ir a PostgreSQL y traer el dato bueno
./scripts/cache-aside.sh 300
```

**Verás:** primero `VEREDICTO: sin copia en caché`; después `MISS → PostgreSQL` con `SRV-003` en `"activo"`.

#### Paso 4.7 · Verlo en el Portal

**Haz:** en el Portal abre `redis-curso-7413` (grupo `rg-curso-datos`) › **Monitoring** › **Metrics**, métrica **Operations Per Second**, últimos 30 minutos.

**Verás:** picos en los minutos en que lanzaste los comandos: cada lectura, escritura y borrado es una operación en Redis. (Cache Hits y Cache Misses pueden salir a 0: usa Operations Per Second.)

![Redis › Metrics › Operations Per Second con picos durante el ejercicio](img/L6-p15-redis-metrics-ops.png)

#### Al terminar

```bash
# Dejar SRV-003 como estaba y borrar la caché, para que el ejercicio se pueda repetir
./scripts/preparar-ej4.sh
```

**Reto opcional (interfaz gráfica):** si ayer conectaste la extensión **PostgreSQL** de VS Code, abre `db_alumnoNN` › `items` y mira `SRV-003` antes y después del paso 4.2. Si dice «The access token has expired», genera uno nuevo y pégalo como contraseña:

```bash
# Token nuevo de Entra para PostgreSQL (caduca en unos 60 minutos)
az account get-access-token --resource-type oss-rdbms --query accessToken -o tsv
```

**Pregunta para el grupo:** las preguntas 4 y 5 de la slide (quién borra la clave, hay otra caché delante) no se responden con un comando. ¿A quién se las harías en tu equipo?

---

## Ejercicio 5 · Key Vault: lee el secreto (5 min)

#### Paso 5.1

**Haz:** En `rg-curso-mapa`, abre **`kv-curso-mapa-7413`** › **Objects** › **Secrets** (Secretos).

**Verás:** Un secreto: `api-clave-ejemplo`.

#### Paso 5.2

**Haz:** Ábrelo y pulsa la versión que aparece (**CURRENT VERSION**).

**Verás:** Detalles de la versión: fecha de creación, **Enabled: Yes**.

#### Paso 5.3

**Haz:** Pulsa **Show Secret Value** (Mostrar valor del secreto).

**Verás:** `valor-sintetico-curso-2026`. Es un valor inventado.

#### Paso 5.4

**Haz:** Vuelve atrás y pulsa **+ New Version** (Nueva versión). Escribe cualquier valor y pulsa **Create**.

**Verás:** Error de autorización: tu rol solo lee.

#### Paso 5.5

**Haz:** Abre **Access control (IAM)** › **Role assignments** del Key Vault.

**Verás:** Tu usuario con **Key Vault Secrets User**.

**Pregunta para el grupo:** en Kubernetes, el Secret estaba en base64 y lo veía quien leía el namespace. ¿Qué te da Key Vault que aquel no daba?

---

## Ejercicio 6 · Service Bus: envía y recibe mensajes (10 min)

#### Paso 6.1

**Haz:** En `rg-curso-mapa`, abre **`sb-curso-mapa-7413`** › **Entities** › **Queues** (Colas) › **`cola-alumnoNN`**.

**Verás:** **Overview** de tu cola con **Active message count: 0**.

#### Paso 6.2

**Haz:** Abre **Service Bus Explorer**. Si pide autenticación, elige **Microsoft Entra ID**.

**Verás:** Pestañas **Send messages**, **Receive messages** y **Peek messages**.

#### Paso 6.3

**Haz:** En **Send messages**, tipo de contenido **application/json**, cuerpo `{"evento":"item-cambiado","id":"SRV-003","alumno":"alumnoNN"}` y pulsa **Send**. Repítelo 3 veces cambiando el id (`SRV-001`, `SRV-002`).

**Verás:** Confirmación de envío cada vez.

#### Paso 6.4

**Haz:** Pestaña **Peek messages** (Ver mensajes) › **Peek from start**.

**Verás:** 3 mensajes en la lista.

#### Paso 6.5

**Haz:** Vuelve a **Overview** y recarga.

**Verás:** **Active message count: 3**. Peek no ha consumido nada.

#### Paso 6.6

**Haz:** **Service Bus Explorer** › **Receive messages** (Recibir mensajes): modo **Receive and delete**, 1 mensaje › **Receive**.

**Verás:** Aparece el primer mensaje (`SRV-003`).

#### Paso 6.7

**Haz:** Vuelve a **Overview** y recarga.

**Verás:** **Active message count: 2**.

**Pregunta para el grupo:** si este mensaje lo recibiera el servicio que gestiona la caché, ¿qué haría con él?

---

## Ejercicio 7 · Observabilidad: tu petición en los logs (10 min)

Los logs tardan unos minutos en llegar: tu petición del ejercicio 2 ya debería estar.

#### Paso 7.1

**Haz:** En `rg-curso-mapa`, abre **`law-curso-mapa`** › **Logs**. Cierra la ventana de consultas de ejemplo si aparece. Si se abre en **Simple mode**, cambia a **KQL mode**.

**Verás:** Un editor de consultas vacío.

#### Paso 7.2

**Haz:** Pega y pulsa **Run**:

**Verás:** Lista de líneas de log de la API, las más recientes primero.

```kusto
// Logs de la API de las últimas 2 horas que mencionan /api/
ContainerAppConsoleLogs_CL
| where TimeGenerated > ago(2h)
| where Log_s has "/api/"
| project TimeGenerated, Log_s
| order by TimeGenerated desc
```

#### Paso 7.3

**Haz:** Cambia `"/api/"` por `"alumnoNN"` (tu número) y pulsa **Run**.

**Verás:** Tus líneas `GET /api/alumnoNN 404`.

#### Paso 7.4

**Haz:** Sustituye las dos últimas líneas de la consulta por `| summarize peticiones = count() by bin(TimeGenerated, 5m)` y pulsa **Run**.

**Verás:** Una tabla con el número de peticiones cada 5 minutos.

#### Paso 7.5

**Haz:** Abre **`appi-curso-mapa`** › **Investigate** › **Availability** (Disponibilidad).

**Verás:** El test `api-health` con puntos verdes: Azure llama a la API cada 5 minutos desde varias regiones.

**Pregunta para el grupo:** el cliente dice que «a veces va lento». ¿Qué mirarías primero: la métrica o el log?

---

## Paso opcional (si vas rápido)

- **Container Apps:** en el portal de Container Apps, abre la pestaña **Metrics** del panel del paso 2.6. ¿Qué métricas puedes ver con tu rol?
- **Front Door:** **Create a resource** › busca **Front Door and CDN profiles** › **Create** › **Quick create**. Recorre las pestañas y mira qué **Origin type** admite. **No pulses Create.**
- **KQL:** cuenta cuántas peticiones de toda la clase dieron 404: `| where Log_s has " 404" | summarize count()`.

## Errores frecuentes

| Síntoma | Causa | Qué hacer |
|---|---|---|
| Storage browser: «You do not have permissions to list the data using your user account with Microsoft Entra ID» | Estás en el container de otra persona | Abre el tuyo, `alumnoNN` |
| Storage browser no deja ver nada en tu container | Sigue intentando con la clave de la cuenta | Cambia **Authentication method** a **Microsoft Entra user account** |
| Service Bus Explorer pide una connection string | Va con claves SAS, que no tienes | Cambia la autenticación a **Microsoft Entra ID** |
| La consulta KQL no devuelve nada | Los logs tardan 2-5 min, o la tabla usa la columna `Log` en vez de `Log_s` | Espera y repite; si da error de columna, cambia `Log_s` por `Log` |
| `cache-aside.sh`: «The access token has expired» o error de conexión | El token de Entra caduca a la hora | Vuelve a ejecutar el comando (pide uno nuevo) |
| `cache-aside.sh`: «relation "items" does not exist» | No terminaste el L6 | Punto de recuperación |
| Los cambios de rol no se ven | Los permisos tardan unos minutos en aplicarse | Recarga el Portal (F5) o cierra sesión y vuelve a entrar |

## Punto de recuperación

- **Ejercicios 1-3 y 5-7:** no dependen de nada anterior; solo del Portal.
- **Ejercicio 4 sin tabla `items` (o sin haber hecho el L6):** en el Codespace, con `source curso.env` y `az login` hechos:

```bash
# Actualizar los archivos del curso (dos veces: la primera actualiza el propio script)
./scripts/actualizar-curso.sh
./scripts/actualizar-curso.sh
# Crear tu tabla items si no existe, cargarla y dejar SRV-003 como al principio
./scripts/preparar-ej4.sh
```

- Si el Codespace no arranca: sigue el ejercicio 4 en la pantalla del formador y pasa al siguiente bloque con el grupo.

## Coste y limpieza

- Los recursos los ha creado el formador y los borra al terminar el curso. **Tú no borras nada.**
- Tu archivo de Storage y tus mensajes de Service Bus se borran con el grupo de recursos.
- Al terminar: deja `SRV-003` como estaba (final del ejercicio 4) y para tu Codespace (botón **Codespaces**, abajo a la izquierda › **Stop Current Codespace**).

## Control de cierre

| Criterio | Pasa | No pasa |
|---|---|---|
| Ves Reader en `rg-curso-mapa` y, en el Key Vault, Key Vault Secrets User + Reader heredado | ☐ | ☐ |
| La API de Container Apps responde, ves **Requests** y **Replicas** en el portal de Container Apps y reconoces imagen y variables en **Containers** | ☐ | ☐ |
| Tu archivo está en tu container y el de otra persona da el banner rojo de permisos | ☐ | ☐ |
| `comparar-cache.sh` ha dado **NO COINCIDEN** y, tras el `DEL`, **sin copia en caché** | ☐ | ☐ |
| Has leído el secreto y **+ New Version** te ha dado error | ☐ | ☐ |
| Tu cola tiene 2 mensajes activos tras recibir 1 | ☐ | ☐ |
| Tu consulta KQL devuelve tus líneas `GET /api/alumnoNN 404` | ☐ | ☐ |

## Reflexión (en común, todo el grupo)

1. ¿Qué has construido o tocado hoy y qué pieza de Azure interviene en cada caso?
2. ¿Dónde lo has comprobado en el Portal?
3. ¿Qué fallaría en tu equipo real (por ejemplo, una caché desactualizada o un secreto en una variable del pipeline) y cómo lo diagnosticarías?
