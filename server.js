require('dotenv').config();
const app = require('./src/app');
const { connectDB, closeDB } = require('./src/config/database');
require('./src/services/cron.service'); // Initialize Cron Jobs

const PORT = process.env.PORT || 3000;

const startServer = async () => {
  try {
    /* Connect to database and sync models */
    await connectDB();

    app.listen(PORT, () => {
      console.log(`Server is running on http://localhost:${PORT}`);
      console.log(`Inventory API: http://localhost:${PORT}/api/inventory`);
      console.log(`Health Check: http://localhost:${PORT}/health`);
    });
  } catch (err) {
    console.error('Failed to start server:', err);
    process.exit(1);
  }
};

// node server.js

/* Graceful shutdown */
const shutdown = async (signal) => {
  console.log(`${signal} received. Shutting down gracefully...`);
  await closeDB();
  process.exit(0);
};

process.on('SIGINT', () => shutdown('SIGINT'));
process.on('SIGTERM', () => shutdown('SIGTERM'));

process.on('unhandledRejection', (err) => {
  console.error('Unhandled Promise Rejection:', err);
  shutdown('UNHANDLED_REJECTION');
});

startServer();