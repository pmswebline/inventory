# Frontend Architecture

## Stack

- Flutter + Dart
- `provider` for state management
- `http` for API calls
- `shared_preferences` for local storage

## Directory Structure

- `lib/main.dart`: entry point
- `lib/core`: API/auth/config
- `lib/controllers`: feature controllers
- `lib/models`: data models
- `lib/screens`: UI screens
- `lib/widgets`: reusable UI components

## Integration Notes

- Keep API endpoint constants in `lib/core/api/endpoints.dart`.
- Use centralized networking via `lib/core/api/api_client.dart`.
- Keep view logic in screens and business/API logic in controllers.
