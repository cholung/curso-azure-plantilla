*TARDE 1 · LABORATORIO 2*

# La API en un contenedor

_La misma API que usarás toda la semana, primero ejecutada tal cual y después empaquetada en una imagen que podrás llevar al registro y al clúster._

> **Estado:** ensayado el 13 dic (cuenta alumno02, Codespace real). Tiempos orientativos.

- **Objetivo:** ejecutar la API y el front en el Codespace, construir la imagen de la API con un Dockerfile, ejecutarla con puerto y configuración por variable de entorno, leer sus logs y publicar una segunda versión.
- **Tiempo:** 75 min en un bloque continuo. Control del formador en los minutos 15, 30, 45 y 60. Después, 15 min de reflexión y cierre de la tarde.
- **Resultado:** imágenes `api:v1` y `api:v2` en el Codespace; la v2 responde en un contenedor con la configuración que tú le pasas.
- **Coste:** ninguno en Azure. Solo horas de Codespace.

> **Cómo usar esta guía.** Cada paso indica su **objetivo** y, debajo, la acción exacta y el resultado esperado. Hoy todo está abierto; a partir de mañana, en los pasos que ya sabes hacer verás solo el objetivo y una pista, con la solución plegada.

## Prerrequisitos

- Laboratorio 1 terminado: Codespace abierto y `curso.env` cargado (`source curso.env`).

## Material de partida

| Archivo | Qué es |
|---|---|
| `api/server.js` | API en Node.js sin dependencias. Rutas `/api/health`, `/api/info`, `/api/items` |
| `api/package.json` | Descripción del proyecto Node.js (sin dependencias) |
| `api/data/items.json` | 5 elementos sintéticos |
| `api/data/items-respaldo.json` | Conjunto de respaldo con 2 elementos |
| `front/` | Front estático; `config.js` define la URL de la API |
| `scripts/servir-front.js` | Sirve el front en el puerto 8080 y reenvía `/api/*` a la API del puerto 3000 |

### Configuración de la API (variables de entorno)

| Variable | Valor por defecto | Para qué |
|---|---|---|
| `PORT` | `3000` | Puerto de escucha |
| `APP_VERSION` | `v1` | Versión que devuelve `/api/info` |
| `MENSAJE` | `Hola desde la API del curso` | Texto que devuelve `/api/info` |
| `DATA_FILE` | `data/items.json` | Archivo de datos. Si no existe, la API se detiene con error |
| `CORS_ORIGIN` | `*` | Origen permitido (tarde 4) |
| `CLAVE_API` | vacío | Secreto de ejemplo (tarde 4) |

---

## De la API a la imagen

> **Para qué.** Primero verás la aplicación del curso (una API y un front) funcionando tal cual en tu Codespace. Después la empaquetarás en una **imagen de contenedor**: un paquete con el código y todo lo que necesita para ejecutarse igual en cualquier sitio. Esa imagen es lo que viajará a Azure en la tarde 2.

### 1. Ejecuta la API sin contenedor

**Objetivo:** ver la API funcionando tal cual, antes de empaquetarla.
**Acción:** en la terminal que ya tienes abierta abajo (la llamamos **terminal 1**):

```bash
# sitúate en la raíz de tu repositorio (sirve con cualquier nombre de repositorio)
cd "$(git rev-parse --show-toplevel)"
# arranca la API con Node, sin contenedor (se queda ocupando esta terminal)
node api/server.js
```

**Resultado esperado:** `API v1 escuchando en el puerto 3000 (... 5 elementos)`.

Si aparece un aviso **Open in Browser** para el puerto 3000 y lo pulsas, verás `{"error":"Ruta no encontrada: /"}`. **Es correcto**: la API no tiene página de inicio, solo responde en rutas que empiezan por `/api/`. Añade `/api/health` al final de la URL del navegador y verás `{"estado":"ok"}`.

### 2. Llama a la API

**Objetivo:** conocer las rutas de la API y lo que devuelven.
**Acción:** la terminal 1 queda ocupada por la API. Abre una segunda terminal con el botón **+** a la derecha del panel de terminal (la llamamos **terminal 2**) y ejecuta en ella. **En cada terminal nueva, empieza con `cd "$(git rev-parse --show-toplevel)"` y `source curso.env`** (las variables no pasan de una terminal a otra):

