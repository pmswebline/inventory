# Complete Frontend Documentation (Flutter)

## Overview

The frontend is a Flutter app that supports end-to-end inventory operations:
- login and user permissions
- item/supplier masters
- purchase, receiving, issue, return, damage flows
- dashboards and reports
- backup, notifications, and recovery/system screens

## Technology and Dependencies

- Flutter / Dart (`>=3.4.0 <4.0.0`)
- State management: `provider`
- Network: `http`
- Auth utility: `jwt_decode`
- Persistence: `shared_preferences`
- Reports/exports: `excel`, `printing`, `open_file`
- Device services: `file_picker`, `path_provider`, `flutter_local_notifications`
- UI helpers: `dropdown_search`, `syncfusion_flutter_charts`, `intl`

## Folder Architecture

- `lib/main.dart`: app bootstrap
- `lib/core/api`: API client, exceptions, endpoints
- `lib/core/auth`: token storage + auth service
- `lib/core/config`: app config, constants, server checks
- `lib/controllers`: feature-level business/controller logic
- `lib/models`: typed data models and API response models
- `lib/screens`: all user-facing pages by module
- `lib/widgets`: shared widgets/components
- `lib/utils`: shared helper functions

## Module Breakdown

Auth and security:
- `controllers/auth/*`
- `controllers/security/*`
- `screens/auth/*`

Dashboard and system:
- `controllers/dashboard/*`
- `screens/dashboard/*`
- `screens/system/*`

Inventory core:
- `controllers/inventory/*`
- `screens/inventory/*`

Purchase and modify flows:
- `controllers/purchase/*`
- `controllers/modify/*`
- `screens/modify/*`

Reports:
- `controllers/reports/*`
- `screens/reports/*`

Settings and setup:
- `controllers/settings/*`
- `screens/settings/*`

Recovery:
- `controllers/public/recovery_controller.dart`
- `screens/recovery/*`

## Initialization and Run

1. Install Flutter SDK.
2. From project root run:
- `flutter pub get`
3. Start app:
- `flutter run`

Optional:
- Analyze: `flutter analyze`
- Run tests: `flutter test`
- Build APK: `flutter build apk --release`
- Build Windows: `flutter build windows`

## API Contract Usage

- Endpoint constants are managed in `lib/core/api/endpoints.dart`.
- HTTP behavior is centralized in `lib/core/api/api_client.dart`.
- JWT/token workflow lives in `lib/core/auth`.
- Server boot and connectivity checks are in `lib/core/config/server_check.dart`.

## UI and Controller Conventions

- Keep screens focused on rendering and user interactions.
- Keep API and business logic inside controllers/services in `lib/controllers`.
- Represent request and response bodies with typed models in `lib/models`.
- Reuse widgets from `lib/widgets` before creating new one-off components.
