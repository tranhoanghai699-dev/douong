const express = require('express');
const router = express.Router();
const pool = require('../db');

// Get all vouchers for a user
router.get('/user/:phone', async (req, res) => {
  try {
    const { phone } = req.params;
    const { rows } = await pool.query(
      "SELECT * FROM vouchers WHERE user_phone = $1 AND (is_used = 0 OR is_used IS NULL) AND expiry_date > NOW()",
      [phone]
    );
    res.json(rows);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get voucher by ID
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { rows } = await pool.query('SELECT * FROM vouchers WHERE id = $1', [id]);
    if (rows.length === 0) {
      return res.status(404).json({ error: 'Voucher not found' });
    }
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Use voucher
router.put('/:id/use', async (req, res) => {
  try {
    const { id } = req.params;
    await pool.query('UPDATE vouchers SET is_used = 1 WHERE id = $1', [id]);
    const { rows } = await pool.query('SELECT * FROM vouchers WHERE id = $1', [id]);
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