```bash
# pregunta a la API si está viva
curl -s localhost:3000/api/health; echo
# pide versión y mensaje a la API
curl -s localhost:3000/api/info; echo
# pide la lista de elementos a la API
curl -s localhost:3000/api/items; echo
```

**Resultado esperado:** `{"estado":"ok"}`, la versión `v1` con su mensaje y la lista de 5 elementos. En la terminal 1 aparece una línea de log por petición.

### 3. Abre el front

**Objetivo:** ver el front consultando la API desde el navegador.
**Acción:** en la terminal 2:

```bash
# sirve el front en el puerto 8080 (se queda ocupando esta terminal)
node scripts/servir-front.js
```

1. En el panel de abajo, pulsa la pestaña **Ports** (junto a **Terminal**).
2. En la fila del puerto **8080**, pasa el ratón por la columna **Forwarded Address** y pulsa el icono del globo (**Open in Browser**).
   Atajo: si abajo a la derecha aparece el aviso **Your application (Front) running on port 8080 is available**, pulsa **Open in Browser**; es lo mismo. **No pulses Make Public**: el puerto debe seguir siendo privado (solo tú, con tu sesión de GitHub).

   ![Aviso Open in Browser](img/L2-p03-open-in-browser.png)

3. En la página que se abre, pulsa **Consultar la API**.
**Resultado esperado:** el front muestra `Versión: v1`, el mensaje y la tabla con 5 elementos.

> ◆ **Control del formador (min 15):** el front muestra los datos de la API.

> **Lo que acabas de hacer.** Has ejecutado la aplicación del curso como lo haría cualquier desarrollador: la API con `node` y el front en el navegador, que pide los datos a la API. Funciona porque tu Codespace tiene Node instalado. El problema que resuelven los contenedores es que en otra máquina eso no está garantizado.

### 4. Detén la API y el front

**Objetivo:** liberar los puertos antes de usar el contenedor.
**Acción:** haz clic en la terminal 1 y pulsa `Ctrl+C`. Repite en la terminal 2. Las dos vuelven a mostrar el cursor.

### 5. Escribe el Dockerfile

**Objetivo:** escribir la receta de la imagen.
**Acción:** en el panel izquierdo (**Explorer**), clic derecho en la carpeta `api` › **New File…**, escribe `Dockerfile` (sin extensión) y pulsa Enter. Pega este contenido y guarda con Ctrl+S:

```dockerfile
FROM node:24-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY package.json server.js ./
COPY data ./data
ARG APP_VERSION=v1
ENV APP_VERSION=${APP_VERSION} \
    PORT=3000
EXPOSE 3000
USER node
CMD ["node", "server.js"]
```

| Línea | Qué hace |
|---|---|
| `FROM node:24-alpine` | Imagen base oficial de Node.js sobre Alpine Linux (pequeña) |
| `WORKDIR /app` | Directorio de trabajo dentro de la imagen |
| `COPY ...` | Copia solo lo que la API necesita |
| `ARG` / `ENV APP_VERSION` | La versión se fija al construir y queda como variable de entorno |
| `EXPOSE 3000` | Documenta el puerto de la API |
| `USER node` | El proceso no se ejecuta como root |
| `CMD` | Comando que arranca el contenedor |

### 6. Escribe el `.dockerignore`

**Objetivo:** dejar fuera de la imagen lo que no necesita.
**Acción:** igual que en el paso 5: en **Explorer**, clic derecho en la carpeta `api` › **New File…**, escribe `.dockerignore` (empieza por punto, sin extensión) y pulsa Enter. Pega este contenido y guarda con Ctrl+S:

```text
.git
node_modules
*.md
Dockerfile
.dockerignore
```

**Por qué:** lo que no se envía al contexto de build no puede acabar en la imagen por error y el build es más rápido.

### 7. Construye la imagen

**Objetivo:** construir la imagen api:v1.
**Acción:** en la **terminal 1** (la carpeta debe ser la raíz de tu repositorio):

