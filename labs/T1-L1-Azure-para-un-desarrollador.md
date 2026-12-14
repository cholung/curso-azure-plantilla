*TARDE 1 · LABORATORIO 1*

# Azure para un desarrollador

_Antes de desplegar nada, sitúate: en qué suscripción estás, cuál es tu grupo de recursos, qué puedes hacer y qué no, y cuánto cuesta lo que vamos a usar._

> **Estado:** ensayado el 13 dic (cuenta alumno02, Codespace real). Tiempos orientativos.

- **Objetivo:** iniciar sesión en Azure desde el Codespace, identificar tu grupo de recursos y tus permisos, comprobar un límite de acceso y estimar el coste del entorno del curso.
- **Tiempo:** 75 min en un bloque continuo. El formador revisa el avance en los minutos 15, 30, 45 y 60. Después, 10 min de reflexión.
- **Resultado:** sesión de Azure activa en el Codespace, tu grupo de recursos etiquetado, tus roles identificados y acceso comprobado a tu namespace del clúster.
- **Coste:** ninguno. Este laboratorio no crea recursos.

> **Cómo usar esta guía.** Cada paso indica su **objetivo** y, debajo, la acción exacta y el resultado esperado. Hoy todo está abierto; a partir de mañana, en los pasos que ya sabes hacer verás solo el objetivo y una pista, con la solución plegada.

## Prerrequisitos

| Elemento | Quién lo prepara |
|---|---|
| Cuenta de GitHub personal | Alumno, antes de la clase |
| Móvil con Microsoft Authenticator (u otra app de códigos TOTP) | Alumno, antes de la clase |
| Usuario de Azure `alumnoNN@<dominio>` y contraseña inicial | Formador (tarjeta individual) |
| Grupo de recursos `rg-curso-alumnoNN` con rol Contributor | Formador |
| Namespace `alumnoNN` en el clúster compartido | Formador |
| Valores comunes de `curso.env` (región, ACR, clúster) | Ya vienen en `curso.env.example` |

> **Dos cuentas distintas.** **GitHub** (tu cuenta personal): para tu repositorio y tu Codespace (pasos 1 y 2). **Azure** (`alumnoNN@...`, de tu tarjeta): para todo lo de Azure, desde el paso 5. Nunca mezcles: Azure siempre en una ventana privada del navegador.

## Material de partida

| Archivo | Qué es |
|---|---|
| `curso.env.example` | Plantilla de variables del curso |
| `scripts/comprobar-entorno.sh` | Comprueba que el Codespace tiene todas las herramientas |
| `scripts/conectar-cluster.sh` | Prepara el acceso a tu namespace del clúster |

---

## Tu sitio en Azure

> **Para qué.** Vas a preparar tu puesto de trabajo (el Codespace: un ordenador en la nube con todo instalado, igual para todo el grupo) y a entrar en Azure con tu usuario del curso. Después mirarás tu **grupo de recursos**: la carpeta de Azure donde irá todo lo que crees en el curso.

### 1. Crea tu repositorio desde la plantilla

**Objetivo:** tener tu propia copia del repositorio del curso.
**Cuenta:** GitHub, tu cuenta personal, en tu navegador habitual.
**Acción:**
1. Abre el enlace del repositorio del curso que proyecta el formador.
2. Pulsa el botón verde **Use this template** (arriba a la derecha) › **Create a new repository**.

   ![Use this template › Create a new repository](img/L1-p01-use-this-template.png)
3. **Owner:** tu cuenta. **Repository name:** `curso-azure`. **Choose visibility:** Private. Deja el resto (por ejemplo, **Choose hash algorithm**) como está.

   ![Owner y Repository name](img/L1-p01-crear-repo.png)
4. Pulsa **Create repository**. No elijas **Open in a codespace**: no crearía tu repositorio.

**Resultado esperado:** estás en `https://github.com/<tu-usuario>/curso-azure`, con las carpetas `api`, `front`, `labs` y `scripts`.

