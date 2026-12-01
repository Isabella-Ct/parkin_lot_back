'use strict';

const mysql = require('mysql2/promise');
const env = require('./env');

// Pool de conexiones MySQL (sin ORM). Las zonas horarias se manejan en la app (America/Bogota).
const pool = mysql.createPool({
  host: env.db.host,
  port: env.db.port,
  user: env.db.user,
  password: env.db.password,
  database: env.db.database,
  connectionLimit: env.db.connectionLimit,
  waitForConnections: true,
  queueLimit: 0,
  timezone: '-05:00',
  dateStrings: true,
  charset: 'utf8mb4',
});

async function testConnection() {
  const conn = await pool.getConnection();
  try {
    await conn.ping();
  } finally {
    conn.release();
  }
}

module.exports = { pool, testConnection };
