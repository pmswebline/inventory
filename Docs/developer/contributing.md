# Contribution Workflow

## Development Flow

1. Create a branch for your change.
2. Implement in small, testable slices.
3. Verify frontend behavior and backend endpoint impact.
4. Run checks (`flutter analyze` at minimum).
5. Open a pull request with:
   - Change summary
   - Test notes
   - Migration/config notes

## Coding Guidance

- Keep controllers thin and route business logic through services.
- Reuse existing model patterns for request/response objects.
- Avoid hardcoding environment-specific values in UI or API modules.
