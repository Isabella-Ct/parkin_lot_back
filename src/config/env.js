'use strict';

require('dotenv').config();

const env = {
  nodeEnv: process.env.NODE_ENV || 'development',
  port: Number(process.env.PORT) || 3000,
  db: {
    host: process.env.DB_HOST || 'localhost',
    port: Number(process.env.DB_PORT) || 3306,
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'parking_lot',
    connectionLimit: Number(process.env.DB_CONNECTION_LIMIT) || 10,
  },
  jwt: {
    secret: process.env.JWT_SECRET,
    expiresIn: process.env.JWT_EXPIRES_IN || '8h',
  },
  corsOrigin: process.env.CORS_ORIGIN || '*',
  external: {
    baseUrl: process.env.EXTERNAL_API_BASE_URL || '',
    timeoutMs: Number(process.env.EXTERNAL_API_TIMEOUT_MS) || 5000,
    cacheTtlSeconds: Number(process.env.EXTERNAL_API_CACHE_TTL_SECONDS) || 3600,
  },
};

module.exports = env;
