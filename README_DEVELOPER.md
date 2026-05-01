# Developer Guide

## Project Layout

- Frontend: Flutter app in repo root (`lib`, `assets`, platform folders)
- Backend: Node.js API in `pms_backend`

## Prerequisites

- Flutter SDK (with Dart)
- Node.js LTS
- PostgreSQL
- Git

## Local Setup

1. Clone repository
2. Frontend setup:
- `flutter pub get`
3. Backend setup:
- `cd pms_backend`
- `npm install`

## Run in Development

1. Start backend:
- `cd pms_backend`
- `npm start`
2. Start frontend from repo root:
- `flutter run`

## Build

Frontend:
- `flutter build apk --release`
- `flutter build windows`

Backend:
- `cd pms_backend`
- Package/build process is project-specific (`server.exe`, `build_config*.js` exist for distribution workflows)

## Configuration Notes

- Backend health and recovery checks rely on files like `license.key`, `config.enc`, and `sysConfig.enc`.
- Backend port defaults to `3000`.
- Frontend endpoint configuration is managed under `lib/core/config` and `lib/core/api/endpoints.dart`.

## Development Workflow

1. Create a feature branch
2. Implement changes in small slices
3. Verify backend routes and frontend UI paths manually
4. Run static checks:
- Flutter: `flutter analyze`
5. Raise PR with:
- scope summary
- test notes
- migration/config impact notes (if any)

## Documentation Index

- [Frontend Docs](./FRONTEND.md)
- [Backend Docs](./BACKEND.md)
- [User Guide](./README_USER.md)
