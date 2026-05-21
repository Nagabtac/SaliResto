const express = require('express');
const { Pool } = require('pg');
const cors = require('cors');

const app = express();
const port = 3001;

// Middleware
app.use(cors());
app.use(express.json());

// PostgreSQL connection
const pool = new Pool({
  host: 'localhost',
  port: 5432,
  database: 'sali_resto',
  user: 'postgres',
  password: '1234',
});

// Initialize database table
async function initDatabase() {
  try {
    await pool.query(`
      CREATE TABLE IF NOT EXISTS reviews (
        id TEXT PRIMARY KEY,
        restaurant_id TEXT NOT NULL,
        user_name TEXT NOT NULL,
        user_email TEXT NOT NULL,
        rating INTEGER NOT NULL,
        comment TEXT NOT NULL,
        created_at TIMESTAMP NOT NULL
      )
    `);
    
    await pool.query(`
      CREATE INDEX IF NOT EXISTS idx_reviews_restaurant 
      ON reviews(restaurant_id)
    `);
    
    console.log('Database initialized');
  } catch (err) {
    console.error('Database init error:', err);
  }
}

initDatabase();

// API Routes

// Get all reviews for a restaurant
app.get('/api/reviews/:restaurantId', async (req, res) => {
  try {
    const { restaurantId } = req.params;
    const result = await pool.query(
      'SELECT * FROM reviews WHERE restaurant_id = $1 ORDER BY created_at DESC',
      [restaurantId]
    );
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to fetch reviews' });
  }
});

// Add a new review
app.post('/api/reviews', async (req, res) => {
  try {
    const { id, restaurant_id, user_name, user_email, rating, comment, created_at } = req.body;
    
    await pool.query(
      'INSERT INTO reviews (id, restaurant_id, user_name, user_email, rating, comment, created_at) VALUES ($1, $2, $3, $4, $5, $6, $7)',
      [id, restaurant_id, user_name, user_email, rating, comment, created_at]
    );
    
    res.json({ success: true, message: 'Review added' });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to add review' });
  }
});

// Get average rating for a restaurant
app.get('/api/reviews/:restaurantId/average', async (req, res) => {
  try {
    const { restaurantId } = req.params;
    const result = await pool.query(
      'SELECT AVG(rating) as avg_rating, COUNT(*) as count FROM reviews WHERE restaurant_id = $1',
      [restaurantId]
    );
    
    const avgRating = result.rows[0].avg_rating || 5.0;
    const count = parseInt(result.rows[0].count);
    
    res.json({ average: parseFloat(avgRating), count });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to get average rating' });
  }
});

// Delete a review
app.delete('/api/reviews/:reviewId', async (req, res) => {
  try {
    const { reviewId } = req.params;
    await pool.query('DELETE FROM reviews WHERE id = $1', [reviewId]);
    res.json({ success: true, message: 'Review deleted' });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to delete review' });
  }
});

app.listen(port, () => {
  console.log(`SaLi Resto API running on http://localhost:${port}`);
});
