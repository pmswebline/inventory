# Frontend Documentation (Flutter)

## Overview

The frontend is a Flutter application for inventory operations, purchasing, receiving, reporting, user/security management, and system recovery flows.

## Tech Stack

- Flutter (Dart SDK `>=3.4.0 <4.0.0`)
- State management: `provider`
- HTTP: `http`
- Local storage: `shared_preferences`
- Reporting/exports: `excel`, `printing`, `open_file`
- Notifications: `flutter_local_notifications`

## Main Structure

- `lib/main.dart`: app entry point
- `lib/core`: API client, auth/token handling, app config
- `lib/controllers`: feature controllers (auth, inventory, reports, settings, security)
- `lib/models`: request/response and domain models
- `lib/screens`: UI screens by domain
- `lib/widgets`: reusable UI components
- `assets/images/company_logo.png`: logo asset

## Key Functional Areas

- Authentication and user management
- Inventory: items, issue/return, damage, stock locations
- Purchasing and receiving
- Reports: stock in/out, balance, expiry, damage, purchase, return, supplier return
- Settings: system settings, numbering, outlet/property setup
- Recovery: auto reinstall, config recovery, full recovery

## Running the Frontend

1. From repo root: `flutter pub get`
2. Start app: `flutter run`
3. Build examples:
- Android APK: `flutter build apk --release`
- Windows: `flutter build windows`

## API Integration

- Base URL and endpoints are managed under:
- `lib/core/config`
- `lib/core/api/endpoints.dart`
- Auth/token logic is under:
- `lib/core/auth`

## Frontend Developer Notes

- Keep controller logic in `lib/controllers`, not in widgets.
- Add/extend models under `lib/models` before integrating new APIs.
- Reuse `lib/core/api/api_client.dart` for network calls to keep behavior consistent.
