'use strict';

/**
 * Error de negocio/HTTP controlado. Los services lanzan AppError y
 * errorHandler lo traduce al formato uniforme { ok, data, meta, error }.
 */
class AppError extends Error {
  constructor(status, code, message, details = null) {
    super(message);
    this.name = 'AppError';
    this.status = status;
    this.code = code;
    this.details = details;
  }

  static badRequest(message = 'Petición mal formada', details = null) {
    return new AppError(400, 'BAD_REQUEST', message, details);
  }
  static unauthorized(message = 'Token ausente o inválido') {
    return new AppError(401, 'UNAUTHORIZED', message);
  }
  static forbidden(message = 'No tiene permiso para esta operación') {
    return new AppError(403, 'FORBIDDEN', message);
  }
  static notFound(message = 'Recurso no encontrado') {
    return new AppError(404, 'NOT_FOUND', message);
  }
  static conflict(message = 'Conflicto con el estado actual del recurso', details = null) {
    return new AppError(409, 'CONFLICT', message, details);
  }
  static validation(details = [], message = 'Datos de entrada inválidos') {
    return new AppError(422, 'VALIDATION_ERROR', message, details);
  }
  // API externa (spec 016)
  static badGateway(message = 'Respuesta inválida del servicio externo') {
    return new AppError(502, 'EXTERNAL_BAD_GATEWAY', message);
  }
  static serviceUnavailable(message = 'Servicio externo no disponible') {
    return new AppError(503, 'EXTERNAL_UNAVAILABLE', message);
  }
  static gatewayTimeout(message = 'El servicio externo no respondió a tiempo') {
    return new AppError(504, 'EXTERNAL_TIMEOUT', message);
  }
}

module.exports = AppError;
