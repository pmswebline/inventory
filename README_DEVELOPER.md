# Developer Setup and Architecture Guide

## Project Layout

- Flutter frontend in repo root (`lib`, `assets`, platform folders)
- Node.js backend in `pms_backend`
- Documentation portal in `Docs` using `mkdocs.yml`

## Prerequisites

- Flutter SDK (with Dart)
- Node.js LTS
- PostgreSQL
- Python (for MkDocs docs portal)
- Git

## Initial Setup

1. Clone repository.
2. Install frontend dependencies:
- `flutter pub get`
3. Install backend dependencies:
- `cd pms_backend`
- `npm install`
4. Return to root:
- `cd ..`

## Run in Development

1. Start backend:
- `cd pms_backend`
- `npm start`
2. Start frontend:
- `flutter run`

## Validation Commands

- Flutter analyze: `flutter analyze`
- Flutter tests: `flutter test`
- Backend smoke check: `GET /health`

## Build Commands

Frontend:
- Android release: `flutter build apk --release`
- Windows release: `flutter build windows`

Backend:
- Runtime start: `npm start`
- Project contains packaging/distribution artifacts (`server.exe`, `build_config*.js`)

## Configuration and Runtime Notes

- Backend startup and health depend on:
- `license.key`
- `config.enc`
- `sysConfig.enc`
- Default backend port is `3000` (override with `PORT`).
- Frontend API endpoint wiring:
- `lib/core/api/endpoints.dart`
- API client:
- `lib/core/api/api_client.dart`

## Documentation Index

- [Complete API Docs](./API_DOCS.md)
- [Complete Frontend Docs](./FRONTEND.md)
- [Backend Docs](./BACKEND.md)
- [Windows Installer Guide](./WINDOWS_INSTALLER_GUIDE.md)
- [Build Config and Encrypt Guide](./BUILD_CONFIG_ENCRYPT_GUIDE.md)
- [Google Script Setup Guide](./GOOGLE_SCRIPT_SETUP_GUIDE.md)
- [License and run_hidden.vbs Guide](./LICENSE_AND_RUN_HIDDEN_GUIDE.md)
- [Config and Status Files Guide](./CONFIG_STATUS_FILES_GUIDE.md)
- [Global Online Deployment Guide](./GLOBAL_ONLINE_DEPLOYMENT_GUIDE.md)
- [Contributor Guide](./CONTRIBUTOR_GUIDE.md)
- [User Manual](./README_USER.md)
