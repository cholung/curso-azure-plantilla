# Tarde 4 · Práctica: tus servicios en Azure

> **Estado:** los 7 ejercicios probados con `alumno99` el 17 dic. Tiempos pendientes de medir en clase.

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
- Cada ejercicio abre con **En la historia**, **Por qué lo hacemos** (qué te llevas) y **En tu stack** (dónde aparece en tu trabajo real). Léelos antes de los pasos.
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

## La historia de la tarde

Los 7 ejercicios siguen **una sola incidencia**, la que podría llegar a tu equipo cualquier lunes:

> Un cliente llama: en su panel, el servicio **SRV-003** sale «en revisión», pero vuestro equipo lo marcó como «activo» hace diez minutos. ¿Dónde está el problema y cómo evitamos que vuelva a pasar?

| Ejercicio | La pregunta de la incidencia | Servicio |
|---|---|---|
| 1 | Antes de investigar: ¿dónde está todo y qué puedo tocar? | Resource group, IAM |
| 2 | ¿Qué está respondiendo al cliente y en qué versión? | Container Apps |
| 3 | ¿Dónde dejo la evidencia de la incidencia? | Storage |
| 4 | ¿Quién tiene el dato viejo? (el culpable) | PostgreSQL + Redis |
| 5 | ¿Cómo entra la API en la base de datos sin contraseñas en el código? | Key Vault |
| 6 | ¿Cómo hacemos que la caché se entere sola la próxima vez? | Service Bus |
| 7 | ¿Cómo nos habríamos enterado antes que el cliente? | Log Analytics, Application Insights |
| (demo) | ¿Hay otra caché delante de todo? | Front Door |

Cada ejercicio empieza con **En la historia** (en qué punto de la incidencia estás), **Por qué lo hacemos** y **En tu stack**.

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

**En la historia.** Te llega la incidencia. Antes de tocar nada, compruebas dónde están los recursos de la aplicación y qué puedes hacer con cada uno.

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

**En la historia.** Lo primero es ver qué está respondiendo al cliente: la API, su versión y cuántas copias hay. Dejas además una huella tuya (un 404) que buscarás en el ejercicio 7.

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

**En la historia.** Guardas la evidencia de la incidencia (una nota de texto) donde el equipo pueda consultarla, y compruebas que nadie más puede tocarla.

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

**Haz:** En tu ordenador, crea un archivo de texto `prueba-alumnoNN.txt` con una línea inventada, tu nota de la incidencia (por ejemplo `SRV-003: el cliente ve «en revisión» y la base dice «activo»`). En el Portal pulsa **Upload** › **Browse for files**, elige el archivo y pulsa **Upload**.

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

**En la historia.** Encuentras al culpable: la base de datos dice «activo», la caché sigue diciendo «en revisión».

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
  PostgreSQL (la verdad):                    activo
  Redis, clave alumnoNN:items (la copia):    en revisión   · caduca en 263 s
  Lo que ve el cliente ahora:                en revisión   (lo sirve Redis: HIT)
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

**En la historia.** Para arreglarlo, la API tiene que entrar en PostgreSQL y Redis. ¿Dónde está su contraseña y quién puede verla?

**Por qué lo hacemos.** Una contraseña o una clave no debe vivir en el código, en una variable del pipeline ni en un Secret de Kubernetes (que era solo base64). Key Vault la guarda cifrada, con **versiones** y con un permiso propio para **leerla**, distinto del permiso de **cambiarla**. Hoy compruebas las dos cosas: puedes leer, no puedes cambiar.

**En tu stack.** La contraseña de PostgreSQL de vuestra API Spring, o una clave de un servicio externo, es lo que iría aquí. La app no la guarda: la **pide** con su identidad gestionada (como la Container App del ejercicio 2 pide la imagen al ACR sin contraseña). En Azure DevOps, los *variable groups* pueden enlazarse a Key Vault para que el pipeline la lea sin copiarla.

#### Paso 5.1

**Haz:** En `rg-curso-mapa`, abre **`kv-curso-mapa-7413`** › en el menú izquierdo **Objects** › **Secrets** (Secretos).

**Verás:** Un secreto: `api-clave-ejemplo`, con estado **Enabled**.

