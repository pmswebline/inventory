# Complete API Documentation

Base URL:
- `http://<host>:3000`

Global behavior:
- Authenticated routes require token middleware (`auth.middleware`).
- Most protected route groups also require module license checks (`license.middleware`).
- Standard API prefix is `/api`.

## Health

- `GET /health`
  - Returns runtime status and recovery actions (`OK`, `RECOVER_CONFIG`, `FULL_RECOVERY`, `AUTO_REINSTALL`, `LICENSE_ERROR`).

## Authentication

Prefix: `/api/auth`

- `POST /login`

## Public Endpoints

Prefix: `/api/public`

- `POST /outlet/check`
- `POST /outlet`
- `GET /property-info`
- `POST /recovery/verify-pin`
- `POST /recovery/execute`
- `POST /recovery/request-otp`
- `POST /recovery/verify-otp`
- `POST /system/check-update`
- `POST /emergency-reset/recover-username`
- `POST /emergency-reset/request-otp`
- `POST /emergency-reset/verify-and-reset`
- `POST /setup/request-otp`
- `POST /setup/verify-otp`
- `POST /verify-and-download`
- `POST /trigger-reinstall`

## Inventory

Prefix: `/api/inventory`
Guard: `auth + license(INVENTORY)`

Property and settings:
- `GET /property-info`
- `POST /property-info`
- `GET /settings`
- `POST /settings`
- `GET /status`
- `POST /toggle`
- `GET /sync-latest`

Item master:
- `GET /items/can-import`
- `GET /items/next-code`
- `POST /items`
- `GET /items`
- `GET /items/:id`
- `PUT /items/:id`
- `DELETE /items/:id`
- `POST /items/bulk-import`

Stock locations:
- `GET /locations/next-code`
- `POST /locations`
- `GET /locations`
- `GET /locations/:id`
- `PUT /locations/:id`
- `DELETE /locations/:id`

Suppliers (inventory module):
- `GET /suppliers/can-import`
- `GET /suppliers/next-code`
- `POST /suppliers/bulk-import`
- `POST /suppliers`
- `GET /suppliers`
- `PUT /suppliers/:id`
- `DELETE /suppliers/:id`
- `GET /suppliers/bills/list`
- `POST /suppliers/bills/pay`
- `GET /suppliers/bills/:billId/payments`

Numbering:
- `GET /numbering`
- `POST /numbering`
- `GET /numbering/next`

Issue:
- `GET /issue/next-issue-no`
- `GET /issue/departments`
- `GET /issue/by-date`
- `GET /issue/:id`
- `PUT /issue/:id`
- `POST /issue`
- `GET /issue/stock/:itemCode`

Groups, subcategories, brands:
- `POST /groups`
- `GET /groups`
- `PUT /groups/:id`
- `DELETE /groups/:id`
- `POST /subcategories`
- `GET /subcategories`
- `PUT /subcategories/:id`
- `DELETE /subcategories/:id`
- `POST /brands`
- `GET /brands`
- `PUT /brands/:id`
- `DELETE /brands/:id`

Damage:
- `GET /damage/next-no`
- `GET /damage/approvals/list`
- `POST /damage`
- `GET /damage/:id`
- `PUT /damage/:id/approve`
- `PUT /damage/item/:id`
- `DELETE /damage/item/:id`

Returns:
- `GET /returns/returned-sum/:issueItemId`
- `GET /returns/indents`
- `GET /returns/issued-items/:issueId`
- `POST /returns`
- `PUT /returns/item/:id`
- `DELETE /returns/item/:id`
- `PUT /returns/:id/cancel`

Supplier returns:
- `GET /supplier-returns/grns`
- `GET /supplier-returns/grn-items/:grnId`
- `GET /supplier-returns/returned-sum/:grnItemId`
- `POST /supplier-returns`

Requests:
- `GET /requests/by-date`
- `GET /requests/next-no`
- `GET /requests/approvals/list`
- `POST /requests`
- `GET /requests`
- `GET /requests/:id`
- `PUT /requests/:id/approve`
- `PUT /requests/:id/modify`
- `PUT /requests/:id/cancel`

## Purchase Orders

Prefix: `/api/purchase-orders`
Guard: `auth + license(PURCHASE)`

- `POST /`
- `GET /`
- `GET /approvals/list`
- `GET /by-date`
- `GET /:id/print`
- `GET /:id/details`
- `PUT /:id/modify`
- `GET /:id`
- `PUT /:id`
- `POST /:id/close`
- `PUT /:id/approve`

## Receiving

Prefix: `/api/receiving`
Guard: `auth + license(INVENTORY)`

- `GET /next-grn`
- `GET /by-date`
- `GET /:id`
- `PUT /:id`
- `POST /`
- `GET /`
- `PUT /item/:id`
- `DELETE /item/:id`
- `POST /:id/cancel`

## Suppliers

Prefix: `/api/suppliers`
Guard: `auth + license(SUPPLIER)`

- `POST /`
- `GET /`
- `PUT /:id`
- `DELETE /:id`
- `GET /bills/list`
- `POST /bills/pay`
- `GET /bills/:billId/payments`

## Users

Prefix: `/api/users`
Guard: `auth + license(ADMIN)`

- `GET /:id/permissions`
- `PUT /:id/permissionsupdate`
- `GET /`
- `POST /`
- `PUT /:id`
- `PUT /:id/status`
- `PUT /:id/reset-password`
- `POST /:username/change-password`

## Reports

Prefix: `/api/reports`
Guard: `auth + license(REPORTS)`

- `GET /inventory-dashboard`
- `GET /purchase-orders`
- `GET /return`
- `GET /request`
- `GET /stock-in`
- `GET /stock-out`
- `GET /stock-balance`
- `GET /damage`
- `GET /closing`
- `GET /dmgsummery`
- `GET /expiry`
- `GET /supplier-return`

## Notifications

Prefix: `/api/notifications`
Guard: `auth + license(INVENTORY)`

- `GET /`
- `PUT /:id/read`

## Audit (Route file exists, currently not mounted in `server.js`)

Configured route file prefix:
- `/api/audit`

Available route:
- `GET /`
