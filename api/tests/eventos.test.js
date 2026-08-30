import { test } from 'node:test';
import assert from 'node:assert/strict';
import { app } from '../src/app.js';
import { prisma } from '../src/prismaClient.js';

// Estas pruebas requieren una base de datos PostgreSQL disponible en DATABASE_URL
// (ver .env.example) con las migraciones aplicadas: npm run prisma:deploy.

async function iniciarServidor() {
  return new Promise((resolve) => {
    const servidor = app.listen(0, () => resolve(servidor));
  });
}

async function jsonFetch(url, opciones = {}) {
  const respuesta = await fetch(url, {
    ...opciones,
    headers: { 'Content-Type': 'application/json', ...opciones.headers },
  });
  return { status: respuesta.status, body: await respuesta.json() };
}

test('reenviar el mismo evento (misma claveCliente) no crea dos filas', async (t) => {
  const servidor = await iniciarServidor();
  const base = `http://localhost:${servidor.address().port}`;
  t.after(async () => {
    servidor.close();
    await prisma.$disconnect();
  });

  const dispositivo = await jsonFetch(`${base}/api/dispositivos`, {
    method: 'POST',
    body: JSON.stringify({ identificador: `equipo-test-${Date.now()}` }),
  });
  assert.equal(dispositivo.status, 201);

  const cuerpoEvento = {
    dispositivoId: dispositivo.body.id,
    claveCliente: `clave-${Date.now()}`,
    magnitud: 18.4,
    severidad: 'leve',
    ocurridoEn: new Date().toISOString(),
  };

  const primero = await jsonFetch(`${base}/api/eventos`, {
    method: 'POST',
    body: JSON.stringify(cuerpoEvento),
  });
  assert.equal(primero.status, 201);

  const segundo = await jsonFetch(`${base}/api/eventos`, {
    method: 'POST',
    body: JSON.stringify(cuerpoEvento),
  });
  assert.equal(segundo.status, 200);
  assert.equal(segundo.body.id, primero.body.id);

  const total = await prisma.eventoImpacto.count({
    where: { dispositivoId: dispositivo.body.id, claveCliente: cuerpoEvento.claveCliente },
  });
  assert.equal(total, 1);
});