![Secrets del Key Vault: api-clave-ejemplo Enabled](img/T4-5-1-secrets-lista.png)

#### Paso 5.2

**Haz:** Haz clic en el **nombre** `api-clave-ejemplo`. Verás una lista de versiones: haz clic en la versión de **CURRENT VERSION**.

**Verás:** Primero la lista de versiones, con una sola, **Enabled**. Al abrirla, sus propiedades: fecha de creación, **Enabled: Yes** y el botón **Show Secret Value**. Si haces clic en el secreto pero no abres la versión, **Show Secret Value** no aparece.

![Versiones del secreto: CURRENT VERSION Enabled](img/T4-5-2-versiones.png)

#### Paso 5.3

**Haz:** Dentro de la versión, pulsa **Show Secret Value** (Mostrar valor del secreto).

**Verás:** `valor-sintetico-curso-2026` en el campo **Secret value**. Es un valor inventado. El botón pasa a **Hide Secret Value**. Puedes leerlo porque tienes el rol **Key Vault Secrets User**.

![Versión del secreto con el valor visible](img/T4-5-3-valor-secreto.png)

#### Paso 5.4

**Haz:** Pulsa **Close**, vuelve a la lista de versiones y pulsa **+ New Version** (Nueva versión). Escribe cualquier valor y pulsa **Create**.

**Verás:** Un error. Arriba a la derecha, una notificación «An error occurred while creating the secret», y si abres el detalle, una pantalla **Error** con **CODE: Forbidden** y «The operation is not allowed by RBAC». **Es el resultado correcto**: puedes leer, pero no escribir.

![Notificación: error al crear el secreto](img/T4-5-4-notificacion-error.png)

![Pantalla Error: Forbidden, la operación no está permitida por RBAC](img/T4-5-4-error-forbidden.png)

#### Paso 5.5

**Haz:** Dentro del secreto, abre **Access control (IAM)** en el menú izquierdo › pestaña **Check access** › **View my access**.

**Verás:** Un panel con dos filas: **Key Vault Secrets User** (alcance **Parent resource**, heredado del Key Vault) y **Reader** (heredado del grupo de recursos). Ahí está la explicación del paso 5.3 (puedes leer) y del 5.4 (no tienes un rol que escriba).

![IAM del secreto: Key Vault Secrets User y Reader heredados](img/T4-5-5-iam-secreto.png)

**Pregunta para el grupo:** en Kubernetes, el Secret estaba en base64 y lo veía quien leía el namespace. ¿Qué te da Key Vault que aquel no daba?

---

## Ejercicio 6 · Service Bus: envía y recibe mensajes (10 min)

**En la historia.** El arreglo de arquitectura: quien cambia el dato deja un aviso en una cola, y el servicio de caché lo recoge y borra la copia vieja, sin que nadie lo haga a mano.

**Por qué lo hacemos.** En el ejercicio 4 viste que, cuando un dato cambia, alguien tiene que avisar a la caché. Hacerlo «a mano» (el `DEL`) no escala: el servicio que escribe en PostgreSQL no debería conocer a todos los que dependen de ese dato. Con una **cola**, quien escribe deja un **mensaje** («`SRV-003` ha cambiado») y quien lo necesita lo recoge cuando puede. Los dos no tienen que estar vivos a la vez, y si el receptor se cae, el mensaje espera. Hoy haces los dos papeles: **enviar**, **mirar** sin consumir y **recibir** (consumir).

**En tu stack.** El mensaje `item-cambiado` de este ejercicio es lo que dispararía el `@CacheEvict` del ejercicio 4 en otro servicio, sin acoplarlos. En Spring se envía y se recibe con Spring Cloud Azure o JMS; en un pipeline o un proceso de fondo, el consumidor típico es una Azure Function o un worker en contenedor.

**La historia en 3 momentos:**

```
1. Enviar    Productor → cola-alumnoNN:  3 mensajes {"evento":"item-cambiado","id":"SRV-00x"}   (la cola tiene 3, ninguno consumido)
2. Mirar     Peek: ves los mensajes sin tocarlos (siguen 3)
3. Recibir   Receive and delete: sacas 1 de la cola (quedan 2)
```

#### Paso 6.1

