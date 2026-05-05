require('dotenv').config();
const { sequelize } = require('../config/database');
const db = require('../models');

const syncDatabase = async () => {
  try {
    console.log('Starting database synchronization...');
    
    await sequelize.authenticate();
    console.log('Database connection established');

    /* Sync all models */
    /* Use { force: true } to drop and recreate tables (WARNING: deletes all data) */
    /* Use { alter: true } to alter tables to match models (recommended for development) */
    await sequelize.sync({ alter: true });
    
    console.log('All models synchronized successfully');
    console.log('\n📋 Models synced:');
    console.log('   - Inventory');

    await sequelize.close();
    console.log('\n Database connection closed');
    process.exit(0);
  } catch (error) {
    console.error('Error synchronizing database:', error);
    process.exit(1);
  }
};

syncDatabase();