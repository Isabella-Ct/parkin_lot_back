-- ============================================================================
-- Parking Lot ABC - Datos semilla iniciales
-- Alcance actual: solo lo que ya esta definido en el SRS (RN-01 / HU-01):
-- los tres roles base. El catalogo de permisos, la asignacion rol-permiso y
-- los usuarios semilla (uno por rol) se agregan en las specs 001 y 002, cuando
-- /speckit.clarify fije los permisos exactos y el algoritmo de hash de contrasenas.
-- Idempotente: se puede ejecutar varias veces.
-- ============================================================================
USE parking_lot;

INSERT INTO rol (nombre, descripcion, es_base, estado) VALUES
  ('Administrador', 'Configura el sistema, gestiona usuarios y consulta reportes', TRUE, 'activo'),
  ('Operador',      'Registra movimientos, pagos, vehiculos, reservas e incidencias en la caseta', TRUE, 'activo'),
  ('Cliente',       'Consulta sus vehiculos, reservas, membresias, facturas y notificaciones', TRUE, 'activo')
ON DUPLICATE KEY UPDATE descripcion = VALUES(descripcion), es_base = VALUES(es_base);
