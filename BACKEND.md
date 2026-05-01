# Backend Documentation (Node.js/Express)

## Overview

The backend provides REST APIs for authentication, inventory workflows, purchasing/receiving, reports, supplier management, users, notifications, and system health/recovery behavior.

## Tech Stack

- Node.js + Express
- PostgreSQL
- Sequelize ORM
- Security: `jsonwebtoken`, `bcryptjs`, `express-rate-limit`, `cors`
- Jobs/backup: `node-cron`, archiving and Google APIs integration

## Main Structure

- `pms_backend/server.js`: API bootstrap and route registration
- `pms_backend/routes`: route files by domain
- `pms_backend/controllers`: request handlers
- `pms_backend/services`: business logic/services
- `pms_backend/models` and `pms_backend/db`: data and DB integration
- `pms_backend/middlewares`: auth/rate limit/DB middleware
- `pms_backend/jobs`: scheduled backup jobs
- `pms_backend/utils`: config decrypt, migration runner, DB wait helpers

## Exposed Routes

Mounted in `server.js`:
- `/health`
- `/api/auth`
- `/api/public`
- `/api/inventory`
- `/api/purchase-orders`
- `/api/receiving`
- `/api/suppliers`
- `/api/users`
- `/api/reports`
- `/api/notifications`

## Boot and Recovery Behavior

The backend includes guarded startup checks for:
- license file validity
- encrypted config presence
- PostgreSQL connection/authentication
- migration and model sync

If required files are missing/invalid, recovery-oriented actions are returned by `/health` (such as `RECOVER_CONFIG`, `FULL_RECOVERY`, `AUTO_REINSTALL`).

## Running the Backend

1. `cd pms_backend`
2. `npm install`
3. `npm start`

Default server port: `3000` (or `PORT` env value).

## Backend Developer Notes

- Add new endpoints by extending `routes/*`, `controllers/*`, then `services/*`.
- Keep request validation and auth checks in middleware/controllers.
- Use existing migration utilities instead of schema changes directly in runtime code.
