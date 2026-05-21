const express = require('express');
const router = express.Router();
const pool = require('../db');

// Get user by phone
router.get('/:phone', async (req, res) => {
  try {
    const { phone } = req.params;
    const { rows } = await pool.query('SELECT * FROM users WHERE phone = $1', [phone]);
    if (rows.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Create or update user
router.post('/', async (req, res) => {
  try {
    const { phone, name, dob, gender, avatar_url, role } = req.body;
    // Check if user exists
    const { rows: existingUsers } = await pool.query('SELECT * FROM users WHERE phone = $1', [phone]);

    if (existingUsers.length > 0) {
      // Update
      await pool.query(
        'UPDATE users SET name = $1, dob = $2, gender = $3, avatar_url = $4, role = $5 WHERE phone = $6',
        [name, dob, gender, avatar_url, role || 'customer', phone]
      );
    } else {
      // Insert
      await pool.query(
        'INSERT INTO users (phone, name, dob, gender, avatar_url, role) VALUES ($1, $2, $3, $4, $5, $6)',
        [phone, name, dob, gender, avatar_url, role || 'customer']
      );
    }

    const { rows } = await pool.query('SELECT * FROM users WHERE phone = $1', [phone]);
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Update user profile
router.put('/:phone', async (req, res) => {
  try {
    const { phone } = req.params;
    const { name, dob, gender, avatar_url } = req.body;
    await pool.query('UPDATE users SET name = $1, dob = $2, gender = $3, avatar_url = $4 WHERE phone = $5',
      [name, dob, gender, avatar_url, phone]
    );
    const { rows } = await pool.query('SELECT * FROM users WHERE phone = $1', [phone]);
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
