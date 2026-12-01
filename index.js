'use strict';

const app = require('./src/app');
const env = require('./src/config/env');
const { testConnection } = require('./src/config/db');

async function start() {
  try {
    await testConnection();
    console.log(`MySQL conectado (${env.db.host}:${env.db.port}/${env.db.database})`);
  } catch (err) {
    console.error('No se pudo conectar a MySQL:', err.message);
    process.exit(1);
  }

  app.listen(env.port, () => {
    console.log(`Parking Lot API escuchando en http://localhost:${env.port}/api/v1`);
  });
}

start();
