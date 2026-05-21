const express = require('express');
const router = express.Router();
const pool = require('../db');

// Get all orders for a user
router.get('/user/:phone', async (req, res) => {
  try {
    const { phone } = req.params;
    const { rows } = await pool.query(
      'SELECT * FROM orders WHERE user_phone = $1 ORDER BY order_date DESC',
      [phone]
    );
    res.json(rows);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get order by ID
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { rows: orders } = await pool.query('SELECT * FROM orders WHERE id = $1', [id]);
    if (orders.length === 0) {
      return res.status(404).json({ error: 'Order not found' });
    }
    const { rows: items } = await pool.query('SELECT * FROM order_items WHERE order_id = $1', [id]);
    res.json({
      ...orders[0],
      items: items
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Create order
router.post('/', async (req, res) => {
  try {
    const { id, user_phone, store_id, address_id, total_price, status, notes, items } = req.body;
    // Insert order
    await pool.query(
      'INSERT INTO orders (id, user_phone, store_id, address_id, total_price, status, notes) VALUES ($1, $2, $3, $4, $5, $6, $7)',
      [id, user_phone, store_id, address_id, total_price, status || 'pending', notes || '']
    );

    // Insert order items
    if (items && items.length > 0) {
      for (const item of items) {
        await pool.query(
          'INSERT INTO order_items (id, order_id, product_id, name, price, quantity, size, ice) VALUES ($1, $2, $3, $4, $5, $6, $7, $8)',
          [item.id, id, item.product_id, item.name, item.price, item.quantity, item.size, item.ice]
        );
      }
    }

    res.status(201).json({ id: id, message: 'Order created successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Update order status
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;
    await pool.query('UPDATE orders SET status = $1 WHERE id = $2', [status, id]);
    const { rows } = await pool.query('SELECT * FROM orders WHERE id = $1', [id]);
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