**Haz:** En `rg-curso-mapa`, abre **`sb-curso-mapa-7413`** › menú izquierdo **Entities** › **Queues** (Colas). En el filtro escribe `cola-alumnoNN` (tu número) y abre tu cola.

**Verás:** 21 colas en total (una por persona); al filtrar queda la tuya, con **Active messages: 0**. Puedes ver todas porque eres Reader, pero solo puedes enviar y recibir en la tuya.

![Lista de colas filtrada por cola-alumno99: 0 mensajes activos](img/T4-6-1-colas.png)

#### Paso 6.2

**Haz:** Mira el **Overview** de tu cola.

**Verás:** **Message Counts** a 0 y, en **Settings**, estos valores: **Max delivery count 10** (cuántos intentos de entrega antes de mandarlo a **dead-letter**), **Message time to live 14 DAYS** (cuánto vive un mensaje sin recoger) y **Message lock duration 1 MINUTE** (cuánto tiempo se reserva un mensaje mientras alguien lo procesa).

![Overview de cola-alumno99: 0 mensajes y sus valores por defecto](img/T4-6-2-cola-overview.png)

#### Paso 6.3

**Haz:** En el menú izquierdo abre **Service Bus Explorer**. Si te pide autenticación, elige **Microsoft Entra ID**.

**Verás:** **Peek Mode** arriba a la izquierda, **Queue (0)** y **Dead-letter (0)**, y el texto «Peek or receive messages to view them here».

![Service Bus Explorer vacío: Queue (0) y Dead-letter (0)](img/T4-6-3-explorer-vacio.png)

#### Paso 6.4

**Haz:** Pulsa **Send messages**. En **Content type** deja **application/json**. En **Message Body** pega esto, cambiando `alumnoNN` por tu número, y pulsa **Send**:

```json
{"evento":"item-cambiado","id":"SRV-003","alumno":"alumnoNN"}
```

Repítelo dos veces más cambiando el `id` a `SRV-001` y `SRV-002`.

**Verás:** Tras cada envío, una notificación **Completed sending messages**. Después de los tres, **Queue (3)**.

![Panel Send messages con application/json y el cuerpo del mensaje](img/T4-6-4-send-panel.png)

![Notificación «Completed sending messages» y Queue (3)](img/T4-6-4-envio-ok.png)

**Qué ha pasado:** has hecho de **productor**. Los tres mensajes están guardados en la cola, esperando a que alguien los recoja.

#### Paso 6.5

**Haz:** Con **Peek Mode** activo, pulsa **Peek from start**. Haz clic en un mensaje y mira **Message Body** debajo.

**Verás:** 3 mensajes con **Sequence Number** 1, 2 y 3, **State: Active**, **Delivery Count: 0** y 61 B cada uno. El cuerpo es tu JSON. **Peek** significa «mirar sin consumir»: los mensajes siguen en la cola.

![Peek from start: 3 mensajes activos con su número de secuencia](img/T4-6-5-peek-3.png)

#### Paso 6.6

**Haz:** Vuelve a **Overview** y pulsa **Refresh**.

**Verás:** **Active: 3 MESSAGES** y, en **Metrics**, **Incoming Messages** con un pico. Peek no ha consumido nada.

![Overview con 3 mensajes activos y métricas de mensajes entrantes](img/T4-6-6-overview-3.png)

#### Paso 6.7

**Haz:** Vuelve a **Service Bus Explorer**. Abre el desplegable **Peek Mode** y elige **Receive Mode**. Pulsa **Settings** (arriba) y en **Receive mode** marca **ReceiveAndDelete** y **Number of messages to receive: 1**. Cierra el panel y pulsa **Receive messages**.

**Verás:** El modo cambia a **Receive Mode** y aparece el botón **Receive messages**. El ajuste por defecto es **PeekLock** (reservar el mensaje un minuto y confirmarlo con **Complete** cuando ya está procesado); con **ReceiveAndDelete** el mensaje se borra de la cola al recibirlo.

![Desplegable de modo: Peek Mode y Receive Mode](img/T4-6-7-modo-receive.png)

![Settings del Explorer: PeekLock y ReceiveAndDelete, número de mensajes a recibir](img/T4-6-7-settings-receive.png)

#### Paso 6.8

**Haz:** Mira el mensaje recibido y su **Message Body**.

