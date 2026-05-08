# Contributor Guide

## Purpose

This guide is for contributors who want to submit code, docs, or fixes safely and consistently.

## Initial Setup

1. Install required tools:
- Flutter SDK
- Node.js LTS
- PostgreSQL
- Git

2. Clone repository and install dependencies:
- `flutter pub get`
- `cd pms_backend`
- `npm install`

## Local Run

1. Start backend:
- `cd pms_backend`
- `npm start`
2. Run frontend:
- `flutter run`

## Branching and Commits

1. Create a feature/fix branch.
2. Keep commits small and focused.
3. Use clear commit messages with module context.

## Quality Checklist Before PR

- Frontend builds and launches.
- Backend starts without route/middleware errors.
- `flutter analyze` passes or warnings are explained.
- Docs updated when behavior or API changed.

## Pull Request Checklist

- Problem statement
- What changed
- Screenshots (for UI changes)
- Test/verification notes
- Migration or config impact
- Rollback notes (if risky)
