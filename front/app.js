const base = (window.APP_CONFIG && window.APP_CONFIG.API_URL || '').replace(/\/$/, '');
document.getElementById('api-url').textContent = base || '(mismo origen)';

async function pedir(ruta) {
  const r = await fetch(base + ruta);
  if (!r.ok) throw new Error(`${ruta} respondió ${r.status}`);
  return r.json();
}

async function consultar() {
  const caja = document.getElementById('info');
  const lista = document.getElementById('items');
  caja.className = 'caja';
  caja.textContent = 'Consultando…';
  lista.innerHTML = '';
  try {
    const info = await pedir('/api/info');
    const items = await pedir('/api/items');
    caja.innerHTML =
      `<strong>Versión:</strong> ${info.version}<br>` +
      `<strong>Mensaje:</strong> ${info.mensaje}<br>` +
      `<strong>Responde:</strong> ${info.pod}<br>` +
      `<strong>Clave configurada:</strong> ${info.claveConfigurada ? 'sí' : 'no'}`;
    lista.innerHTML = '<table><tr><th>ID</th><th>Nombre</th><th>Equipo</th><th>Estado</th></tr>' +
      items.map(i => `<tr><td>${i.id}</td><td>${i.nombre}</td><td>${i.equipo}</td><td>${i.estado}</td></tr>`).join('') +
      '</table>';
  } catch (err) {
    caja.className = 'caja error';
    caja.textContent = `No se pudo conectar con la API (${base || 'mismo origen'}): ${err.message}`;
  }
}

document.getElementById('consultar').addEventListener('click', consultar);
