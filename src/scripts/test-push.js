/**
 * Standalone script to test Push Notifications
 * Usage: node src/scripts/test-push.js <FCM_TOKEN>
 */
require('dotenv').config();
const { sendNotification } = require('../services/notification.service');

const run = async () => {
    const fcmToken = process.argv[2];

    if (!fcmToken) {
        console.error('❌ Error: Please provide an FCM token.');
        console.error('Usage: node src/scripts/test-push.js <FCM_TOKEN>');
        process.exit(1);
    }

    console.log(`\n--- 🚀 Starting Push Notification Test ---`);
    console.log(`Target Token: ${fcmToken.substring(0, 15)}...`);

    try {
        const response = await sendNotification(
            fcmToken,
            '🔥 Test Notification',
            'If you see this, High Priority Push is working! ' + new Date().toLocaleTimeString(),
            {
                type: 'test_notification',
                sent_at: new Date().toISOString()
            }
        );

        console.log('\n✅ SUCCESS!');
        console.log('Provider Response:', response);
        console.log('\n--- Test Finished ---\n');
    } catch (error) {
        console.error('\n❌ FAILED!');
        console.error('Error:', error.message);
    }
};

run();