```bash
# construye la imagen api:v1 con el Dockerfile de la carpeta api/
docker build -t api:v1 api/
```

**Resultado esperado:** termina sin errores; entre las últimas líneas aparece `naming to docker.io/library/api:v1` (puede seguirle `unpacking to docker.io/library/api:v1`). Ninguna línea dice `ERROR`.

### 8. Comprueba la imagen

**Objetivo:** comprobar que la imagen existe y cuánto ocupa.
**Acción:** en la **terminal 1** (la carpeta debe ser la raíz de tu repositorio):

```bash
# lista las imágenes llamadas api que tienes en el Codespace
docker images api
```

**Resultado esperado:** aparece `api` con la etiqueta `v1`.

### 8b. Mira dónde vivirá tu imagen en Azure

**Objetivo:** ver en el Portal el registro de contenedores (ACR) al que subirás esta imagen mañana.
**Cuenta y ventana:** Azure, tu usuario `alumnoNN@...`, en la ventana privada del navegador del laboratorio 1.
**Acción:**
1. En la **terminal 1** (si no recuerdas dónde estás, `cd "$(git rev-parse --show-toplevel)"` y `source curso.env`), genera el enlace directo a tu registro:

   ```bash
   # carga tus variables si esta terminal es nueva
   source curso.env
   # imprime el enlace del Portal al registro del curso
   echo "https://portal.azure.com/#@/resource$(az acr show -n $ACR --query id -o tsv)/overview"
   ```

2. Copia el enlace y ábrelo en la **ventana privada**. Si te pide sesión, entra con tu usuario del curso y el Authenticator.
3. Observa la página **Overview** del registro.

**Resultado esperado:** la página **Overview** del registro (`$ACR`), con el **Login server** (`<ACR>.azurecr.io`), el **Pricing plan** `Basic` y el grupo de recursos. Esa dirección **Login server** es la que usarás mañana para subir tu imagen. El menú **Repositories** puede mostrar carpetas distintas según quién haya subido ya algo: mañana verás aquí tu `alumnoNN/api`.

**Concepto:** el registro es **compartido** por todo el curso, como en un equipo real: cada proyecto en su carpeta (repositorio).

> ◆ **Control del formador (min 30):** todo el grupo tiene `api:v1`.

> **Lo que acabas de hacer.** Has escrito la receta (`Dockerfile`) y has construido con ella una **imagen**, `api:v1`. La imagen todavía no se está ejecutando: es el paquete, guardado en el Docker de tu Codespace. En el diagrama del curso es la caja **imagen**.
>
> **Esto, mañana en Azure:** `api:v1` sube al registro que acabas de ver en el Portal (ACR) con `docker push`.

## Ejecutar, configurar y versionar

> **Para qué.** Una imagen se ejecuta como **contenedor**. Vas a arrancar uno, pasarle configuración sin cambiar la imagen, ver sus logs y crear una segunda versión. Son las mismas operaciones que hará Azure con tu imagen a partir del miércoles.

### 9. Ejecuta el contenedor con tu configuración

**Objetivo:** arrancar un contenedor con tu propia configuración.
**Acción:** en la **terminal 1** (la carpeta debe ser la raíz de tu repositorio):

```bash
# arranca un contenedor de api:v1 en segundo plano, en el puerto 3000 y con tu mensaje
docker run -d --name api -p 3000:3000 -e MENSAJE="Hola desde el contenedor de $ALUMNO" api:v1
# lista los contenedores en marcha
docker ps
```

**Resultado esperado:** el contenedor `api` en estado `Up`, con `0.0.0.0:3000->3000/tcp`.

### 10. Llama a la API del contenedor

**Objetivo:** comprobar que el contenedor responde con tu configuración.
**Acción:** en la **terminal 1** (la carpeta debe ser la raíz de tu repositorio):

```bash
# pide versión y mensaje a la API
curl -s localhost:3000/api/info; echo
```

**Resultado esperado:** tu mensaje, `"version":"v1"` y en `pod` un identificador de 12 caracteres: es el nombre del contenedor dentro de él (lo verás cambiar en AKS).

