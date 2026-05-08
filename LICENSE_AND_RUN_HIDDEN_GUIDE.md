# `license.key` and `run_hidden.vbs` Guide

This guide explains:
- what `license.key` controls
- what `run_hidden.vbs` does
- where both are used in installer flow

## File Locations

- License file:
  - `D:\inventory\pms_backend\license.key`
- Startup VBScript:
  - `D:\inventory\pms_backend\run_hidden.vbs`

## `license.key` format

Current structure:

```json
{
  "license_id": "LIC-LOCAL-001",
  "outlet_id": 1,
  "valid_till": "2050-12-31",
  "allowed_mode": "OFFLINE",
  "modules": ["INVENTORY", "PURCHASE", "SUPPLIER", "REPORTS", "ADMIN"]
}
```

## What `license.key` controls

- Validity date (`valid_till`)
- Allowed deployment mode (`allowed_mode`)
- Enabled modules (`modules`)
- Outlet binding metadata (`outlet_id`)

Backend checks license during health/startup logic in:
- `D:\inventory\pms_backend\server.js`

If missing/invalid/expired, backend enters limited behavior and health response can return license-related action messages.

## `run_hidden.vbs` behavior

`run_hidden.vbs`:
- resolves its own folder path
- sets current directory to that folder
- starts `server.exe` hidden (`window style = 0`)
- runs non-blocking

So when installer places `run_hidden.vbs` beside `server.exe`, it can start backend silently.

## Where used in installer scripts

In:
- `D:\inventory\installer\inventory_fsetup.iss`

References:
- `[Files]` section includes `run_hidden.vbs` and `license.key` for backend component.
- `[Run]` section starts backend with:
  - `wscript.exe "{app}\run_hidden.vbs"`
- `[Run]` also creates scheduled task:
  - `InventoryBackendServer`
  - launches same VBS at system startup.

## Packaging checklist

Before building `Inventory_Installer.exe`, confirm:

- `D:\inventory\pms_backend\server.exe`
- `D:\inventory\pms_backend\run_hidden.vbs`
- `D:\inventory\pms_backend\license.key`
- `D:\inventory\pms_backend\sysConfig.enc`

## Recommended operational rules

- Keep `license.key` under controlled distribution.
- Do not hardcode customer-specific secrets in docs/scripts.
- Validate `valid_till` and `modules` before release packaging.
- Keep `run_hidden.vbs` in same folder as `server.exe` after install.
