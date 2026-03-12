const OtpService = require('../services/otp.service');
const { Otp, Profile } = require('../models');
const ProfileService = require('../services/profile.service');
const { Op } = require('sequelize');

class AuthController {
    // POST /api/auth/send-otp
    static async sendOtp(req, res) {
        try {
            let { mobile } = req.body;

            if (!mobile) {
                return res.status(400).json({
                    success: false,
                    message: 'Mobile number is required',
                });
            }

            // Sanitize mobile number: remove non-digits, keep last 10
            mobile = mobile.replace(/\D/g, '').slice(-10);

            if (mobile.length !== 10) {
                return res.status(400).json({
                    success: false,
                    message: 'Invalid mobile number format. Please provide 10 digits.',
                });
            }

            // Generate 6 digit OTP
            const otp = Math.floor(100000 + Math.random() * 900000).toString();

            // Calculate expiration (e.g. 10 minutes from now)
            const expiresAt = new Date(Date.now() + 10 * 60 * 1000);

            // Store OTP in database (Upsert or Create new)
            // We can invalidate previous OTPs for this number or just create a new one. 
            // A simple approach is to create a new record. Cleanup can happen via cron or hook.
            // For stricter security, delete old unverified ones first.
            await Otp.destroy({ where: { mobile } });

            await Otp.create({
                mobile,
                otp,
                expires_at: expiresAt,
                is_verified: false
            });

            // Send SMS
            await OtpService.sendOtp(mobile, otp);

            res.status(200).json({
                success: true,
                message: 'OTP sent successfully',
            });
        } catch (err) {
            console.error('Error in sendOtp:', err);
            res.status(500).json({
                success: false,
                message: err.message || 'Failed to send OTP',
            });
        }
    }

    // POST /api/auth/verify-otp
    static async verifyOtp(req, res) {
        try {
            let { mobile, otp } = req.body;

            if (!mobile || !otp) {
                return res.status(400).json({
                    success: false,
                    message: 'Mobile number and OTP are required',
                });
            }

            // Sanitize mobile number: match sendOtp format
            mobile = mobile.replace(/\D/g, '').slice(-10);

            // Find the OTP record
            const otpRecord = await Otp.findOne({
                where: {
                    mobile,
                    otp,
                    expires_at: { [Op.gt]: new Date() }, // Check not expired
                    is_verified: false // Ensure not already used
                }
            });

            if (!otpRecord) {
                return res.status(400).json({
                    success: false,
                    message: 'Invalid or expired OTP',
                });
            }

            // Mark OTP as verified
            await otpRecord.update({ is_verified: true });
            // Or destroy it directly
            await otpRecord.destroy();

            // Check if user exists to login or just return success
            const { exists, profile } = await ProfileService.checkProfileExists({ mobile });

            let token = null;
            let user = null;

            if (exists && profile) {
                // If user exists, login
                user = profile;

                // Invalidate old tokens? (Optional)
                await user.update({ last_login: new Date() });

                token = ProfileService.generateToken(user.getJWTPayload());

                // Sign URLs
                await ProfileService._signProfileUrls(user);
            }

            // If user doesn't exist, we still verify successfully, frontend will then navigate to registration page
            // Or we can return a temporary token for registration if needed. 
            // For now, mirroring existing flow logic where verification is decoupled from comprehensive login if user is new.
            // But user requested: "If Valid: Delete/Invalidate, Generate Auth Token (JWT)".

            res.status(200).json({
                success: true,
                message: 'OTP verified successfully',
                is_existing_user: exists,
                token: token, // Null if user doesn't exist
                user: user    // Null if user doesn't exist
            });
        } catch (err) {
            console.error('Error in verifyOtp:', err);
            res.status(500).json({
                success: false,
                message: err.message || 'Failed to verify OTP',
            });
        }
    }
}

module.exports = AuthController;
