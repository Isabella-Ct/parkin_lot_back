# Parking Lot ABC — Backend API REST

Monolito Node.js 20 + Express + MySQL 8 (`mysql2/promise`, sin ORM) bajo `/api/v1`, con JWT. Desarrollado con Spec-Driven Development (GitHub spec-kit): 15 specs de dominio + spec 016 (API externa).

## Requisitos
Node.js 20+, MySQL 8.0.16+.

## Puesta en marcha
```bash
npm install
cp .env.example .env        # completar DB_* y JWT_SECRET
mysql -u root -p < database/schema.sql
mysql -u root -p < database/seed.sql
npm run dev                 # o: npm start
```
Verificación: `GET http://localhost:3000/api/v1/health`

## Respuesta uniforme
`{ "ok": boolean, "data": object|array|null, "meta": object|null, "error": { "code", "message", "details" } | null }`

## Estructura
`index.js` · `src/{config,models,services,controllers,routes,middlewares,utils}` · `src/app.js` · `database/` · `docs/` (Postman) · `specs/NNN-modulo/` · `.specify/memory/constitution.md`

## Documentos base
`SRS-Parking_Lot-v2.0.md`, `historias-usuario-Parking_Lot.md`, constitución. Cambios del proyecto: `CAMBIOS.md`.