### 11. Lee los logs

**Objetivo:** leer lo que la API escribe dentro del contenedor.
**Acción:** en la **terminal 1** (la carpeta debe ser la raíz de tu repositorio):

```bash
# muestra lo que ha escrito la API (sus logs)
docker logs api
```

**Resultado esperado:** la línea de arranque (`datos: /app/data/items.json, 5 elementos`) y una línea por cada petición.

### 12. Comprueba el usuario del proceso

**Objetivo:** confirmar que el proceso no se ejecuta como root.
**Acción:** en la **terminal 1** (la carpeta debe ser la raíz de tu repositorio):

```bash
# pregunta con qué usuario corre el proceso dentro del contenedor
docker exec api whoami
```

**Resultado esperado:** `node`, no `root`.

> ◆ **Control del formador (min 45):** `curl` devuelve el mensaje personalizado y `whoami` da `node`.

> **Lo que acabas de hacer.** La misma imagen ha arrancado como contenedor con **tu** mensaje, pasado con `-e` (variable de entorno) sin reconstruir nada. Así se configura una aplicación en contenedores: una imagen, distinta configuración por entorno. Además, el proceso no se ejecuta como administrador (`node`, no `root`).
>
> **Esto, en Azure:** el miércoles el clúster (AKS) arranca esta misma imagen; la configuración (`MENSAJE`) ya no irá en `-e`, sino en un objeto de Kubernetes (ConfigMap). Los logs que hoy lees con `docker logs` los verás con `kubectl logs` y en el Portal.

### 13. Elimina el contenedor

**Objetivo:** comprobar que borrar el contenedor no borra la imagen.
**Acción:** en la **terminal 1** (la carpeta debe ser la raíz de tu repositorio):

```bash
# para el contenedor
docker stop api
# borra el contenedor (la imagen se conserva)
docker rm api
# lista todos los contenedores, también los parados
docker ps -a
# lista las imágenes llamadas api que tienes en el Codespace
docker images api
```

**Resultado esperado:** `api` dos veces (Docker confirma que ha parado y borrado el contenedor); la tabla de `docker ps -a` sale **vacía**, solo con los títulos; y `docker images api` sigue mostrando `api:v1`. Según la versión de Docker, la tabla de imágenes muestra `SIZE` o `DISK USAGE` y `CONTENT SIZE`: es lo mismo con otro formato.

### 14. Cambia los datos de la API

**Objetivo:** cambiar los datos para que la versión 2 sea distinta.
**Acción:** en `api/data/items.json`, añade este elemento al final de la lista (atención a la coma tras el elemento anterior):

```json
  { "id": "SRV-006", "nombre": "Servicio del alumno", "equipo": "Curso Azure", "estado": "activo" }
```

### 15. Construye la versión 2

**Objetivo:** construir la imagen api:v2.
**Acción:** en la **terminal 1** (la carpeta debe ser la raíz de tu repositorio):

```bash
# construye la versión 2 pasando APP_VERSION=v2
docker build --build-arg APP_VERSION=v2 -t api:v2 api/
# lista las imágenes llamadas api que tienes en el Codespace
docker images api
```

**Resultado esperado:** aparecen `v1` y `v2`.

### 16. Ejecuta la versión 2

**Objetivo:** ejecutar la versión 2 y comprobar el cambio.
**Acción:** en la **terminal 1** (la carpeta debe ser la raíz de tu repositorio):

```bash
# arranca la versión 2 con el mismo nombre y puerto
docker run -d --name api -p 3000:3000 -e MENSAJE="Hola desde el contenedor de $ALUMNO" api:v2
# pide versión y mensaje a la API
curl -s localhost:3000/api/info; echo
# pide la lista de elementos a la API
curl -s localhost:3000/api/items; echo
```

**Resultado esperado:** `"version":"v2"` y 6 elementos.

### 17. Abre el front contra el contenedor

**Objetivo:** ver la versión 2 desde el front.
**Acción:**
1. Haz clic en la **terminal 2** (la del front, que paraste en el paso 4) y ejecuta:

   ```bash
   # sirve el front en el puerto 8080 (se queda ocupando esta terminal)
   node scripts/servir-front.js
   ```

