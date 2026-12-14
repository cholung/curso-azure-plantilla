// Sirve el front en el Codespace y reenvía /api/* a la API local.
// Así front y API comparten origen y no hace falta CORS en el Codespace.
// Uso: node scripts/servir-front.js   (puerto 8080; API en http://localhost:3000)
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');

const PUERTO = Number(process.env.PUERTO_FRONT || 8080);
const API_LOCAL = process.env.API_LOCAL || 'http://localhost:3000';
const RAIZ = path.join(__dirname, '..', 'front');
const TIPOS = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.json': 'application/json', '.css': 'text/css' };

http.createServer((req, res) => {
  if (req.url.startsWith('/api/')) {
    const destino = new URL(req.url, API_LOCAL);
    const proxy = http.request(destino, { method: req.method, headers: req.headers }, (r) => {
      res.writeHead(r.statusCode, r.headers);
      r.pipe(res);
    });
    proxy.on('error', (e) => { res.writeHead(502); res.end(`API no disponible en ${API_LOCAL}: ${e.message}`); });
    req.pipe(proxy);
    return;
  }
  const ruta = req.url === '/' ? '/index.html' : req.url.split('?')[0];
  const fichero = path.join(RAIZ, path.normalize(ruta));
  if (!fichero.startsWith(RAIZ) || !fs.existsSync(fichero)) { res.writeHead(404); res.end('No encontrado'); return; }
  res.writeHead(200, { 'Content-Type': TIPOS[path.extname(fichero)] || 'application/octet-stream' });
  fs.createReadStream(fichero).pipe(res);
}).listen(PUERTO, () => console.log(`Front en http://localhost:${PUERTO} (API: ${API_LOCAL})`));
