# Google Script Setup Guide (`script.google.com`) for `rawConfig`

This guide explains how to prepare and verify the Google side for:

```js
const rawConfig = {
  sheetId: "...",
  scriptUrl: "https://script.google.com/macros/s/.../exec",
  emailId: "...",
  emailPass: "...",
  rootFolderId: "..."
};
```

## What each field means

- `sheetId`
  - Google Sheet ID used by your integration.
  - Found in sheet URL:
  - `https://docs.google.com/spreadsheets/d/<sheetId>/edit`

- `scriptUrl`
  - Deployed Google Apps Script Web App `/exec` URL.
  - Format:
  - `https://script.google.com/macros/s/<deployment-id>/exec`

- `emailId`
  - Gmail account used by script/backend for mail actions.

- `emailPass`
  - Gmail App Password (not normal account password).

- `rootFolderId`
  - Google Drive folder ID for backup/output storage.
  - Found in folder URL:
  - `https://drive.google.com/drive/folders/<rootFolderId>`

## Where the Google Script code is found in this project

Primary script code file currently present:
- `D:\inventory\installer\scriptgoogle.txt`

Related backend config source where script values are wired:
- `D:\inventory\pms_backend\build_config.js`
- `D:\inventory\pms_backend\build_configmain.js`

`rawConfig` fields (`sheetId`, `scriptUrl`, `emailId`, `emailPass`, `rootFolderId`) are set in those backend config files and then encrypted into `sysConfig.enc`.

## Step 1: Create Google Sheet

1. Open Google Sheets and create a new sheet.
2. Name it for your project (example: `Inventory Sync`).
3. Copy the sheet ID from browser URL.
4. Save it for `sheetId`.

## Step 2: Create Google Drive root folder

1. Create a Drive folder for backups/sync files.
2. Copy folder ID from URL.
3. Save it for `rootFolderId`.

## Step 3: Create Apps Script project

1. Open [script.google.com](https://script.google.com).
2. Click `New project`.
3. Add your web app code (`doGet`/`doPost` handlers as required by your backend flow).
4. In script settings, confirm timezone and runtime are correct.

## Step 4: Configure script constants

Inside Apps Script, set values matching your sheet/folder:
- Sheet ID -> same as `sheetId`
- Drive folder ID -> same as `rootFolderId`

If your script validates tokens/keys, configure those secrets here too.

## Step 5: Deploy Web App and get `scriptUrl`

1. Click `Deploy` -> `New deployment`.
2. Type: `Web app`.
3. Execute as: account with required Drive/Sheet permissions.
4. Who has access: according to your security policy (usually restricted/internal).
5. Deploy and authorize requested scopes.
6. Copy Web App URL ending with `/exec`.
7. Save this as `scriptUrl`.

## Step 6: Configure Gmail App Password

1. Enable 2-Step Verification on `emailId` account.
2. Generate `App password` from Google Account security settings.
3. Use generated 16-character app password as `emailPass`.
4. Do not use your normal Gmail login password.

## Step 7: Update `rawConfig` and generate encrypted config

In `D:\inventory\pms_backend\build_config.js` (or `build_configmain.js`), set:
- `sheetId`
- `scriptUrl`
- `emailId`
- `emailPass`
- `rootFolderId`

Then generate encrypted system config:

1. Run `build_configmain.exe` (or corresponding script build output).
2. Confirm `sysConfig.enc` is generated in `D:\inventory\pms_backend`.

## Step 8: Verify end-to-end

1. Backend should start with valid `sysConfig.enc`.
2. Trigger one operation that calls script URL.
3. Confirm:
- Script execution appears in Apps Script executions.
- Sheet receives expected updates.
- Drive folder gets expected files.
- Email action works (if used by your flow).

## Troubleshooting

- `scriptUrl` returns access error:
  - Re-check deployment access setting.
  - Re-deploy web app and copy latest `/exec` URL.

- Sheet write fails:
  - Confirm `sheetId` is correct and account has edit access.

- Drive write fails:
  - Confirm `rootFolderId` exists and permissions are granted.

- Email sending fails:
  - Ensure `emailPass` is App Password and not normal password.
  - Re-generate App Password if needed.

- Works in script test, fails in backend:
  - Confirm latest `sysConfig.enc` is deployed with correct values.
