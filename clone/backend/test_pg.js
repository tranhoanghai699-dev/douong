const pool = require('./db');

(async () => {
  try {
    const res = await pool.query('SELECT NOW()');
    console.log('Postgres connected, NOW():', res.rows[0]);
  } catch (err) {
    console.error('Postgres connection failed:', err);
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
})();
