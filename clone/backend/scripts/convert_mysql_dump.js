const fs = require('fs');
const path = require('path');

const defaultColumnsByTable = {
  addresses: ['id', 'user_phone', 'name', 'phone', 'street', 'ward', 'district', 'city', 'is_default'],
  categories: ['id', 'name', 'sort_order', 'is_active'],
  order_items: ['id', 'order_id', 'product_id', 'name', 'price', 'quantity', 'size', 'ice'],
  orders: ['id', 'user_phone', 'store_id', 'address_id', 'total_price', 'status', 'notes', 'order_date'],
  products: ['id', 'category_id', 'name', 'description', 'old_price', 'new_price', 'is_hot', 'image_url', 'is_active'],
  stores: ['id', 'name', 'address', 'is_active', 'created_at'],
  users: ['phone', 'name', 'dob', 'gender', 'avatar_url', 'role', 'created_at', 'updated_at'],
  vouchers: ['id', 'user_phone', 'code', 'discount_amount', 'min_order_value', 'expiry_date', 'is_used', 'created_at'],
};

const booleanColumnsByTable = {
  addresses: new Set(['is_default']),
  categories: new Set(['is_active']),
  products: new Set(['is_hot', 'is_active']),
  stores: new Set(['is_active']),
  vouchers: new Set(['is_used']),
};

function repairMojibake(value) {
  if (!/[ÃÂÄ]/.test(value)) {
    return value;
  }

  try {
    return Buffer.from(value, 'latin1').toString('utf8');
  } catch (error) {
    return value;
  }
}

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

function splitCsvRow(row) {
  const values = [];
  let current = '';
  let inSingleQuote = false;
  let inDoubleQuote = false;
  let escapeNext = false;

  for (let index = 0; index < row.length; index += 1) {
    const char = row[index];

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

    if (char === ',' && !inSingleQuote && !inDoubleQuote) {
      values.push(current.trim());
      current = '';
      continue;
    }

    current += char;
  }

  if (current.length > 0) {
    values.push(current.trim());
  }

  return values;
}

function normalizeValue(value, isBooleanColumn) {
  const normalized = value.trim();

  if (normalized.toUpperCase() === 'NULL') {
    return 'NULL';
  }

  if (isBooleanColumn) {
    if (normalized === '1' || normalized.toLowerCase() === 'true') return 'TRUE';
    if (normalized === '0' || normalized.toLowerCase() === 'false') return 'FALSE';
  }

  if (normalized.startsWith("'") && normalized.endsWith("'")) {
    const inner = repairMojibake(normalized.slice(1, -1).replace(/''/g, "'"));
    return `'${inner.replace(/'/g, "''")}'`;
  }

  return normalized;
}

function convertInsertStatement(statement) {
  const match = statement.match(/^INSERT INTO\s+`?([a-zA-Z0-9_]+)`?\s*(?:\(([^)]*)\))?\s*VALUES\s*(.+)$/is);
  if (!match) {
    return null;
  }

  const [, tableName, rawColumns, rawValues] = match;
  const columns = rawColumns
    ? rawColumns.split(',').map((column) => column.replace(/`/g, '').trim())
    : defaultColumnsByTable[tableName];

  if (!columns || columns.length === 0) {
    return null;
  }

  const booleanColumns = booleanColumnsByTable[tableName] || new Set();
  const rowMatches = rawValues.trim().replace(/;\s*$/, '').match(/\((?:[^()(]|\([^()]*\))*\)/g);

  if (!rowMatches) {
    return null;
  }

  const convertedRows = rowMatches.map((row) => {
    const inner = row.slice(1, -1);
    const values = splitCsvRow(inner).map((value, index) => {
      const columnName = columns[index];
      return normalizeValue(value, booleanColumns.has(columnName));
    });
    return `(${values.join(', ')})`;
  });

  return `INSERT INTO ${tableName} (${columns.join(', ')}) VALUES ${convertedRows.join(', ')};`;
}

function convertDump(source) {
  const normalizedSource = /[ÃÂÄ]/.test(source) ? repairMojibake(source) : source;
  const statements = splitStatements(normalizedSource);
  const converted = [];

  for (const statement of statements) {
    if (/^INSERT INTO/i.test(statement)) {
      const convertedInsert = convertInsertStatement(statement);
      if (convertedInsert) {
        converted.push(convertedInsert);
      }
    }
  }

  return converted.join('\n\n');
}

function main() {
  const [, , inputPath, outputPath] = process.argv;

  if (!inputPath || !outputPath) {
    console.error('Usage: node scripts/convert_mysql_dump.js <input.sql> <output.sql>');
    process.exit(1);
  }

  const resolvedInput = path.resolve(inputPath);
  const resolvedOutput = path.resolve(outputPath);
  const source = fs.readFileSync(resolvedInput, 'utf8');
  const converted = convertDump(source);
  fs.writeFileSync(resolvedOutput, converted, 'utf8');
  console.log(`Converted dump written to ${resolvedOutput}`);
}

if (require.main === module) {
  main();
}

module.exports = { convertDump };
