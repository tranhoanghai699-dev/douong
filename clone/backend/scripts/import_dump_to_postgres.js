const fs = require('fs');
const path = require('path');
const pool = require('../db');
const { convertDump } = require('./convert_mysql_dump');

function splitStatements(source) {
  const statements = [];
  let current = '';
  let inSingleQuote = false;
  let inDoubleQuote = false;
  let escapeNext = false;

  for (let index = 0; index < source.length; index += 1) {
    const char = source[index];

    if (escapeNext) {
      current += char;
      escapeNext = false;
      continue;
    }

    if (char === '\\') {
      current += char;
      escapeNext = true;
      continue;
    }

    if (char === "'" && !inDoubleQuote) {
      inSingleQuote = !inSingleQuote;
      current += char;
      continue;
    }

    if (char === '"' && !inSingleQuote) {
      inDoubleQuote = !inDoubleQuote;
      current += char;
      continue;
    }

    if (char === ';' && !inSingleQuote && !inDoubleQuote) {
      const trimmed = current.trim();
      if (trimmed) {
        statements.push(trimmed);
      }
      current = '';
      continue;
    }

    current += char;
  }

  const tail = current.trim();
  if (tail) {
    statements.push(tail);
  }

  return statements;
}

function readSqlFile(filePath) {
  return fs.readFileSync(path.resolve(filePath), 'utf8');
}

async function runStatements(statements, label) {
  for (let index = 0; index < statements.length; index += 1) {
    const statement = statements[index];
    await pool.query(statement);
    if ((index + 1) % 20 === 0 || index === statements.length - 1) {
      console.log(`${label}: ${index + 1}/${statements.length}`);
    }
  }
}

async function importSchema(schemaPath) {
  const raw = readSqlFile(schemaPath).replace(/^--.*$/gm, '');
  const statements = (raw.match(/CREATE TABLE[\s\S]*?;/gi) || [])
    .map((statement) =>
      statement
        .replace(/`/g, '')
        .replace(/COLLATE\s+[^\s,)+]+/gi, '')
        .replace(/ENGINE=\w+/gi, '')
        .replace(/DEFAULT CHARSET=[^\s]+/gi, '')
        .replace(/AUTO_INCREMENT=\d+/gi, '')
        .replace(/tinyint\(1\)/gi, 'boolean')
        .replace(/enum\(([^)]+)\)/gi, 'text')
        .replace(/\s+/g, ' ')
        .trim()
    )
    .filter(Boolean)
    .map((statement) => (statement.endsWith(';') ? statement : `${statement};`));

  await runStatements(statements, 'Schema');
}

async function importData(dataPath) {
  const raw = readSqlFile(dataPath);
  const statements = splitStatements(raw).filter((statement) => /^INSERT INTO/i.test(statement));
  await runStatements(statements, 'Data');
}

async function main() {
  const [, , schemaPath, dataPath] = process.argv;

  if (!schemaPath || !dataPath) {
    console.error('Usage: node scripts/import_dump_to_postgres.js <schema.sql> <data.sql>');
    process.exit(1);
  }

  try {
    await importSchema(schemaPath);
    await importData(dataPath);
    console.log('Import completed successfully');
  } catch (error) {
    console.error('Import failed:', error);
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
}

if (require.main === module) {
  main();
}
