// src/routes/notifications/routes.js
const express = require('express');
const router = express.Router();
const notificationController = require('../../controllers/notification.controller');
const { protect } = require('../../middleware/auth.middleware');
const { verifyWebhookSecret } = require('../../middleware/webhook-auth.middleware');

// Send notification instantly - protected by app authentication
router.post('/send-instant', protect, notificationController.sendInstant);

// Save a reminder - protected by app authentication (Called by Flutter)
router.post('/remind', protect, notificationController.createReminder);

// Daily trigger - protected by shared secret verification (Called by AWS EventBridge)
router.post('/trigger-daily', verifyWebhookSecret, notificationController.triggerDailyReminders);

module.exports = router;
