'use strict';

const express = require('express');
const cors = require('cors');
const morgan = require('morgan');

const env = require('./config/env');
const responseHandler = require('./middlewares/responseHandler');
const { notFoundHandler, errorHandler } = require('./middlewares/errorHandler');
const routes = require('./routes');

const app = express();

// Middlewares globales
const origins = env.corsOrigin === '*' ? '*' : env.corsOrigin.split(',').map((o) => o.trim());
app.use(cors({ origin: origins }));
app.use(morgan(env.nodeEnv === 'production' ? 'combined' : 'dev'));
app.use(express.json());
app.use(responseHandler);

// Rutas versionadas
app.use('/api/v1', routes);

// 404 y manejo global de errores (siempre al final)
app.use(notFoundHandler);
app.use(errorHandler);

module.exports = app;
