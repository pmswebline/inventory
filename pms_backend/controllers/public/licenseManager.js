async function checkLicense(outlet_id) {
    const sheets = google.sheets({ version: "v4", auth });

    const res = await sheets.spreadsheets.values.get({
        spreadsheetId: SHEET_ID,
        range: "Clients!A:H"
    });

    const row = res.data.values.find(r => r[0] == outlet_id);

    if (!row) {
        console.log("❌ License not found");
        process.exit(1);
    }

    const expiry = new Date(row[5]);
    const today = new Date();

    if (expiry && today > expiry) {
        console.log("❌ License expired");


        await sheets.spreadsheets.values.update({
            spreadsheetId: SHEET_ID,
            range: `Clients!G${rowIndex + 1}`,
            valueInputOption: "RAW",
            requestBody: { values: [["EXPIRED"]] }
        });

        process.exit(1);
    }

    console.log("✅ License valid");
}