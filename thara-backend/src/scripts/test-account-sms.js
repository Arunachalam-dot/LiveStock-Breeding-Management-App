require('dotenv').config();
const OtpService = require('../services/otp.service');

const run = async () => {
    const mobile = process.argv[2];

    if (!mobile) {
        console.error('Please provide a mobile number as an argument.');
        console.error('Usage: node src/scripts/test-account-sms.js <MOBILE_NUMBER>');
        process.exit(1);
    }

    const testUser = "Arunachalam";

    console.log(`\n--- Starting SMS Template Verification for ${mobile} ---\n`);

    try {
        // 1. Test OTP (New template: 5 minutes + Dash)
        console.log('1. Sending OTP (5 mins + Dash)...');
        const otpRes = await OtpService.sendOtp(mobile, "123456");
        console.log('OTP Result:', otpRes);

        // 2. Test Approval
        console.log('\n2. Sending Account Approved SMS...');
        const appRes = await OtpService.sendAccountStatusSms(mobile, testUser, 'approved');
        console.log('Approval Result:', appRes);

        // 3. Test Rejection
        console.log('\n3. Sending Account Rejected SMS...');
        const rejRes = await OtpService.sendAccountStatusSms(mobile, testUser, 'rejected');
        console.log('Rejection Result:', rejRes);

        // 4. Test Under Review
        console.log('\n4. Sending Account Under Review SMS...');
        const revRes = await OtpService.sendAccountStatusSms(mobile, testUser, 'under_review');
        console.log('Under Review Result:', revRes);

        console.log('\n--- Verification Finished ---');
    } catch (error) {
        console.error('\nVerification Error:', error.message);
    }
};

run();
