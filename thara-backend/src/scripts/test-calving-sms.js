require('dotenv').config();
const OtpService = require('../services/otp.service');

const run = async () => {
    const mobile = process.argv[2];

    if (!mobile) {
        console.error('Please provide a mobile number as an argument.');
        console.error('Usage: node src/scripts/test-calving-sms.js <MOBILE_NUMBER>');
        process.exit(1);
    }

    // Template provided by user:
    // Dear {#var#}, Your {#var#}, is expected to calve between {#var#}. Please prepare accordingly to ensure a smooth process. Best regards, Thara Nutrition

    const farmerName = "Arun";
    const animalName = "Cow-01 (Tag: 1234)";
    const dateRange = "2026-02-10 and 2026-02-15";

    // NOTE: Whitespace and punctuation MUST match exactly!
    const message = `Dear ${farmerName}, Your ${animalName}, is expected to calve between ${dateRange}. Please prepare accordingly to ensure a smooth process. \nBest regards, \nThara Nutrition`;

    console.log(`Sending test Calving Notification to: ${mobile}`);
    console.log(`Message Content: "${message}"`);

    try {
        // Sending WITHOUT templateId/entityId as per support recommendation
        const response = await OtpService.sendSms(mobile, message, null, null);
        console.log('SMS request finished. Provider Response:', response);
    } catch (error) {
        console.error('Failed to send SMS:', error.message);
    }
};

run();
