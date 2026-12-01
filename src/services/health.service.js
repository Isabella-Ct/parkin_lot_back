'use strict';

const healthModel = require('../models/health.model');

async function getStatus() {
  let database = 'up';
  try {
    await healthModel.ping();
  } catch (err) {
    database = 'down';
  }
  return {
    status: database === 'up' ? 'ok' : 'degraded',
    database,
    uptime_seconds: Math.round(process.uptime()),
    timestamp: new Date().toISOString(),
  };
}

module.exports = { getStatus };
