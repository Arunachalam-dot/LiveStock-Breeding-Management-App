// src/services/cloudTasks.service.js
const { CloudTasksClient } = require('@google-cloud/tasks');

const client = new CloudTasksClient();

/**
 * Schedules a notification task in Google Cloud Tasks.
 * @param {object} payload - The message payload (fcmToken, title, body, etc.)
 * @param {number} scheduleTimeInSeconds - UTC timestamp in seconds when the task should run
 */
const scheduleNotificationTask = async (payload, scheduleTimeInSeconds) => {
    const projectId = process.env.GOOGLE_CLOUD_PROJECT_ID;
    const location = process.env.GOOGLE_CLOUD_LOCATION || 'us-central1';
    const queue = process.env.GOOGLE_CLOUD_QUEUE || 'notification-queue';
    const url = process.env.WORKER_CALLBACK_URL; // The endpoint Cloud Tasks will call

    if (!projectId || !url) {
        throw new Error('GOOGLE_CLOUD_PROJECT_ID and WORKER_CALLBACK_URL must be set in .env');
    }

    const parent = client.queuePath(projectId, location, queue);

    const task = {
        httpRequest: {
            httpMethod: 'POST',
            url,
            body: Buffer.from(JSON.stringify(payload)).toString('base64'),
            headers: {
                'Content-Type': 'application/json',
            },
            oidcToken: {
                serviceAccountEmail: process.env.GOOGLE_CLOUD_SERVICE_ACCOUNT_EMAIL,
            },
        },
        scheduleTime: {
            seconds: scheduleTimeInSeconds,
        },
    };

    try {
        const [response] = await client.createTask({ parent, task });
        console.log(`Created task ${response.name}`);
        return response;
    } catch (error) {
        console.error('Error creating Cloud Task:', error);
        throw error;
    }
};

module.exports = {
    scheduleNotificationTask,
};
