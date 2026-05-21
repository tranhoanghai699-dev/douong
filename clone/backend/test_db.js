const pool = require('./db');

(async ()=>{
  try{
    const conn = await pool.getConnection();
    const [rows] = await conn.query('SELECT COUNT(*) as c FROM products');
    console.log('Products count:', rows[0].c);
    conn.release();
    process.exit(0);
  }catch(e){
    console.error('DB test error:', e);
    process.exit(1);
  }
})();
