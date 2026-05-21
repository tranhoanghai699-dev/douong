const pool = require('../db');

(async () => {
  try {
    const result = await pool.query(
      "SELECT COUNT(*)::int AS total, COUNT(*) FILTER (WHERE image_url IS NOT NULL AND image_url <> '')::int AS with_image FROM products"
    );
    console.log(result.rows[0]);
  } catch (error) {
    console.error(error);
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
})();