### 2. Abre el Codespace

**Objetivo:** tener un puesto de trabajo con todas las herramientas ya instaladas.
**Cuenta:** GitHub, la misma del paso 1.
**Acción:** en la página de tu repositorio `curso-azure`, pulsa el botón verde **Code** › pestaña **Codespaces** › **Create codespace on main**. No cierres la pestaña mientras se crea.
Si aparece **Do you trust the authors of the files in this folder?**, pulsa **Trust Folder & Continue** (sin eso, la terminal no se abre).

![Trust Folder & Continue](img/L1-p02-trust-folder.png)

Abre esta guía dentro del Codespace: en el panel izquierdo, `labs` › clic derecho en este archivo › **Open Preview**.
**Resultado esperado:** VS Code en el navegador con una terminal abierta abajo, en `/workspaces/curso-azure`. La primera vez tarda unos 5 min (medido en el ensayo). Si la terminal no aparece: menú ☰ › **Terminal** › **New Terminal**.

### 3. Crea tu archivo de variables

**Objetivo:** guardar tus datos del curso (alumno, grupo, registro, clúster) en un solo archivo.
**Acción:**

```bash
# copia la plantilla de variables a tu archivo personal
cp curso.env.example curso.env
# abre tu archivo en el editor para cambiar ALUMNO
code curso.env
```

Se abre `curso.env` en el editor. En la línea `export ALUMNO=alumnoNN`, cambia `NN` por el número de tu tarjeta (por ejemplo, `alumno07`). No cambies nada más. Guarda con Ctrl+S.

**Resultado esperado:** `grep ALUMNO= curso.env` muestra tu número.

### 4. Carga las variables y comprueba el entorno

**Objetivo:** cargar esas variables en la terminal y confirmar que las herramientas responden.
**Acción:**

```bash
# carga tus variables en esta terminal (hay que repetirlo en cada terminal nueva)
source curso.env
# comprueba que las herramientas y tus variables están listas
./scripts/comprobar-entorno.sh
```

**Resultado esperado:** todas las líneas en `OK` y la última dice `ENTORNO OK`.

> Cada vez que abras una terminal nueva, ejecuta `source curso.env`.

### 5. Inicia sesión en Azure

**Objetivo:** abrir sesión en Azure con tu usuario del curso.
**Acción:**

```bash
# inicia sesión en Azure con un código que pegas en el navegador
az login --use-device-code
```

**Cuenta:** desde aquí, Azure con tu usuario del curso (`alumnoNN@...`), no con una cuenta personal de Microsoft.

1. La terminal muestra un enlace (`https://microsoft.com/devicelogin`) y un código de 9 caracteres.
2. Abre una **ventana privada** del navegador (Ctrl+Mayús+N en Chrome y Edge) y pega allí el enlace.
3. Pega el código y pulsa **Next**.
4. Escribe tu usuario `alumnoNN@...` y la contraseña inicial de tu tarjeta.
5. Te pedirá cambiar la contraseña: escribe una nueva y apúntala.
6. Si pregunta si intentas iniciar sesión en **Microsoft Azure CLI**, pulsa **Continue**.
7. Vuelve a la pestaña del Codespace. Si la terminal pide elegir suscripción, pulsa Enter.

**Resultado esperado:** la terminal muestra la suscripción del curso.

### 6. Comprueba la suscripción activa

**Objetivo:** confirmar en qué suscripción y con qué usuario trabajas antes de tocar nada.
**Acción:**

```bash
# muestra con qué suscripción, tenant y usuario estás trabajando
az account show --query "{suscripcion:name, id:id, tenant:tenantId, usuario:user.name}" -o table
```

**Resultado esperado:** la suscripción del curso y tu usuario.

> ◆ **Control del formador (min 15):** todo el grupo tiene `ENTORNO OK` y `az account show` responde.

