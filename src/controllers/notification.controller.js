// src/controllers/notification.controller.js
const { sendNotification } = require('../services/notification.service');
const Reminder = require('../models/reminder.model');
const { Op } = require('sequelize');

/**
 * Creates a reminder in the database.
 * POST /api/notifications/remind
 */
const createReminder = async (req, res) => {
    try {
        const { fcmToken, messageTitle, messageBody, deadlineDate } = req.body;

        if (!fcmToken || !messageTitle || !messageBody || !deadlineDate) {
            return res.status(400).json({
                success: false,
                message: 'Missing required fields: fcmToken, messageTitle, messageBody, deadlineDate',
            });
        }

        const reminder = await Reminder.create({
            fcm_token: fcmToken,
            title: messageTitle,
            body: messageBody,
            deadline_date: deadlineDate,
        });

        res.status(201).json({
            success: true,
            message: 'Reminder saved to database',
            reminderId: reminder.id,
        });
    } catch (error) {
        console.error('Error in createReminder:', error);
        res.status(500).json({
            success: false,
            message: error.message || 'Internal server error',
        });
    }
};

/**
 * Triggered daily to send notifications for deadlines in 2 days.
 * POST /api/notifications/trigger-daily
 */
const triggerDailyReminders = async (req, res) => {
    try {
        console.log('--- Starting Daily Reminder Check ---');

        // Calculate the target date (Today + 2 days)
        const targetDate = new Date();
        targetDate.setDate(targetDate.getDate() + 2);
        const targetDateString = targetDate.toISOString().split('T')[0];

        console.log(`Searching for deadlines on: ${targetDateString}`);

        // Find all pending reminders for that date
        const reminders = await Reminder.findAll({
            where: {
                deadline_date: targetDateString,
                status: 'pending'
            }
        });

        console.log(`Found ${reminders.length} reminders to send.`);

        let successCount = 0;
        let failCount = 0;

        for (const reminder of reminders) {
            try {
                await sendNotification(reminder.fcm_token, reminder.title, reminder.body);

                // Update status to 'sent'
                reminder.status = 'sent';
                await reminder.save();
                successCount++;
            } catch (err) {
                console.error(`Failed to send reminder ${reminder.id}:`, err.message);
                failCount++;
            }
        }

        res.status(200).json({
            success: true,
            message: 'Daily reminder process completed',
            processed: reminders.length,
            sent: successCount,
            failed: failCount
        });
    } catch (error) {
        console.error('Error in triggerDailyReminders:', error);
        res.status(500).json({
            success: false,
            message: error.message || 'Internal server error',
        });
    }
};

/**
 * Sends a push notification instantly.
 * POST /api/notifications/send-instant
 */
const sendInstant = async (req, res) => {
    try {
        const { fcmToken, messageTitle, messageBody, data } = req.body;

        if (!fcmToken || !messageTitle || !messageBody) {
            return res.status(400).json({
                success: false,
                message: 'Missing required fields: fcmToken, messageTitle, messageBody',
            });
        }

        const response = await sendNotification(fcmToken, messageTitle, messageBody, data);

        res.status(200).json({
            success: true,
            message: 'Notification sent successfully',
            response,
        });
    } catch (error) {
        console.error('Error in sendInstant:', error);
        res.status(500).json({
            success: false,
            message: error.message || 'Error sending notification',
        });
    }
};

module.exports = {
    createReminder,
    triggerDailyReminders,
    sendInstant,
};
