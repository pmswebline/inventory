# Complete User Manual

## About the System

This system is used for day-to-day inventory operations:
- maintain items and suppliers
- create purchase orders
- receive stock
- issue stock to departments
- process returns and damages
- monitor reports and stock positions

## First-Time Setup Flow (Mandatory Order)

1. Complete outlet setup.
2. Download/generate username and password from setup flow.
3. Login with those credentials.
4. Complete property setup.
5. Complete numbering setup.
6. Create initial masters:
- department master
- item master
- supplier master

Only after the above setup is complete should daily transactions begin.

## End-to-End Software Flow

1. Purchase Order Creation:
- Store/Purchase user creates purchase order for supplier.
- Purchase order is used to place order to supplier.

2. Supplier to Store Receiving:
- Supplier delivers goods to store.
- Store Keeper receives items using purchase order reference.

3. Kitchen Request to Store:
- Kitchen/Chef creates request to store.
- Store Keeper issues items against request number.
- This creates controlled stock-out traceability by request no.

4. Returns:
- Kitchen to Store return is supported (unused/excess return back to store).
- Store to Supplier return is supported (supplier return flow).

5. Damage and Controls:
- Damage entry is captured by operations.
- Damage approval is a mandatory control point.
- Purchase Request approval is a mandatory control point.

## Role Responsibilities

- Admin:
- approves purchase requests
- approves damage
- configures permissions

- Store Keeper:
- receives items from supplier
- issues stock to kitchen by request no
- processes kitchen returns to store
- processes supplier return transactions

- Kitchen/Chef:
- raises material requests to store
- receives issued items from store
- returns excess items when needed

## Why this flow is useful

- Prevents unauthorized buying through approval gates.
- Ensures supplier delivery is tied to purchase order process.
- Maintains clear audit path from request -> issue -> consumption/return.
- Improves stock accuracy with separate return and damage tracking.
- Reduces leakage by role-based responsibilities and approvals.

## Module Guide

Dashboard:
- System status, notifications, quick operational summary

Stock Operations:
- Purchase Order
- Item Request
- Approvals (Purchase Request and Damage only)
- Stock In (Receive)
- Stock Out (Issue)
- Return Issued Items
- Supplier Return
- Damage Items
- Supplier Payment

Modify:
- Modify Request
- Modify Purchase Order
- Modify Receiving (GRN)
- Modify Issue

Masters:
- Item master
- Supplier master
- Numbering settings
- Property information
- Departments
- User management

Stock View:
- Stock balance
- Damage summary

Reports:
- Stock In Report
- Stock Out Report
- Closing Report
- Purchase Report
- Return Report
- Request Report
- Expiry Report
- Damage Report
- Supplier Return Report

Settings:
- Help
- Settings
- Change Password
- Logout
- Check for Updates

## Permissions and Access

- Menu visibility and actions are permission-based.
- If a feature is missing, request access from admin.
- Sensitive actions (approve/cancel/reset) may be restricted.

## Username Recovery Guide

Use the emergency recovery option when username is forgotten:

1. Open login screen.
2. Select emergency reset or recover username option.
3. Enter registered email or phone.
4. Verify OTP if prompted.
5. System returns linked outlet/user details.
6. Login again with recovered username.

## Forgot Password Guide

1. Open login screen.
2. Click forgot password or emergency reset.
3. Enter registered username/email/phone (as configured by admin).
4. Request OTP.
5. Enter OTP and set new password.
6. Login using new password.

Security note:
- Use a strong password and do not share it.

## Outlet Recovery Guide

Use outlet recovery when system needs full restore/reinstall flow:

1. Open recovery screen.
2. Enter outlet code and required verification (PIN/OTP/contact validation).
3. Verify outlet ownership.
4. Recover configuration and latest backup.
5. Re-login and verify masters/settings.

Use this when:
- device was replaced
- app/database was reinstalled
- configuration files were lost

## Software Installation Guide (User View)

1. Run installer provided by administrator:
- `Inventory_Installer.exe` (UI + optional backend mode)
- or `backend_Installer.exe` (full machine setup)
2. Complete server/client selection as instructed.
3. Login after installation and finish first-time setup flow.

If you are unsure whether this machine is server or client, contact admin before installation.

## Last Data Sync Guide

What it means:
- Last data sync indicates the most recent successful cloud synchronization/backup event.

Why useful for owner:
- Confirms latest business data is protected.
- Reduces risk of data loss in hardware failure.
- Gives confidence that reports and recovery data are current.

Where data is stored:
- Local operational data: local backend/database on installed machine.
- Cloud backup/sync data: Google Drive folder linked to outlet.
- Cloud client metadata: Google Sheet client records.

How to protect backup data:
- Restrict access to Drive root folder to authorized owners/admin only.
- Keep Google account with 2FA enabled.
- Do not share script URL and app credentials publicly.
- Review backup status regularly and verify latest sync timestamp.
- Keep at least recent multiple backup points (rotation policy).

## Troubleshooting

- Cannot login:
  - Check credentials and caps lock.
  - Confirm account is active.
- Cannot connect server:
  - Check network and server address/port.
  - Contact admin to verify backend service status.
- Missing records in reports:
  - Verify date filters.
  - Check whether transactions were completed/saved.
- Username/password recovery not working:
  - Confirm registered email/phone is correct.
  - Request admin to validate contact fields in outlet profile.
- Outlet recovery fails:
  - Verify outlet code and recovery contact details.
  - Confirm internet is available for cloud verification/download.
- Recovery/config/license warnings:
  - Escalate to administrator immediately.

## Where to Get Help

- Application usage support: internal admin/help desk
- Setup and technical docs:
- [Developer Guide](./README_DEVELOPER.md)
- [API Docs](./API_DOCS.md)

## User Docs Index

- [Software Installation](./Docs/user/software-installation.md)
- [Feature Guide](./Docs/user/feature-guide.md)
- [Username Recovery](./Docs/user/username-recovery.md)
- [Forgot Password](./Docs/user/forgot-password.md)
- [Outlet Recovery](./Docs/user/outlet-recovery.md)
- [Settings Guide](./Docs/user/settings-guide.md)
- [Last Data Sync and Backups](./Docs/user/last-data-sync-and-backups.md)