> **Lo que acabas de hacer.** Tienes un puesto de trabajo en la nube (Codespace) con las herramientas del curso, y la terminal tiene sesión abierta en Azure con tu usuario. A partir de aquí, cada comando `az` actúa en Azure en tu nombre. En el diagrama del curso, es la primera caja: **Codespace**.

### 7. Consulta tu grupo de recursos

**Objetivo:** ver tu grupo de recursos y sus etiquetas desde la CLI.
**Acción:**

```bash
# muestra tu grupo de recursos en forma de tabla
az group show -n $RG -o table
# muestra solo las etiquetas (tags) de tu grupo
az group show -n $RG --query tags
```

**Resultado esperado:** el grupo existe en la región `$LOC` y tiene las etiquetas `proyecto`, `entorno` y `alumno`.

### 8. Añade una etiqueta de propietario

**Objetivo:** modificar un recurso que es tuyo y ver el efecto.
**Acción:**

```bash
# guarda en RG_ID el identificador completo de tu grupo
RG_ID=$(az group show -n $RG --query id -o tsv)
# añade dos etiquetas a tu grupo sin borrar las que ya tiene (Merge)
az tag update --resource-id $RG_ID --operation Merge --tags propietario=$ALUMNO laboratorio=l1
# muestra solo las etiquetas (tags) de tu grupo
az group show -n $RG --query tags
```

**Resultado esperado:** las etiquetas anteriores siguen y aparecen `propietario` y `laboratorio`.

### 9. Verifica en el Portal

