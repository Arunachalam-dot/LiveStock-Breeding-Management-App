require('dotenv').config();
const { sendNotification } = require('../services/notification.service');

const run = async () => {
    const fcmToken = process.argv[2];

    if (!fcmToken) {
        console.error('Please provide an FCM token as an argument.');
        console.error('Usage: node src/scripts/test-notification.js <YOUR_FCM_TOKEN>');
        process.exit(1);
    }

    console.log(`Sending test notification to: ${fcmToken}`);

    try {
        const response = await sendNotification(
            fcmToken,
            'Test Notification',
            'This is a manual test notification from the Thara Backend.',
            { type: 'test_notification', manual: 'true' }
        );
        console.log('Notification sent successfully:', response);
    } catch (error) {
        console.error('Failed to send notification:', error.message);
    }
};

run();