**Verás:** El primer mensaje (**Sequence Number 1**), con su JSON, y **Queue (2)**. Has hecho de **consumidor**: lo has sacado de la cola.

![Mensaje 1 recibido con su cuerpo y Queue (2)](img/T4-6-8-recibido.png)

#### Paso 6.9

**Haz:** Vuelve a **Overview** y pulsa **Refresh**.

**Verás:** **Active: 2 MESSAGES**. Las métricas muestran los mensajes que han entrado (**Incoming Messages**) y la actividad de **Requests**.

![Overview con 2 mensajes activos tras recibir uno](img/T4-6-9-overview-2.png)

**Pregunta para el grupo:** si este mensaje lo recibiera el servicio que gestiona la caché, ¿qué haría con él?

---

## Ejercicio 7 · Observabilidad: tu petición en los logs (10 min)

**En la historia.** La pregunta del día siguiente: ¿cómo nos habríamos enterado antes que el cliente? Buscas tu huella del ejercicio 2 en los logs y ves quién vigila la API.

**Por qué lo hacemos.** Cuando algo falla, hay dos preguntas: **¿cuánto y cuándo?** (métricas: gráficas con números) y **¿qué pasó exactamente?** (logs: líneas de texto con cada petición). La API escribe una línea por petición y Azure las guarda en **Log Analytics**, donde se consultan con **KQL**. Además, **Application Insights** llama a la API cada 5 minutos desde varias regiones del mundo para avisar si deja de responder, antes de que llame un cliente.

**En tu stack.** Hoy mandáis las consultas de PostgreSQL y Redis a Elastic. Esto es el equivalente de Azure para los logs de la API: no se trata de cambiar de herramienta, sino de saber dónde mira Azure cuando algo falla. Las líneas `GET … 200` que vas a ver son las del test de disponibilidad, el mismo patrón que un *health check* de Front Door.

**La historia en 3 momentos:**

```
1. Dejar huella   Llamas a /api/alumnoNN → la API escribe «GET /api/alumnoNN 404» en su log
2. Buscarla       Log Analytics guarda esa línea (tarda 2-5 min) → la encuentras con KQL
3. Vigilar        Application Insights llama a /api/health cada 5 min desde 5 regiones → Availability
```

#### Paso 7.0 · Deja una huella reciente

**Haz:** Abre en una pestaña nueva la URL de la API con tu número (la misma del ejercicio 2) y recárgala 2 veces:

```
https://ca-curso-api.kindbay-2de83b5a.swedencentral.azurecontainerapps.io/api/alumnoNN
```

**Verás:** `{"error":"Ruta no encontrada: /api/alumnoNN"}`. La línea tarda **2-5 minutos** en llegar a Log Analytics: mientras, haz los pasos 7.1 y 7.2.

#### Paso 7.1

**Haz:** En `rg-curso-mapa`, abre **`law-curso-mapa`** › **Logs**. Cierra la ventana **Welcome to Log Analytics** y después la de **Queries hub** (con la **X**). Comprueba que arriba a la derecha pone **KQL mode**; si pone **Simple mode**, cámbialo.

**Verás:** Un editor vacío: «Type your query here».

![Ventana de bienvenida de Log Analytics: ciérrala](img/T4-7-1-bienvenida.png)

![Queries hub: ciérralo con la X](img/T4-7-1-queries-hub.png)

![Selector de modo: KQL mode](img/T4-7-1-kql-mode.png)

#### Paso 7.2 · Todas las peticiones a la API

**Haz:** Pega esta consulta en el editor y pulsa **Run**:

```kusto
// Líneas de log de la API de las últimas 24 horas que contienen /api/
ContainerAppConsoleLogs_CL
| where TimeGenerated > ago(24h)
| where Log_s has "/api/"
| project TimeGenerated, Log_s
| order by TimeGenerated desc
```

**Verás:** Muchas líneas `GET /api/health 200`, las más recientes arriba. **No las has hecho tú**: son las llamadas del test de disponibilidad (paso 7.5). Cada línea es una petición: hora, método, ruta y código de respuesta.

![Consulta KQL en el editor](img/T4-7-2-consulta.png)

