const { Sequelize } = require("sequelize");
const loadConfig = require("../utils/decryptConfig");

async function ensureDatabase() {
    const config = loadConfig();

    // ✅ validation
    if (!config.db_database) throw new Error("❌ db_database missing");
    if (!config.db_user) throw new Error("❌ db_user missing");
    if (!config.db_password) throw new Error("❌ db_password missing");

    const dbName = config.db_database;
    const host = config.db_host || "127.0.0.1";

    const portsToTry = [
        Number(config.db_port) || 5432,
        5432,
        5433
    ];

    let connected = false;

    // ✅ Try to connect directly to isolated database!
    for (const port of portsToTry) {
        let sequelize;
        try {
            sequelize = new Sequelize(
                dbName,
                config.db_user,
                config.db_password,
                {
                    host: host,
                    port: port,
                    dialect: "postgres",
                    logging: false,
                    dialectOptions: {
                        connectTimeout: 3000
                    }
                }
            );

            await sequelize.authenticate();

            console.log(`✅ Database '${dbName}' is verified and accessible on ${host}:${port}`);

            connected = true;
            break;

        } catch (err) {
            console.log(`❌ Failed on port ${port}: ${err.message}`);
        } finally {
            if (sequelize) {
                await sequelize.close();
            }
        }
    }

    if (!connected) {
        throw new Error(`❌ Unable to connect to the database '${dbName}'. Please check credentials or run the configuration tool.`);
    }
}

module.exports = ensureDatabase;