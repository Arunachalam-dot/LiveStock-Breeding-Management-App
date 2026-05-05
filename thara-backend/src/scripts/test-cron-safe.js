/**
 * Safe Manual Trigger for Cron Jobs (No Sync)
 * Usage: node src/scripts/test-cron-safe.js
 */
require('dotenv').config();
const { sequelize } = require('../config/database');
const CronService = require('../services/cron.service');

const run = async () => {
    try {
        console.log('\n--- 🚀 Starting SAFE Manual Cron Trigger (No Sync) ---');

        // Use authenticate only, do NOT call connectDB() which triggers sync()
        await sequelize.authenticate();
        console.log('✅ Database connected successfully (No Sync).');

        // Manually trigger the daily processing logic
        console.log('Triggering processDailyReminders()...');

        // Add a small delay to ensure models are loaded if lazy loading is an issue
        // But since we required CronService which required models, it should be fine.

        await CronService.processDailyReminders();

        console.log('\n✅ Cron Logic Execution Finished.');
        await sequelize.close();
        process.exit(0);
    } catch (error) {
        console.error('\n❌ FAILED:', error);
        process.exit(1);
    }
};

run();