![Resultados: líneas GET /api/health 200 del test de disponibilidad](img/T4-7-2-resultados.png)

#### Paso 7.3 · Encuentra tu huella

**Haz:** En la línea 4 cambia `"/api/"` por tu número, por ejemplo `"alumno07"`, y pulsa **Run**:

```kusto
// Solo las líneas que mencionan tu número
ContainerAppConsoleLogs_CL
| where TimeGenerated > ago(24h)
| where Log_s has "alumnoNN"
| project TimeGenerated, Log_s
| order by TimeGenerated desc
```

**Verás:** Tus líneas `GET /api/alumnoNN 404`, del paso 7.0 y del ejercicio 2. Si sale **No results found**, no has esperado lo suficiente: espera 2 minutos y pulsa **Run** otra vez.

![Tus líneas GET /api/alumno99 404 en Log Analytics](img/T4-7-3-tu-404.png)

#### Paso 7.4 · De log a métrica

**Haz:** Pega esta consulta y pulsa **Run**:

```kusto
// Cuántas peticiones recibe la API cada 5 minutos
ContainerAppConsoleLogs_CL
| where TimeGenerated > ago(24h)
| where Log_s has "/api/"
| summarize peticiones = count() by bin(TimeGenerated, 5m)
| order by TimeGenerated desc
```

**Verás:** Una fila cada 5 minutos con unas **5 peticiones**: las 5 regiones del test de disponibilidad. Las franjas con más de 5 son las de la clase. Pulsa la pestaña **Chart** para verlo como gráfica: acabas de convertir un log en una métrica.

![Resultado del summarize: 5 peticiones cada 5 minutos](img/T4-7-5-summarize.png)

#### Paso 7.5 · Quién vigila la API

**Haz:** Abre **`appi-curso-mapa`** › en el menú izquierdo **Investigate** › **Availability**.

**Verás:** El test **`api-health`** al 100 % y sus 5 ubicaciones (Central US, East US, North Europe, Southeast Asia, West US), con su tiempo de respuesta. A la derecha, **Successful** con el número de comprobaciones. Fíjate en que North Europe responde mucho más rápido que Southeast Asia: la API está en Suecia.

![Availability: test api-health al 100 % desde 5 regiones](img/T4-7-6-availability.png)

**Pregunta para el grupo:** el cliente dice que «a veces va lento». ¿Qué mirarías primero: la métrica o el log?

---

## Paso opcional (si vas rápido)

- **Container Apps:** en el portal de Container Apps, abre la pestaña **Metrics** del panel del paso 2.6. ¿Qué métricas puedes ver con tu rol?
- **Front Door:** **Create a resource** › busca **Front Door and CDN profiles** › **Create** › **Quick create**. Recorre las pestañas y mira qué **Origin type** admite. **No pulses Create.**
- **KQL:** cuenta cuántas peticiones de toda la clase dieron 404:

```kusto
// Peticiones con código 404 de las últimas 24 horas, de toda la clase
ContainerAppConsoleLogs_CL
| where TimeGenerated > ago(24h)
| where Log_s has " 404"
| summarize peticiones_404 = count()
```

## Errores frecuentes

| Síntoma | Causa | Qué hacer |
|---|---|---|
| Storage browser: «You do not have permissions to list the data using your user account with Microsoft Entra ID» | Estás en el container de otra persona | Abre el tuyo, `alumnoNN` |
| Storage browser no deja ver nada en tu container | Sigue intentando con la clave de la cuenta | Cambia **Authentication method** a **Microsoft Entra user account** |
| Service Bus Explorer pide una connection string | Va con claves SAS, que no tienes | Cambia la autenticación a **Microsoft Entra ID** |
| La consulta KQL no devuelve tu `404` | Los logs tardan 2-5 min en llegar, o tu petición es más antigua que la ventana de `ago(...)` | Repite el paso 7.0, espera 2 minutos y pulsa **Run**; usa `ago(24h)` |
| `cache-aside.sh`: «The access token has expired» o error de conexión | El token de Entra caduca a la hora | Vuelve a ejecutar el comando (pide uno nuevo) |
| `cache-aside.sh`: «relation "items" does not exist» | No terminaste el L6 | Ejecuta `./scripts/preparar-ej4.sh` (paso 4.0) |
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
