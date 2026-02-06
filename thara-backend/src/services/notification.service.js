// src/services/notification.service.js
const admin = require('firebase-admin');

// Note: firebase-admin should be initialized once. 
// Ideally in a config file, but we'll do it here for now or in a separate config.

const initializeFirebase = () => {
    if (admin.apps.length === 0) {
        try {
            // Try to load from environment variable or file
            if (process.env.FIREBASE_SERVICE_ACCOUNT) {
                const serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT);
                admin.initializeApp({
                    credential: admin.credential.cert(serviceAccount),
                });
            } else {
                try {
                    const serviceAccount = require('../../firebase-adminsdk.json');
                    admin.initializeApp({
                        credential: admin.credential.cert(serviceAccount),
                    });
                } catch (e) {
                    console.warn('Firebase Admin SDK could not be initialized: FIREBASE_SERVICE_ACCOUNT env or firebase-adminsdk.json missing.');
                }
            }
        } catch (error) {
            console.error('Error initializing Firebase Admin SDK:', error);
        }
    }
};

initializeFirebase();

/**
 * Sends a push notification immediately.
 * @param {string} fcmToken - Device token
 * @param {string} title - Notification title
 * @param {string} body - Notification body
 * @param {object} data - Optional data payload
 */
const sendNotification = async (fcmToken, title, body, data = {}) => {
    // Standardize data payload: all values must be strings for FCM V1 data block
    const formattedData = {};
    if (data) {
        Object.keys(data).forEach(key => {
            formattedData[key] = String(data[key]);
        });
    }

    // Ensure core fields are in data for Flutter packages that prefer it
    formattedData.title = title;
    formattedData.body = body;
    formattedData.click_action = 'FLUTTER_NOTIFICATION_CLICK';
    formattedData.sent_time = String(Date.now()); // Ensure uniqueness to prevent collapsing

    const message = {
        notification: {
            title,
            body,
        },
        data: formattedData,
        token: fcmToken,
        android: {
            priority: 'high',
            notification: {
                sound: 'default',
                priority: 'high',
                channelId: 'high_importance_channel',
                channel_id: 'high_importance_channel',
                clickAction: 'FLUTTER_NOTIFICATION_CLICK',
                click_action: 'FLUTTER_NOTIFICATION_CLICK'
            },
        },
        apns: {
            payload: {
                aps: {
                    contentAvailable: true,
                    mutableContent: true,
                    sound: 'default',
                    category: 'FLUTTER_NOTIFICATION_CLICK'
                },
            },
        },
    };

    try {
        console.log(`[NotificationService] Preparing to send push to: ${fcmToken.substring(0, 15)}...`);
        console.log('[NotificationService] FULL PAYLOAD:', JSON.stringify(message, null, 2));

        const response = await admin.messaging().send(message);

        console.log('[NotificationService] SUCCESS. FCM ID:', response);
        return response;
    } catch (error) {
        console.error('[NotificationService] ERROR sending push:', error.message);
        throw error;
    }
};

module.exports = {
    sendNotification,
};


