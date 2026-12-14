// API del curso "Azure para equipos de desarrollo".
// Sin dependencias externas: solo módulos de Node.js.
const http = require('node:http');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');

const PORT = Number(process.env.PORT || 3000);
const APP_VERSION = process.env.APP_VERSION || 'v1';
const MENSAJE = process.env.MENSAJE || 'Hola desde la API del curso';
const CORS_ORIGIN = process.env.CORS_ORIGIN || '*';
const DATA_FILE = process.env.DATA_FILE || path.join(__dirname, 'data', 'items.json');
const CLAVE_API = process.env.CLAVE_API || '';

let items;
try {
  items = JSON.parse(fs.readFileSync(DATA_FILE, 'utf8'));
} catch (err) {
  console.error(`ERROR: no se puede leer DATA_FILE=${DATA_FILE}: ${err.message}`);
  process.exit(1);
}

function enviar(res, estado, cuerpo) {
  res.writeHead(estado, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': CORS_ORIGIN,
    'Access-Control-Allow-Methods': 'GET, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
  });
  res.end(estado === 204 ? undefined : JSON.stringify(cuerpo));
}

const servidor = http.createServer((req, res) => {
  const ruta = new URL(req.url, 'http://localhost').pathname;
  let estado = 200;
  let cuerpo;

  if (req.method === 'OPTIONS') {
    estado = 204;
  } else if (req.method !== 'GET') {
    estado = 405;
    cuerpo = { error: 'Método no permitido' };
  } else if (ruta === '/api/health') {
    cuerpo = { estado: 'ok' };
  } else if (ruta === '/api/info') {
    cuerpo = {
      version: APP_VERSION,
      mensaje: MENSAJE,
      pod: os.hostname(),
      claveConfigurada: CLAVE_API !== '',
      hora: new Date().toISOString(),
    };
  } else if (ruta === '/api/items') {
    cuerpo = items;
  } else {
    estado = 404;
    cuerpo = { error: `Ruta no encontrada: ${ruta}` };
  }

  enviar(res, estado, cuerpo);
  console.log(`${new Date().toISOString()} ${req.method} ${ruta} ${estado}`);
});

servidor.listen(PORT, () => {
  console.log(`API ${APP_VERSION} escuchando en el puerto ${PORT} (datos: ${DATA_FILE}, ${items.length} elementos)`);
});

process.on('SIGTERM', () => {
  console.log('SIGTERM recibido: cerrando');
  servidor.close(() => process.exit(0));
});
