'use strict';

const healthService = require('../services/health.service');

async function check(req, res, next) {
  try {
    const data = await healthService.getStatus();
    return res.success(data);
  } catch (err) {
    return next(err);
  }
}

module.exports = { check };
