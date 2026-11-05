const fs = require("fs");
const path = require("path");
const readline = require("readline");
const { once } = require("events");

const aclOrOwnershipCommand = /^\s*(?:ALTER\s+DEFAULT\s+PRIVILEGES\b|GRANT\b|REVOKE\b|SET\s+SESSION\s+AUTHORIZATION\b|ALTER\s+(?:TABLE|SEQUENCE|VIEW|MATERIALIZED\s+VIEW|FOREIGN\s+TABLE|FUNCTION|PROCEDURE|SCHEMA|DATABASE|TYPE|DOMAIN|LARGE\s+OBJECT)\b.*\bOWNER\s+TO\b)/i;
const dropCommand = /^(\s*DROP\s+(?:MATERIALIZED\s+VIEW|FOREIGN\s+DATA\s+WRAPPER|FOREIGN\s+TABLE|EVENT\s+TRIGGER|TEXT\s+SEARCH\s+(?:CONFIGURATION|DICTIONARY|PARSER|TEMPLATE)|OPERATOR\s+(?:CLASS|FAMILY)|USER\s+MAPPING|ACCESS\s+METHOD|AGGREGATE|COLLATION|CONVERSION|DATABASE|DOMAIN|EXTENSION|FUNCTION|INDEX|LANGUAGE|POLICY|PROCEDURE|PUBLICATION|RULE|SCHEMA|SEQUENCE|SERVER|STATISTICS|SUBSCRIPTION|TABLE|TABLESPACE|TRIGGER|TYPE|VIEW)\s+)(?!IF\s+EXISTS\b)(.*)$/i;

async function sanitizeRestoreSql(inputPath, outputPath) {
    await fs.promises.mkdir(path.dirname(outputPath), { recursive: true });

    const input = fs.createReadStream(inputPath, { encoding: "utf8" });
    const lines = readline.createInterface({ input, crlfDelay: Infinity });
    const output = fs.createWriteStream(outputPath, { encoding: "utf8" });
    const finished = new Promise((resolve, reject) => {
        output.once("finish", resolve);
        output.once("error", reject);
    });

    let insideCopyData = false;
    let removedCommands = 0;
    let guardedDropCommands = 0;
    let guardedAlterDrops = 0;
    let guardedAlterTables = 0;

    try {
        for await (const line of lines) {
            if (insideCopyData) {
                if (line === "\\.") insideCopyData = false;
            } else if (aclOrOwnershipCommand.test(line)) {
                removedCommands += 1;
                continue;
            } else if (/^COPY\s+.+\s+FROM\s+stdin;\s*$/i.test(line)) {
                insideCopyData = true;
            }

            let safeLine = line;
            if (!(insideCopyData && line !== "\\.")) {
                safeLine = safeLine.replace(dropCommand, (_command, prefix, remainder) => {
                    guardedDropCommands += 1;
                    return `${prefix}IF EXISTS ${remainder}`;
                });
                safeLine = safeLine.replace(/\bDROP\s+CONSTRAINT\s+(?:IF\s+EXISTS\s+)?([^;]+);/gi, (_command, target) => {
                    guardedAlterDrops += 1;
                    const cascadeTarget = /\bCASCADE\s*$/i.test(target.trim())
                        ? target.trim()
                        : `${target.trimEnd()} CASCADE`;
                    return `DROP CONSTRAINT IF EXISTS ${cascadeTarget};`;
                });
                safeLine = safeLine.replace(/\bDROP\s+COLUMN\s+(?!IF\s+EXISTS\b)/gi, () => {
                    guardedAlterDrops += 1;
                    return "DROP COLUMN IF EXISTS ";
                });
                safeLine = safeLine.replace(/^(\s*ALTER\s+TABLE\s+)(?!IF\s+EXISTS\b)/i, (_command, prefix) => {
                    guardedAlterTables += 1;
                    return `${prefix}IF EXISTS `;
                });
            }

            if (!output.write(`${safeLine}\n`)) await once(output, "drain");
        }

        output.end();
        await finished;
        return { outputPath, removedCommands, guardedDropCommands, guardedAlterDrops, guardedAlterTables };
    } catch (error) {
        lines.close();
        input.destroy();
        output.destroy();
        throw error;
    }
}

module.exports = { sanitizeRestoreSql };
