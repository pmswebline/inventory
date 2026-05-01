# Backend Architecture

## Stack

- Node.js + Express
- PostgreSQL + Sequelize
- JSON Web Token auth
- Rate limiting and CORS middleware

## Directory Structure

- `pms_backend/server.js`: app bootstrap and route mounting
- `pms_backend/routes`: endpoint routing
- `pms_backend/controllers`: request handlers
- `pms_backend/services`: business logic
- `pms_backend/models` and `pms_backend/db`: database layer
- `pms_backend/jobs`: scheduled jobs and backups
- `pms_backend/utils`: migration/config/DB helpers

## Mounted API Prefixes

- `/api/auth`
- `/api/public`
- `/api/inventory`
- `/api/purchase-orders`
- `/api/receiving`
- `/api/suppliers`
- `/api/users`
- `/api/reports`
- `/api/notifications`

## Runtime Notes

- `/health` performs config, license, and DB readiness checks.
- Startup routines include DB wait/authentication, migrations, and model sync.
