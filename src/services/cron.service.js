const cron = require('node-cron');
const { Op } = require('sequelize');
const { AIRecord, Animal, Farmer, Profile } = require('../models');
const OtpService = require('./otp.service');

class CronService {
    constructor() {
        this.init();
    }

    init() {
        // Schedule task to run every day at 10:00 AM
        cron.schedule('0 10 * * *', async () => {
            console.log('[CronService] Running daily scheduled tasks...');
            await this.processDailyReminders();
        }, {
            timezone: "Asia/Kolkata"
        });

        console.log('[CronService] Initialized (Version 2.4). Schedules are active.');
    }

    async processDailyReminders() {
        try {
            const today = new Date();
            today.setHours(0, 0, 0, 0);

            // Format today as YYYY-MM-DD for comparison if needed, though Sequelize handles Date objects well
            const istDate = new Date().toLocaleString('en-CA', { timeZone: 'Asia/Kolkata' }).split(',')[0];
            console.log(`[CronService v2.4] Processing reminders for date: ${istDate} (IST)`);

            // Calculate the valid range start date (today + 2 days)
            // Trigger 2 days BEFORE the start date.
            const targetDate = new Date(today);
            targetDate.setDate(targetDate.getDate() + 2); // Look ahead 2 days

            const { sendNotification } = require('./notification.service');

            /*
             * 1. CALVING REMINDERS
             * Trigger: If calving_from_date <= today + 2 days AND calving_to_date >= today
             * AND status is 'Success'
             */
            try {
                const calvingRecords = await AIRecord.findAll({
                    where: {
                        calving_from_date: { [Op.lte]: targetDate },
                        calving_to_date: { [Op.gte]: today },
                        status: 'Success',
                        [Op.or]: [
                            { last_calving_reminder_sent: null },
                            { last_calving_reminder_sent: { [Op.ne]: istDate } }
                        ]
                    },
                    include: [
                        {
                            model: Animal,
                            as: 'animal',
                            required: true,
                            include: [{ model: Farmer, as: 'farmer' }]
                        },
                        {
                            model: Profile,
                            as: 'creator',
                            required: false,
                            attributes: ['id', 'fcm_token', 'mobile', 'first_name'] // Added mobile, first_name
                        }
                    ]
                });

                console.log(`[CronService] Found ${calvingRecords.length} records for Calving Reminder.`);

                for (const record of calvingRecords) {
                    if (record.animal && record.animal.farmer) {
                        console.log(`[CronService] Processing Calving Reminder for AI Record ID: ${record.id}`); // Added debug log
                        const farmerName = record.animal.farmer.owner_name;
                        // FIX: Use animal.name instead of pet_id as per request
                        // Fallback to pet_id if name is missing to ensure something is displayed
                        const animalName = record.animal.name || record.animal.pet_id;
                        const farmerMobile = record.animal.farmer.mobile;

                        const fromDate = new Date(record.calving_from_date).toLocaleDateString('en-GB');
                        const toDate = new Date(record.calving_to_date).toLocaleDateString('en-GB');
                        const dateRange = `${fromDate} to ${toDate}`;

                        // 1. Send SMS to Farmer
                        if (farmerMobile) {
                            try {
                                await OtpService.sendCalvingReminderSms(farmerMobile, farmerName, animalName, dateRange);
                                console.log(`[CronService] Sent Calving SMS to Farmer ${farmerMobile}`);
                            } catch (err) {
                                console.error(`[CronService] Failed to send Calving SMS to Farmer ${farmerMobile}:`, err.message);
                            }
                        }

                        // 2. Send Push to Vet (Creator)
                        if (record.creator && record.creator.fcm_token) {
                            try {
                                await sendNotification(
                                    record.creator.fcm_token,
                                    'Calving Alert',
                                    `Action Required: Farmer ${farmerName}'s animal (${animalName}) is expected to calve between ${dateRange}.`,
                                    {
                                        type: 'calving_reminder',
                                        ai_record_id: record.id,
                                        animal_tag: animalName // also update payload
                                    }
                                );
                                console.log(`[CronService] Sent Calving Push to Vet ${record.creator.id}`);
                            } catch (pushErr) {
                                console.error(`[CronService] Failed to send Calving Push to Vet:`, pushErr.message);
                            }
                        }

                        // Mark reminder as sent for today
                        await record.update({ last_calving_reminder_sent: istDate });
                    }
                }
            } catch (calvingErr) {
                console.error('[CronService] Error processing Calving Reminders:', calvingErr);
            }

            /*
             * 2. HEAT / OESTRUS REMINDERS
             * Trigger: If oestrus_from_date <= today + 2 days AND oestrus_to_date >= today
             * AND status is 'Injected' (before pregnancy confirmation)
             */
            try {
                const heatRecords = await AIRecord.findAll({
                    where: {
                        oestrus_from_date: { [Op.lte]: targetDate },
                        oestrus_to_date: { [Op.gte]: today },
                        status: 'Injected',
                        [Op.or]: [
                            { last_heat_reminder_sent: null },
                            { last_heat_reminder_sent: { [Op.ne]: istDate } }
                        ]
                    },
                    include: [
                        {
                            model: Animal,
                            as: 'animal',
                            required: true,
                            include: [{ model: Farmer, as: 'farmer' }]
                        },
                        {
                            model: Profile,
                            as: 'creator',
                            required: false,
                            attributes: ['id', 'fcm_token', 'mobile', 'first_name']
                        }
                    ]
                });

                console.log(`[CronService] Found ${heatRecords.length} records for Heat Reminder.`);

                for (const record of heatRecords) {
                    if (record.animal && record.animal.farmer) {
                        const farmerName = record.animal.farmer.owner_name;
                        // FIX: Use animal.name
                        const animalName = record.animal.name || record.animal.pet_id;
                        const farmerMobile = record.animal.farmer.mobile;

                        const dateOfAi = new Date(record.date_of_ai);
                        const diffTime = Math.abs(today - dateOfAi);
                        const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
                        const daysText = `${diffDays} days`;

                        // 1. Send SMS to Farmer
                        if (farmerMobile) {
                            try {
                                await OtpService.sendHeatReminderSms(farmerMobile, farmerName, animalName, daysText);
                                console.log(`[CronService] Sent Heat SMS to Farmer ${farmerMobile}`);
                            } catch (err) {
                                console.error(`[CronService] Failed to send Heat SMS to Farmer ${farmerMobile}:`, err.message);
                            }
                        }

                        // 2. Send Push to Vet (Creator)
                        if (record.creator && record.creator.fcm_token) {
                            try {
                                await sendNotification(
                                    record.creator.fcm_token,
                                    'Heat/Oestrus Alert',
                                    `Action Required: Check for heat symptoms. It's been ${daysText} since AI for Farmer ${farmerName}'s animal (${animalName}).`,
                                    {
                                        type: 'heat_reminder',
                                        ai_record_id: record.id,
                                        animal_tag: animalName,
                                        days_since_ai: String(diffDays)
                                    }
                                );
                                console.log(`[CronService] Sent Heat Push to Vet ${record.creator.id}`);
                            } catch (pushErr) {
                                console.error(`[CronService] Failed to send Heat Push to Vet:`, pushErr.message);
                            }
                        }

                        // Mark reminder as sent for today
                        await record.update({ last_heat_reminder_sent: istDate });
                    }
                }
            } catch (heatErr) {
                console.error('[CronService] Error processing Heat Reminders:', heatErr);
            }

        } catch (error) {
            console.error('[CronService] Error processing daily reminders:', error);
        }
    }
}

module.exports = new CronService();
