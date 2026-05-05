/**
 * Manual Test for OTP Login Flow (SMS Delivery)
 * Usage: node src/scripts/test-otp.js [mobile_number]
 */
require('dotenv').config();
const OtpService = require('../services/otp.service');

const run = async () => {
    try {
        console.log('\n--- 🚀 Starting Manual OTP Test ---');

        // Use provided argument or default to a test number
        const mobile = process.argv[2] || '9361643510'; // Default to user's number from logs if not provided
        const content = '123456';

        console.log(`Testing with Mobile: ${mobile}`);
        console.log(`Testing with OTP: ${content}`);

        console.log('\n[1] Calling OtpService.sendOtp()...');
        const response = await OtpService.sendOtp(mobile, content);

        console.log('\n✅ Call Completed.');
        console.log('--- Provider Response Output ---');
        console.log(JSON.stringify(response, null, 2));
        console.log('--------------------------------');

        process.exit(0);
    } catch (error) {
        console.error('\n❌ FAILED:', error.message);
        if (error.response) {
            console.error('Response Data:', error.response.data);
        }
        process.exit(1);
    }
};

run();
