const express = require('express');
const router = express.Router();
const pool = require('../db');

// Get all addresses for a user
router.get('/user/:phone', async (req, res) => {
  try {
    const { phone } = req.params;
    const { rows } = await pool.query(
      'SELECT * FROM addresses WHERE user_phone = $1 ORDER BY is_default DESC',
      [phone]
    );
    res.json(rows);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get address by ID
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { rows } = await pool.query('SELECT * FROM addresses WHERE id = $1', [id]);
    if (rows.length === 0) {
      return res.status(404).json({ error: 'Address not found' });
    }
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Create address
router.post('/', async (req, res) => {
  try {
    const { id, user_phone, name, phone, street, ward, district, city, is_default } = req.body;
    // If marking as default, unset other defaults
    if (is_default) {
      await pool.query('UPDATE addresses SET is_default = 0 WHERE user_phone = $1', [user_phone]);
    }

    await pool.query(
      'INSERT INTO addresses (id, user_phone, name, phone, street, ward, district, city, is_default) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)',
      [id, user_phone, name, phone, street, ward, district, city, is_default ? 1 : 0]
    );

    res.status(201).json({ id: id, message: 'Address created successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Update address
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { name, phone, street, ward, district, city, is_default, user_phone } = req.body;
    if (is_default) {
      await pool.query('UPDATE addresses SET is_default = 0 WHERE user_phone = $1', [user_phone]);
    }

    await pool.query(
      'UPDATE addresses SET name = $1, phone = $2, street = $3, ward = $4, district = $5, city = $6, is_default = $7 WHERE id = $8',
      [name, phone, street, ward, district, city, is_default ? 1 : 0, id]
    );

    const { rows } = await pool.query('SELECT * FROM addresses WHERE id = $1', [id]);
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Delete address
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    await pool.query('DELETE FROM addresses WHERE id = $1', [id]);
    res.json({ message: 'Address deleted successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
