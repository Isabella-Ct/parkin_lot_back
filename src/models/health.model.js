'use strict';

const { pool } = require('../config/db');

async function ping() {
  const [rows] = await pool.query('SELECT 1 AS ok');
  return rows[0].ok === 1;
}

module.exports = { ping };
