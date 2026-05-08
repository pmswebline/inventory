# Inventory Management System

This repository contains:
- Flutter frontend app (`/lib`, `/assets`, platform folders)
- Node.js + Express backend API (`/pms_backend`)

## Documentation

- [Developer Guide](./README_DEVELOPER.md)
- [Contributor Guide](./CONTRIBUTOR_GUIDE.md)
- [User Guide](./README_USER.md)
- [Frontend Docs](./FRONTEND.md)
- [Backend Docs](./BACKEND.md)
- [Complete API Docs](./API_DOCS.md)
- [Windows Installer Guide](./WINDOWS_INSTALLER_GUIDE.md)
- [Build Config and Encrypt Guide](./BUILD_CONFIG_ENCRYPT_GUIDE.md)
- [Google Script Setup Guide](./GOOGLE_SCRIPT_SETUP_GUIDE.md)
- [License and run_hidden.vbs Guide](./LICENSE_AND_RUN_HIDDEN_GUIDE.md)
- [Config and Status Files Guide](./CONFIG_STATUS_FILES_GUIDE.md)
- [Global Online Deployment Guide](./GLOBAL_ONLINE_DEPLOYMENT_GUIDE.md)
- Docs Portal source: `mkdocs.yml` + `/Docs`

## Docs Portal

This repository now includes a documentation portal scaffold using MkDocs.

1. Install docs tooling:
- `pip install mkdocs mkdocs-material`
2. Run locally from repo root:
- `mkdocs serve`
3. Open:
- `http://127.0.0.1:8000`
4. Build static site:
- `mkdocs build`

## Quick Start

Frontend:
1. Install Flutter SDK (Dart SDK included)
2. Run `flutter pub get`
3. Run `flutter run`

Backend:
1. Open `pms_backend`
2. Run `npm install`
3. Run `npm start`

Default backend port is `3000` unless overridden by `PORT`.
