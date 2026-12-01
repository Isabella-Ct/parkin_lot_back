# CAMBIOS

Registro de cambios del proyecto Parking Lot ABC (backend). Formato: fecha · alcance · descripción.

## Base de datos (`database/schema.sql`)

El esquema se derivó del modelo lógico del SRS v2.0 §6.1 (el SRS permite ajustarlo respetando las reglas de negocio). Ajustes y adiciones:

| Fecha | Cambio | Motivo |
|---|---|---|
| 2026-12-01 | Nombres de tabla en singular y snake_case (`rol`, `usuario`, `puerta_acceso`…), PK `id_<entidad>`. | Constitución, Principio IV. |
| 2026-12-01 | `created_at`/`updated_at` en todas las tablas, incluidas las intermedias. | SRS §6.1 y Constitución IV. |
| 2026-12-01 | `membresia.id_factura` se agrega con `ALTER TABLE` tras crear `factura`. | Referencia circular `membresia` ↔ `factura`. |
| 2026-12-01 | **Adición:** tabla `bitacora` (usuario, acción, entidad, valor anterior/nuevo). | RNF-SEG-07 exige bitácora y el modelo lógico no la define. |
| 2026-12-01 | `CHECK` de dominio (rangos de pisos, horas, tarifas, descuentos, confianza). | Reglas del SRS expresadas en la base de datos (MySQL 8.0.16+). |
| 2026-12-01 | `database/seed.sql` solo contiene los 3 roles base. | Permisos y usuarios semilla dependen de las specs 001 y 002. |

## Proyecto

| Fecha | Cambio |
|---|---|
| 2026-12-01 | Configuración inicial: spec-kit (`.specify/`, `.claude/commands/`), enmienda 1 a la constitución (v1.1.0), esqueleto `src/` en capas, `GET /api/v1/health`. |
