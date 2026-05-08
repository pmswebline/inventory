# Last Data Sync and Backups

## What is Last Data Sync

Last Data Sync is the latest successful time your outlet data was synchronized/backed up to cloud storage.

## Why useful for owners

- Confirms latest business data safety.
- Reduces recovery risk after system/device failure.
- Helps audit whether backup jobs are running on time.
- Improves confidence in continuity planning.

## Where data is stored

- Local operational data:
  - local backend/database on server machine
- Cloud backup files:
  - outlet folder in configured Google Drive root
- Cloud outlet metadata/license/update data:
  - configured Google Sheet

## Backup protection guidance

- Restrict Google Drive folder access to authorized users only.
- Enable 2FA on Google accounts used in integration.
- Protect script URL and credential files.
- Review sync status regularly.
- Keep multiple recent backup files (not only one).

## What to check daily/weekly

- Last sync timestamp updated
- Backup file size/date looks valid
- Recovery test plan exists for emergency restore
