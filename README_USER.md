# Complete User Manual

## About the System

This system is used for day-to-day inventory operations:
- maintain items and suppliers
- create purchase orders
- receive stock
- issue stock to departments
- process returns and damages
- monitor reports and stock positions

## First Time Setup (For Users)

1. Launch the application.
2. If prompted, enter server configuration details provided by your administrator.
3. Sign in using your assigned username and password.
4. Confirm you can open dashboard and assigned modules.

## Daily Operating Flow

1. Check dashboard alerts and pending approvals.
2. Verify masters (items, suppliers, locations) are updated.
3. Create and approve purchase orders (as per permission).
4. Record receiving entries against purchase orders.
5. Process issue, return, supplier return, and damage entries.
6. Validate stock and closing reports at day end.

## Module Guide

Dashboard:
- System status, notifications, quick operational summary

Inventory:
- Item master
- Stock locations
- Issue and returns
- Damage entries
- Request approvals

Purchase and Receiving:
- Purchase order creation/approval
- GRN/receiving entry and corrections

Reports:
- Stock in/out
- Stock balance
- Request/return reports
- Purchase reports
- Expiry/damage/closing reports

Settings:
- Property/system settings (role-based)
- Numbering setup

## Permissions and Access

- Menu visibility and actions are permission-based.
- If a feature is missing, request access from admin.
- Sensitive actions (approve/cancel/reset) may be restricted.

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
- Recovery/config/license warnings:
  - Escalate to administrator immediately.

## Where to Get Help

- Application usage support: internal admin/help desk
- Setup and technical docs:
- [Developer Guide](./README_DEVELOPER.md)
- [API Docs](./API_DOCS.md)
