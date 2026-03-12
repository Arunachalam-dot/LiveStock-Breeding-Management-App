/**
 * Manual Trigger for Cron Jobs
 * Usage: node src/scripts/test-cron.js
 */
require('dotenv').config();
const { connectDB, closeDB } = require('../config/database');
const CronService = require('../services/cron.service');

const run = async () => {
    try {
        await connectDB();
        console.log('\n--- 🚀 Starting Manual Cron Trigger ---');

        // Manually trigger the daily processing logic
        console.log('Triggering processDailyReminders()...');
        await CronService.processDailyReminders();

        console.log('\n✅ Cron Logic Execution Finished.');
        await closeDB();
        process.exit(0);
    } catch (error) {
        console.error('\n❌ FAILED:', error);
        process.exit(1);
    }
};

run();
