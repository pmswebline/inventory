# Windows Installer Guide

Full installer build and file checklist:
- [WINDOWS_INSTALLER_GUIDE.md](../../WINDOWS_INSTALLER_GUIDE.md)

## Quick Build Order

1. `flutter build windows`
2. Ensure `pms_backend/server.exe` exists
3. Compile `installer/inventory_fsetup.iss`
4. Compile `installer/backend.iss`

Outputs:
- `installer/Output/Inventory_Installer.exe`
- `installer/Output/backend_Installer.exe`
