# Config and Status Files Guide

This guide covers:
- `server_config.json`
- `sync_status.json`
- `client.json`
- `backup_status.json`

## File Locations

Common locations in current project:
- `D:\inventory\server_config.json`
- `D:\inventory\pms_backend\server_config.json`
- `D:\inventory\pms_backend\sync_status.json`
- `D:\inventory\pms_backend\client.json`
- `D:\inventory\pms_backend\backup_status.json`

## 1) `server_config.json`

Purpose:
- Stores backend base URL and outlet codes known to local app/runtime.

Typical structure:

```json
{
  "baseUrl": "http://127.0.0.1:3000",
  "outlets": ["OUTLET202604071611"]
}
```

Used for:
- local API connection defaults
- outlet registration context

Notes:
- Keep `baseUrl` aligned with actual backend host/port.
- Avoid duplicate/outdated outlet codes.

## 2) `sync_status.json`

Purpose:
- Tracks per-outlet cloud sync progress flags.

Typical structure:

```json
{
  "OUTLET202604071611": {
    "folder_created": true,
    "sheet_synced": true,
    "config_synced": true,
    "file_created": false,
    "backup_synced": true
  }
}
```

Meaning of flags:
- `folder_created`: Google Drive client folder created.
- `sheet_synced`: Client metadata synced to Google Sheet.
- `config_synced`: Config payload synced.
- `file_created`: Local sync helper file state (project-specific flow).
- `backup_synced`: Backup file push succeeded.

## 3) `client.json`

Purpose:
- Stores outlet/client identity and cloud linkage details.

Typical fields:
- `client_id`
- `folderId` (Google Drive folder)
- `outlet_code`
- `outlet_id`
- `property_name`
- `db_name`
- `status`
- `contact_email`, `contact_phone`, `tax_id`
- `pin` (hashed)

Used for:
- backup scheduler initialization
- outlet recovery verification
- cloud folder lookup

Handling rules:
- Treat as sensitive operational data.
- Do not edit manually unless you fully understand impact.
- Keep outlet code, folder ID, and status consistent.

## 4) `backup_status.json`

Purpose:
- Tracks last backup/sync state by outlet.

Typical structure:

```json
{
  "OUTLET202604071611": {
    "lastSyncTime": 1776938241210,
    "isCloudEnabled": true
  }
}
```

Fields:
- `lastSyncTime`: epoch milliseconds of latest successful sync.
- `isCloudEnabled`: whether cloud backup is enabled for outlet.

Operational use:
- drives “last data sync” visibility
- helps monitor backup health

## Known Data Hygiene Checks

Based on current file patterns, watch for:
- unexpected key like `"undefined"` in `backup_status.json`
- outlets present in one file but missing in others
- empty critical fields in `client.json` (like `client_id`/`db_name`)

Recommended periodic checks:
1. Outlet codes match across all four files.
2. `lastSyncTime` updates regularly for active outlets.
3. No stale/deleted outlets remain in status files.
4. `baseUrl` points to active backend endpoint.

## Safety and Backup Recommendations

- Backup these files before major reinstall/recovery.
- Restrict write access to admin/service account only.
- Never expose these files publicly.
- Keep copies in secure backup location with timestamp.