2. Vuelve a la pestaña del navegador del puerto **8080** y recárgala (F5). Si la cerraste, ábrela otra vez desde **Ports** › puerto 8080 › globo.
3. Pulsa **Consultar la API**.
**Resultado esperado:** `Versión: v2`, tu mensaje y 6 elementos. El front no ha cambiado: solo la API que hay detrás.

> ◆ **Control del formador (min 60):** el front muestra la v2 con 6 elementos.

> **Siguiente:** si te queda tiempo, haz el paso 18 (opcional). Si no, ve directamente a **Cierre del laboratorio**.

> **Lo que acabas de hacer.** Tienes dos versiones de la imagen (`v1` y `v2`) y has comprobado que borrar un contenedor no borra su imagen. El front no ha cambiado: solo la API que hay detrás. Mañana subirás estas dos imágenes al registro de Azure (ACR), la siguiente caja del diagrama.
>
> | Hoy en tu Codespace | En Azure |
> |---|---|
> | `docker build` → imagen `api:v1` | La imagen se sube al **ACR** (martes) |
> | `docker run -e MENSAJE=...` | El clúster (**AKS**) la ejecuta, con la configuración en un **ConfigMap** (miércoles y jueves) |
> | `docker logs api` | `kubectl logs` y el Portal del clúster (miércoles) |
> | `docker rm` y la imagen sigue | El clúster borra y recrea contenedores desde la misma imagen del ACR |

### 18. Ampliación opcional (si terminas antes del minuto 75): datos de respaldo y fallo de configuración

> **Para qué.** Dos situaciones que vivirás en Azure: (1) la **misma imagen** puede arrancar con **datos o configuración distintos** sin reconstruirla (así se tiene una copia de pruebas y otra de producción); (2) cuando una configuración está mal, el contenedor **no arranca**, y la única pista está en sus **logs**. El jueves provocarás este mismo fallo en el clúster y lo diagnosticarás igual.

> **Opcional.** Si no te da tiempo antes del minuto 75, sáltalo y ve a **Cierre del laboratorio**.

**Objetivo:** cambiar el archivo de datos por configuración y ver qué pasa cuando falla.
**Dónde:** en la **terminal 1**. Está libre porque tu contenedor `api` corre en segundo plano (`-d`). No cierres ninguna terminal: la 2 sigue sirviendo el front.

1. Arranca una segunda copia de la API con el archivo de datos de respaldo, en otro puerto (3001):

   ```bash
   # arranca otra copia en el puerto 3001 con el archivo de datos de respaldo
   docker run -d --name api-respaldo -p 3001:3000 -e DATA_FILE=/app/data/items-respaldo.json api:v2
   ```

   **Resultado esperado:** una línea larga con el ID del contenedor.

2. Pide sus elementos:

   ```bash
   # pide los elementos a la copia del puerto 3001
   curl -s localhost:3001/api/items; echo
   ```

   **Resultado esperado:** 2 elementos (los de respaldo), no 6. Misma imagen, otros datos: solo ha cambiado la configuración.

3. Arranca una copia con un archivo que no existe:

   ```bash
   # arranca un contenedor con un archivo de datos que no existe: fallará a propósito
   docker run --name api-roto -e DATA_FILE=/app/data/no-existe.json api:v2
   ```

   **Resultado esperado:** la línea `ERROR: no se puede leer DATA_FILE=/app/data/no-existe.json: ENOENT...` y la terminal vuelve al cursor. Sale en pantalla porque este contenedor se ha lanzado **sin** `-d` (en primer plano). El contenedor ha fallado al arrancar y se ha detenido.

4. Lee su log para saber por qué:

   ```bash
   # lee los logs del contenedor que ha fallado para ver por qué
   docker logs api-roto
   ```

   **Resultado esperado:** el mismo `ERROR`. Docker guarda la salida de cada contenedor aunque se haya detenido: con `-d` (como en un clúster) no verías nada en pantalla y esta sería la única forma de saber qué pasó. Es el primer sitio donde se mira cuando un contenedor no arranca. Verás este mismo fallo en AKS en la tarde 4.

