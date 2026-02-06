require('dotenv').config();
const OtpService = require('../services/otp.service');

const run = async () => {
    const mobile = process.argv[2];

    if (!mobile) {
        console.error('Please provide a mobile number as an argument.');
        console.error('Usage: node src/scripts/test-otp.js <MOBILE_NUMBER>');
        process.exit(1);
    }

    console.log(`Sending test OTP to: ${mobile}`);

    try {
        const otp = Math.floor(100000 + Math.random() * 900000).toString();
        const response = await OtpService.sendOtp(mobile, otp);
        console.log('OTP sent successfully. Provider Response:', response);
    } catch (error) {
        console.error('Failed to send OTP:', error.message);
    }
};

run();
