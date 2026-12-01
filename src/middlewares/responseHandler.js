'use strict';

/**
 * Respuesta uniforme (Criterio C3):
 * { ok: boolean, data: object|array|null, meta: object|null,
 *   error: { code, message, details: array|null } | null }
 */
function buildSuccess(data = null, meta = null) {
  return { ok: true, data, meta, error: null };
}

function buildError(code, message, details = null) {
  return { ok: false, data: null, meta: null, error: { code, message, details } };
}

/** Agrega helpers a `res` para que los controladores no usen res.json directamente. */
function responseHandler(req, res, next) {
  res.success = (data = null, meta = null, status = 200) =>
    res.status(status).json(buildSuccess(data, meta));
  res.created = (data = null) => res.status(201).json(buildSuccess(data, null));
  res.noContent = () => res.status(204).end();
  res.fail = (status, code, message, details = null) =>
    res.status(status).json(buildError(code, message, details));
  next();
}

module.exports = responseHandler;
module.exports.buildSuccess = buildSuccess;
module.exports.buildError = buildError;
