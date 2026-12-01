'use strict';

const AppError = require('../utils/AppError');
const { buildError } = require('./responseHandler');

/** 404 para rutas inexistentes (se monta después de todas las rutas). */
function notFoundHandler(req, res, next) {
  next(AppError.notFound(`Ruta no encontrada: ${req.method} ${req.originalUrl}`));
}

/** Manejo centralizado de errores (se monta al final de app.js). */
// eslint-disable-next-line no-unused-vars
function errorHandler(err, req, res, next) {
  if (res.headersSent) return next(err);

  // JSON inválido en el body (express.json)
  if (err.type === 'entity.parse.failed') {
    err = AppError.badRequest('El cuerpo de la petición no es un JSON válido');
  } else if (err.type === 'entity.too.large') {
    err = new AppError(413, 'PAYLOAD_TOO_LARGE', 'El cuerpo de la petición es demasiado grande');
  }

  if (err instanceof AppError) {
    return res.status(err.status).json(buildError(err.code, err.message, err.details));
  }

  // Errores de MySQL que equivalen a conflictos de negocio
  if (err && err.code === 'ER_DUP_ENTRY') {
    return res.status(409).json(buildError('CONFLICT', 'Ya existe un registro con esos datos únicos'));
  }
  if (err && (err.code === 'ER_NO_REFERENCED_ROW_2' || err.code === 'ER_ROW_IS_REFERENCED_2')) {
    return res.status(409).json(buildError('CONFLICT', 'La operación viola una relación con otro registro'));
  }

  // Error inesperado: se registra en servidor, nunca se expone al cliente
  console.error(err);
  return res.status(500).json(buildError('INTERNAL_ERROR', 'Error interno del servidor'));
}

module.exports = { notFoundHandler, errorHandler };