**Objetivo:** comprobar en el Portal lo que has hecho por CLI.
**Cuenta:** Azure, tu usuario del curso, en la misma ventana privada del paso 5.
**Acción:**
1. Abre [portal.azure.com](https://portal.azure.com).
2. La primera vez, el Portal exige registrar la verificación en dos pasos (pantalla **Install Microsoft Authenticator**): instala la app en el móvil, pulsa **Next** y escanea el código QR. Sin la app de Microsoft: **Set up a different authentication app** y usa otra app de códigos.

   ![Install Microsoft Authenticator](img/L1-p09-authenticator.png)
3. Ve a **Resource groups** › `rg-curso-alumnoNN` › **Tags**. Solo verás tu grupo:

   ![Resource groups: solo el grupo propio](img/L1-p09-resource-groups.png)
4. En tu grupo, menú izquierdo › **Activity log**: verás tu cambio de etiquetas (lo has hecho tú) y la asignación de roles (la hizo el formador). Lo usarás en la pregunta 3 de la reflexión.

   ![Activity log del grupo de recursos](img/L1-p09-activity-log.png)
**Resultado esperado:** las mismas etiquetas que en la CLI.

> ◆ **Control del formador (min 30):** las etiquetas `propietario` y `laboratorio` se ven en CLI y en Portal.

> **Lo que acabas de hacer.** Has leído y modificado un recurso de Azure (tu grupo de recursos) de dos formas: con la CLI y en el Portal. Es lo mismo visto desde dos sitios: lo que cambias en uno aparece en el otro. Las etiquetas sirven en un equipo real para saber de quién es cada cosa y a qué proyecto se cobra.

## Qué puedes hacer y qué no

> **Para qué.** En Azure no basta con tener usuario: lo que puedes hacer depende de tus **roles** y de su **ámbito** (sobre qué recurso se aplican). Vas a ver los tuyos y a comprobar que fuera de tu ámbito Azure te dice que no. Los errores de estos pasos son el resultado esperado.

### 10. Identifícate

**Objetivo:** obtener el identificador de tu usuario, que necesitas para consultar tus roles.
**Acción:**

```bash
# muestra quién eres para Azure: nombre, usuario e id
az ad signed-in-user show --query "{nombre:displayName, upn:userPrincipalName, id:id}" -o table
```

### 11. Lista tus roles

**Objetivo:** ver qué roles tienes y sobre qué ámbitos.
**Acción:**

Tus roles están en cuatro ámbitos: tu grupo, el registro, el clúster y tu namespace. Se consultan uno a uno.

```bash
# guarda tu id de usuario en ME
ME=$(az ad signed-in-user show --query id -o tsv)
# guarda en RG_ID el identificador completo de tu grupo
RG_ID=$(az group show -n $RG --query id -o tsv)
# guarda el id del registro de imágenes del curso
ACR_ID=$(az acr show -g $AKS_RG -n $ACR --query id -o tsv)
# guarda el id del clúster del curso
AKS_ID=$(az aks show -g $AKS_RG -n $AKS --query id -o tsv)
# para cada ámbito (grupo, registro, clúster, tu namespace), lista tus roles
for S in "$RG_ID" "$ACR_ID" "$AKS_ID" "$AKS_ID/namespaces/$ALUMNO"; do
  az role assignment list --assignee $ME --scope "$S" --query "[].{rol:roleDefinitionName, ambito:scope}" -o table
done
```

**Resultado esperado:** al menos un rol en cada uno de los cuatro ámbitos, los mismos de la tabla de roles de la explicación. Si algún ámbito da error de permisos, compruébalo en el Portal: abre ese recurso › **Access control (IAM)** › **Check access** › **View my access**.

### 12. Comprueba un límite: crear un grupo de recursos

**Objetivo:** comprobar que tu rol no te deja crear recursos fuera de tu ámbito.
**Acción:**

```bash
# intenta crear un grupo nuevo: debe fallar (no tienes permiso)
az group create -n rg-prueba-$ALUMNO -l $LOC
```

**Resultado esperado:** error `AuthorizationFailed`. Tu rol Contributor está limitado a tu grupo: no puedes crear grupos en la suscripción.

### 13. Comprueba un límite: el grupo de otra persona

**Objetivo:** comprobar que no puedes ver el grupo de otra persona.
**Acción:** sustituye `XX` por el número de un compañero.

```bash
# intenta ver el grupo de otra persona: debe fallar
az group show -n rg-curso-alumnoXX
```

**Resultado esperado:** error (`AuthorizationFailed` o `ResourceGroupNotFound`). No ves recursos fuera de tu ámbito.

> ◆ **Control del formador (min 45):** cada persona ha visto sus roles y los dos límites dan error.

> **Lo que acabas de hacer.** Has comprobado que tienes permisos en tu grupo, en el registro de imágenes y en el clúster, y que fuera de ahí Azure responde `AuthorizationFailed`. Es el mismo modelo que tendrás en tu empresa: cada persona con lo justo para su trabajo. Cuando algo «no funciona» en Azure, lo primero es mirar rol y ámbito.

## Anticipo de la tarde 3

> **Para qué.** El miércoles tu API se ejecutará en un **clúster de Kubernetes** compartido por todo el grupo (la caja **AKS** del diagrama del curso). Hoy no vas a usarlo: solo compruebas que tienes la llave de tu espacio dentro de él (tu **namespace**, que se llama como tú) y cuánto cuesta tenerlo encendido. Qué es un clúster y un namespace se explica el miércoles; no necesitas más ahora.


### 14. Comprueba que tienes la llave de tu espacio en el clúster

**Objetivo:** conectar kubectl a tu namespace y comprobar qué puedes hacer en él.
Lo usarás en la tarde 3. Lo comprobamos hoy para detectar a tiempo cualquier problema de acceso.

**Acción:**

```bash
# descarga el acceso al clúster y lo apunta a tu namespace
./scripts/conectar-cluster.sh
# ¿puedo crear despliegues en mi namespace? (esperado: yes)
kubectl auth can-i create deployments -n $ALUMNO
# ¿y en el namespace default? (esperado: no)
kubectl auth can-i create deployments -n default
```

El script descarga las credenciales del clúster y las prepara para tu sesión de Azure.

**Resultado esperado:** `kubectl conectado a aks-curso, namespace por defecto: alumnoNN`, después `yes` en tu namespace y `no - User does not have access to the resource in Azure...` en `default` (es el «no» esperado: tu rol solo cubre tu namespace).

### 15. ¿Cuánto cuesta el clúster y por qué se apaga cada noche?

**Objetivo:** estimar cuánto cuesta el entorno y cuánto se ahorra parando el clúster.
**Acción:** la calculadora es una web pública, no está dentro del Portal ni necesita iniciar sesión.
1. Abre en una pestaña nueva [azure.microsoft.com/pricing/calculator](https://azure.microsoft.com/pricing/calculator/) (no la busques en el buscador del Portal: no la encuentra, como se ve aquí).

   ![El buscador del Portal no encuentra la calculadora](img/L1-p15-NO-buscar-en-portal.png)
2. En el buscador de productos de la calculadora, escribe `Kubernetes` y pulsa **Azure Kubernetes Service (AKS)**. Baja hasta la estimación añadida.
3. **Region:** Sweden Central (el valor de `$LOC`). **Tier:** Standard. **Options:** No SLA (free, non-production), que corresponde al plano de control gratuito del clúster del curso.

   ![Region, Tier y Options](img/L1-p15-calculadora-tier.png)
4. En **INSTANCE**, escribe solo `D2s v5` y elige la opción `D2s v5: 2 vCPUs, 8 GB RAM...`.
5. En el campo del número de máquinas (nodos), que está aparte, pon `3`.

   ![Instancia D2s v5 y número de nodos](img/L1-p15-calculadora-nodos.png)
6. Baja hasta el total estimado del mes:

   ![Total estimado](img/L1-p15-calculadora-total.png)
Anota en un archivo `notas-l1.md`:
- Coste de los nodos con 730 h (un mes encendido).
- Coste con 16 h de clase (las 4 tardes; el clúster real estará algo más por la preparación y el ensayo).

**Resultado esperado:** dos cifras en `notas-l1.md`. La diferencia explica por qué el clúster se detiene cada noche.

> ◆ **Control del formador (min 60):** `kubectl auth can-i` da `yes`/`no` y las dos cifras de coste están anotadas. El formador muestra Cost analysis con los datos reales del ensayo (los datos de coste tardan entre 8 y 72 h en aparecer).

> **Lo que acabas de hacer.** Tienes acceso solo a tu espacio del clúster (`yes` en el tuyo, `no` en el de otros) y sabes que un clúster encendido todo el mes cuesta unas 45 veces más que encendido solo en clase. Por eso el formador lo para al acabar cada tarde. El miércoles empezarás justo aquí.

---

## Errores frecuentes

| Síntoma | Causa | Solución |
|---|---|---|
| `comprobar-entorno.sh` marca `FALTA curso.env` | No se ha copiado la plantilla | Paso 3 |
| Variables vacías en los comandos (`-n` sin valor) | Terminal nueva sin `source curso.env` | `source curso.env` |
| La página del código inicia sesión con tu cuenta de empresa | El navegador ya tiene una sesión de Microsoft abierta | Abre la URL del código en una ventana de incógnito |
| El Portal pide **Install Microsoft Authenticator** | Azure exige verificación en dos pasos para el Portal | Completar el registro (paso 9); sin la app de Microsoft, **Set up a different authentication app**; si se bloquea, avisar al formador |
| `az login` no muestra ninguna suscripción | El usuario solo tiene roles en recursos concretos | `az login --use-device-code --allow-no-subscriptions` y avisar al formador |
| `az login` abre la suscripción equivocada | Varias suscripciones visibles | `az account set --subscription <id del curso>` |
| `az role assignment list` devuelve error de permisos en un ámbito | Falta lectura en ese ámbito | Usar **View my access** en ese recurso (paso 11) y avisar al formador |
| `kubectl` pide iniciar sesión en el navegador | Credenciales sin preparar | Repetir `./scripts/conectar-cluster.sh` |
| `kubectl auth can-i` da `no` en tu namespace | Rol aún no propagado o namespace mal escrito | Esperar 2 min y repetir; comprobar `echo $ALUMNO` |

## Punto de recuperación

Si en el minuto 30 no tienes sesión de Azure: el formador revisa tu usuario y tus roles. Mientras tanto, sigue en el Portal con los pasos de roles y coste. Los límites y el acceso al clúster se repiten al inicio del laboratorio 2.

## Limpieza

Nada que limpiar. Las etiquetas añadidas se quedan en tu grupo.

## Tu Codespace: qué se conserva y cómo volver

- **Se para solo** tras 30 min sin uso. Al acabar la tarde, páralo tú: [github.com/codespaces](https://github.com/codespaces) › **⋯** junto a tu Codespace › **Stop codespace**.
- **Mientras esté parado no consume** horas de tu cuota gratuita de GitHub (sí ocupa algo de almacenamiento).
- **Se conserva:** tus archivos (`curso.env`, `notas-l1.md`, cambios en el código) y las imágenes de Docker que construyas en el laboratorio 2.
- **No se conserva:** la terminal y sus variables. Al volver, ejecuta `source curso.env`. La sesión de Azure suele seguir abierta; si un comando `az` da error de sesión, repite el paso 5.
- **Mañana, vuelve al mismo Codespace:** [github.com/codespaces](https://github.com/codespaces) › pulsa el nombre de tu Codespace de `curso-azure`. **No crees uno nuevo**: empezarías sin tus archivos ni tus imágenes.
- **Al empezar cada tarde** (desde el martes): `./scripts/actualizar-curso.sh` y después `source curso.env`. Trae las guías nuevas sin tocar tu código ni tu `curso.env`.
- **Si lo borraste por error:** crea uno nuevo desde tu repositorio (paso 2): tu trabajo está ahí si hiciste `git push` al terminar la tarde, repite los pasos 3 a 5 y usa el punto de recuperación de cada laboratorio.
- **El clúster** del curso lo para el formador al acabar cada tarde. Lo que despliegues en él a partir del miércoles no se pierde: vuelve a arrancar solo cuando se enciende.

## Control de cierre

| Control de cierre | Cómo se comprueba | Pasa / No pasa |
|---|---|---|
| Sesión de Azure activa en el Codespace | `az account show` muestra la suscripción del curso y tu usuario | ☐ Pasa ☐ No pasa |
| Grupo de recursos etiquetado | `propietario` y `laboratorio` visibles en CLI y en **Tags** del Portal | ☐ Pasa ☐ No pasa |
| Roles identificados | La persona muestra al menos un rol en cada uno de los 4 ámbitos (grupo, registro, clúster, namespace) y explica para qué sirven dos de ellos | ☐ Pasa ☐ No pasa |
| Límite de permisos comprobado | `az group create` fuera de tu grupo falla con `AuthorizationFailed` | ☐ Pasa ☐ No pasa |
| Acceso al namespace | `kubectl auth can-i create deployments -n $ALUMNO` = `yes`; en `default` = `no` | ☐ Pasa ☐ No pasa |
| Coste estimado | Dos cifras (730 h y 16 h de clase) anotadas en `notas-l1.md` | ☐ Pasa ☐ No pasa |

## Reflexión (10 min, en parejas y después en común)

1. ¿Qué has construido o comprobado y qué pieza de Azure interviene (suscripción, grupo de recursos, rol)?
2. ¿Dónde lo has comprobado en el Portal?
3. En tu equipo real, ¿qué fallaría si alguien tuviera el rol equivocado o el ámbito demasiado amplio, y cómo lo diagnosticarías?

_Enlace con la explicación siguiente: tienes tu sitio y tus permisos; ahora falta algo que desplegar en él: tu API empaquetada en un contenedor._
