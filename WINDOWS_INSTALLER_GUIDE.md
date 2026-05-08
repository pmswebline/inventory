# Windows Installer Guide (`backend_installer` and `inventory installer`)

This guide explains how to build Windows `.exe` installers for your project and what files must exist before packaging.

## Installer Files in This Repo

- Backend wrapper installer script:
  - `D:\inventory\installer\backend.iss`
- Inventory installer script:
  - `D:\inventory\installer\inventory_fsetup.iss`
- Installer output folder:
  - `D:\inventory\installer\Output`

## Tools Needed

- Inno Setup 6 (Compiler: `ISCC.exe`)
- Flutter SDK (for frontend build)
- Node backend already packaged to `server.exe`
- Windows admin privileges (installer scripts require admin)

## 1) Build Inventory Installer (`Inventory_Installer.exe`)

This installer is generated from `inventory_fsetup.iss`.

### Required files/folders before compile

Must exist:
- `D:\inventory\build\windows\x64\runner\Release\*`
- `D:\inventory\windows\runner\resources\app_icon.ico`
- `D:\inventory\installer\vc_redist.x64.exe`

For **Server** component:
- `D:\inventory\pms_backend\server.exe`
- `D:\inventory\pms_backend\license.key`
- `D:\inventory\pms_backend\sysConfig.enc`
- `D:\inventory\pms_backend\run_hidden.vbs`

### Build steps

1. Build Flutter Windows app:
- `flutter build windows`
2. Open `D:\inventory\installer\inventory_fsetup.iss` in Inno Setup.
3. Compile script.
4. Output will be:
- `D:\inventory\installer\Output\Inventory_Installer.exe`

### What this installer does

- Installs UI for both server and client type installs.
- Optionally installs backend services for server type.
- Adds firewall rule for port `3000` (server install).
- Creates scheduled task `InventoryBackendServer` to auto-start backend.

## 2) Build Backend Wrapper Installer (`backend_Installer.exe`)

This installer is generated from `backend.iss`.  
It installs PostgreSQL, encryption tooling, and runs `Inventory_Installer.exe`.

### Required files/folders before compile

Must exist:
- `D:\inventory\installer\Output\Inventory_Installer.exe`
- `D:\inventory\pms_backend\encrypt.exe`
- `D:\inventory\installer\app_icon.ico`
- `D:\inventory\installer\vc_redist.x64.exe`
- `D:\inventory\installer\postgresql-18.1-2-windows-x64.exe`

### Build steps

1. Ensure `Inventory_Installer.exe` is already built.
2. Open `D:\inventory\installer\backend.iss` in Inno Setup.
3. Compile script.
4. Output will be:
- `D:\inventory\installer\Output\backend_Installer.exe`

### What this installer does

- Installs VC++ redistributable.
- Installs PostgreSQL 18 (if missing).
- Creates/updates DB user and DB (`POSINV`, `inv_admin` via script logic).
- Generates temporary `config.json`, runs `encrypt.exe`, then deletes plaintext config.
- Runs `Inventory_Installer.exe` silently.

## Recommended Build Order

1. Build frontend release (`flutter build windows`)
2. Confirm backend binary exists (`pms_backend\server.exe`)
3. Compile `inventory_fsetup.iss`
4. Compile `backend.iss`

## Pre-Release Checklist

- `server.exe` launches correctly on test machine.
- `inventory.exe` launches from Release folder.
- `license.key` and `sysConfig.enc` are valid.
- PostgreSQL installer file name matches `.iss` exactly.
- Installer outputs present in `D:\inventory\installer\Output`.

## Notes

- Paths in `.iss` are absolute (`D:\inventory\...`). If project location changes, update both `.iss` files.
- If app version changes, update `AppVersion` in both scripts before compile.
