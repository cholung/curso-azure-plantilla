# Curso Azure para equipos de desarrollo · Repositorio del alumno

Aplicación del curso: una API mínima (`api/`) y un front estático (`front/`). La misma aplicación recorre los 8 laboratorios.

## Primeros pasos

1. Crea tu copia: botón **Use this template** › **Create a new repository**, en tu cuenta de GitHub.
2. Abre tu copia en un Codespace: **Code** › **Codespaces** › **Create codespace on main**.
3. En la terminal del Codespace:

```bash
cp curso.env.example curso.env   # cambia alumnoNN por el número de tu tarjeta
source curso.env
./scripts/comprobar-entorno.sh
```

**Al empezar cada tarde** (desde el martes), trae las guías nuevas sin tocar tu código ni tu `curso.env`:

```bash
./scripts/actualizar-curso.sh
source curso.env
```

## Estructura

| Carpeta | Contenido |
|---|---|
| `api/` | API en Node.js sin dependencias (`/api/health`, `/api/info`, `/api/items`) |
| `front/` | Front estático (HTML y JavaScript, sin build). `config.js` contiene la URL de la API |
| `scripts/` | Comprobación del entorno, actualización de guías (`actualizar-curso.sh`), servidor local del front y puntos de recuperación |
| `labs/` | Guías de los laboratorios |
| `recuperacion/` | Archivos para continuar si te quedas atrás: `./scripts/recuperar.sh 02` |

Cómo parar tu Codespace y volver a él al día siguiente: [labs/T1-L1](labs/T1-L1-Azure-para-un-desarrollador.md), sección **Tu Codespace: qué se conserva y cómo volver**.

Todos los datos son sintéticos. No subas `curso.env` ni ninguna credencial al repositorio.
