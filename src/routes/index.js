'use strict';

const { Router } = require('express');
const healthRoutes = require('./health.routes');

const router = Router();

router.use('/health', healthRoutes);
// Las rutas de cada spec se montan aquí: router.use('/roles', require('./roles.routes'));

module.exports = router;
