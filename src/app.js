// src/app.js
const express = require('express');
const cors = require('cors');
const inventoryRoutes = require('./routes/inventory/routes');

const app = express();

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Routes
const profileRoutes = require('./routes/profile/routes');
const farmersRoutes = require('./routes/farmers/routes');
const animalsRoutes = require('./routes/animals/routes');
const uploadRoutes = require('./routes/upload/routes');

app.use('/api/profile', profileRoutes);
app.use('/api/inventory', inventoryRoutes);
app.use('/api/farmers', farmersRoutes);
app.use('/api/animals', animalsRoutes);
app.use('/api/upload', uploadRoutes);

// Health check route
app.get('/health', (req, res) => {
  res.status(200).json({
    success: true,
    message: 'Server is running',
    timestamp: new Date().toISOString(),
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'Route not found',
  });
});

// Global error handler
app.use((err, req, res, next) => {
  console.error('Error:', err.stack);
  res.status(err.status || 500).json({
    success: false,
    message: err.message || 'Internal server error',
  });
});

module.exports = app;