5. Borra las dos copias (tu contenedor `api` sigue funcionando):

   ```bash
   # borra los dos contenedores de prueba (-f: aunque estén en marcha)
   docker rm -f api-respaldo api-roto
   # lista todos los contenedores, también los parados
   docker ps -a
   ```

   **Resultado esperado:** los nombres de las dos copias borradas y, en la tabla, **solo** tu contenedor `api` en estado `Up`. `rm -f` (forzar) para y borra en un solo paso; la imagen `api:v2` no se toca.

> **Lo que acabas de hacer.** Con **una sola imagen** (`api:v2`) has arrancado tres contenedores a la vez: el tuyo (puerto 3000, 6 elementos), uno de respaldo (puerto 3001, 2 elementos) y uno roto. La diferencia entre ellos era solo la variable `DATA_FILE`. El roto no arrancó y `docker logs` te dijo exactamente por qué. Al final has borrado las dos copias: los contenedores son desechables; lo que importa es la imagen y su configuración.
>
> **Esto, en Azure:** el jueves (laboratorio 8) una configuración errónea dejará tu API sin arrancar en el clúster. Lo diagnosticarás igual: leyendo los logs (`kubectl logs` y el Portal).

---

## Cierre del laboratorio (todos, hayas hecho o no el paso 18)

> **Para qué.** Dejar el Codespace limpio y saber exactamente qué tienes: ningún contenedor en marcha y tus dos imágenes guardadas para mañana.

1. **Para el front.** Haz clic en la **terminal 2** y pulsa `Ctrl+C`. **Resultado esperado:** vuelve el cursor; la pestaña del puerto 8080 deja de responder.
2. **Borra tu contenedor.** En la **terminal 1**:

   ```bash
   # borra el contenedor api aunque esté en marcha
   docker rm -f api
   ```

   **Resultado esperado:** `api`.
3. **Comprueba qué queda.** En la **terminal 1**:

   ```bash
   # lista todos los contenedores, también los parados
   docker ps -a
   # lista las imágenes llamadas api que tienes en el Codespace
   docker images api
   ```

   **Resultado esperado:** la tabla de `docker ps -a` **vacía** (ningún contenedor) y `docker images api` con `v1` y `v2`.

> **Lo que tienes al acabar:** ningún proceso ni contenedor en marcha; dos imágenes (`api:v1`, `api:v2`) guardadas en el Docker de tu Codespace. Las imágenes **deben quedarse**: mañana las subes al registro. No generan coste en Azure.

## Al terminar la tarde

1. **Guarda** los archivos abiertos (**File** › **Save All**).
2. **Guarda tu trabajo en GitHub.** En la terminal:

   ```bash
   # prepara todos tus cambios para guardarlos
   git add -A
   # guarda los cambios con un mensaje
   git commit -m "Fin de la tarde 1"
   # sube los cambios a tu repositorio de GitHub
   git push
   ```

   **Resultado esperado:** la última línea del `push` termina en `main -> main`. `curso.env` no se sube (está en `.gitignore`); nunca subas un token ni una contraseña.
3. **Para tu Codespace.** Parado no gasta horas de tu cuota gratuita de GitHub. Dos formas; usa una:
   - **Desde dentro del Codespace:** abajo a la izquierda, pulsa el botón **Codespaces: …** (con el nombre de tu Codespace).

     ![Botón Codespaces abajo a la izquierda](img/AlTerminar-1-boton-codespaces.png)

     En el menú que se abre arriba, pulsa **Stop Current Codespace**.

     ![Stop Current Codespace](img/AlTerminar-2-stop-current-codespace.png)

   - **Desde GitHub:** [github.com/codespaces](https://github.com/codespaces) › **⋯** junto a tu Codespace › **Stop codespace**.
4. **Mañana vuelve al mismo Codespace:** [github.com/codespaces](https://github.com/codespaces) › pulsa su nombre. **No crees uno nuevo**: empezarías sin tus archivos ni tus imágenes.
5. **Al reabrirlo**, en la terminal:

   ```bash
   # carga tus variables en esta terminal (hay que repetirlo en cada terminal nueva)
   source curso.env
   ```

   Si un comando `az` da error de sesión, vuelve a iniciar sesión como en el paso 5 del laboratorio 1.
6. **El clúster del curso** lo para el formador cada tarde y lo arranca antes de la siguiente. No tienes que hacer nada: lo que despliegues en él vuelve a arrancar solo.

Detalle de qué se conserva y qué no: laboratorio 1, sección **Tu Codespace: qué se conserva y cómo volver**.

## Control de cierre

| Control de cierre | Cómo se comprueba | Pasa / No pasa |
|---|---|---|
| La API responde sin contenedor | `curl localhost:3000/api/health` = `{"estado":"ok"}` con `node api/server.js` | ☐ Pasa ☐ No pasa |
| Imagen construida con Dockerfile propio | `api/Dockerfile` y `api/.dockerignore` existen; `docker images api` muestra `v1` | ☐ Pasa ☐ No pasa |
| Registro localizado en el Portal | La persona muestra **Repositories** del ACR del curso con su usuario | ☐ Pasa ☐ No pasa |
| Configuración por variable de entorno | `/api/info` devuelve el `MENSAJE` pasado con `-e` | ☐ Pasa ☐ No pasa |
| Logs leídos | `docker logs api` muestra arranque y peticiones | ☐ Pasa ☐ No pasa |
| Proceso sin privilegios | `docker exec api whoami` = `node` | ☐ Pasa ☐ No pasa |
| La imagen sobrevive al contenedor | Tras `docker rm api`, `api:v1` sigue en `docker images` | ☐ Pasa ☐ No pasa |
| Versión 2 publicada | `/api/info` = `v2` y `/api/items` devuelve 6 elementos; el front lo muestra | ☐ Pasa ☐ No pasa |

## Reflexión y cierre (15 min, en parejas y después en común)

1. ¿Qué has construido y qué pieza del recorrido de la semana es (imagen, contenedor, etiqueta)?
2. ¿Dónde has visto en el Portal el registro al que subirá tu imagen (paso 8b) y qué esperas ver ahí mañana?
3. En tu equipo real, ¿qué fallaría si una configuración (URL, contraseña) estuviera dentro de la imagen, y cómo lo diagnosticarías?

_Anticipo de la tarde 2: esta misma imagen sube al registro de Azure (ACR) y el front se publica en una URL pública._

---

## Si algo falla

### Errores frecuentes

| Síntoma | Causa | Solución |
|---|---|---|
| `EADDRINUSE: address already in use :::3000` | La API del paso 1 sigue en marcha | `Ctrl+C` en la terminal 1 |
| `Bind for 0.0.0.0:3000 failed: port is already allocated` | Hay otro contenedor en el puerto 3000 | `docker rm -f api` |
| `Conflict. The container name "/api" is already in use` | Contenedor anterior sin borrar | `docker rm -f api` |
| `failed to read dockerfile` | Dockerfile fuera de `api/` o con otro nombre | Debe ser `api/Dockerfile` |
| `Cannot connect to the Docker daemon` | Docker aún arrancando en el Codespace | Esperar 1 min; si sigue, **Rebuild Container** |
| El contenedor se detiene al arrancar | JSON mal formado en `items.json` (paso 14) | `docker logs api`; revisar la coma |
| El front muestra `No se pudo conectar con la API` | La API no está en el puerto 3000 | `docker ps`; repetir paso 16 |

### Punto de recuperación

Si no tienes Dockerfile o el build falla:

```bash
# copia los archivos de recuperación del laboratorio 2
./scripts/recuperar.sh 02
# construye la imagen api:v1 con el Dockerfile de la carpeta api/
docker build -t api:v1 api/
# construye la versión 2 pasando APP_VERSION=v2
docker build --build-arg APP_VERSION=v2 -t api:v2 api/
```

Así continúas desde el paso 9. La tarde 2 sube estas imágenes al registro: si mañana no las tienes, el formador tiene copias en el registro del curso (`curso/api:v1` y `v2`).

