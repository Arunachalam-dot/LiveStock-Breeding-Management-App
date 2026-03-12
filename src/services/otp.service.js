const axios = require('axios');
require('dotenv').config();

class OtpService {
    constructor() {
        this.baseUrl = process.env.SMS_API_URL || 'http://pay4sms.in';
        this.token = process.env.SMS_TOKEN;
        this.senderId = process.env.SMS_SENDER_ID;
        this.credit = process.env.SMS_CREDIT || '2';
    }

    /**
     * Sends a generic SMS to the specified mobile number.
     * @param {string} mobileNumber - 10 digit mobile number
     * @param {string} message - The message content
     * @param {string} [templateId] - DLT Template ID
     * @param {string} [entityId] - DLT Entity ID (PE ID)
     */
    async sendSms(mobileNumber, message, templateId = null, entityId = null) {
        // Endpoint: /sendsms/
        // Query Params: token, credit, sender, message, number, template_id, entity_id

        const url = `${this.baseUrl}/sendsms/`;
        const params = {
            token: this.token,
            credit: this.credit,
            sender: this.senderId,
            message: message, // Axios handles URL encoding logic
            number: mobileNumber
        };

        if (templateId) params.template_id = templateId;
        if (entityId) params.entity_id = entityId;

        try {
            console.log(`[OtpService] Sending SMS to ${mobileNumber}...`);
            console.log(`[OtpService] Message Body: "${message}"`); // Log message for Dev/Console visibility
            const response = await axios.get(url, { params });
            console.log('[OtpService] Provider Response:', response.data);
            return response.data;
        } catch (error) {
            console.error('[OtpService] Error sending SMS:', error.message);
            // Don't crash the app, just return null or throw depending on requirement.
            // For now, rethrow so controller knows it failed.
            throw new Error('Failed to send SMS');
        }
    }

    /**
     * Sends an OTP to the specified mobile number.
     * @param {string} mobileNumber - 10 digit mobile number
     * @param {string} otp - The OTP code
     */
    async sendOtp(mobileNumber, otp) {
        // DLT Template Requirement: EXACT MATCH
        // Template: Dear {#var#}, Your OTP for Thara Nutrition is {#var#}. Valid for 5 minutes. - Thara Nutrition
        const message = `Dear User, Your OTP for Thara Nutrition is ${otp}. Valid for 5 minutes.\n- Thara Nutrition`;

        // Support team says no need to pass template_id or entity_id if format matches.
        return await this.sendSms(mobileNumber, message, null, null);
    }

    /**
     * Sends a calving notification to the farmer.
     * @param {string} mobileNumber 
     * @param {string} farmerName 
     * @param {string} animalName 
     * @param {string} dateRange 
     */
    async sendCalvingNotification(mobileNumber, farmerName, animalName, dateRange) {
        // Template: Dear {#var#}, Your {#var#}, is expected to calve between {#var#}. Please prepare accordingly to ensure a smooth process. Best regards, Thara Nutrition
        const message = `Dear ${farmerName}, Your ${animalName}, is expected to calve between ${dateRange}. Please prepare accordingly to ensure a smooth process. Best regards, Thara Nutrition`;
        return await this.sendSms(mobileNumber, message, null, null);
    }

    /**
     * Sends account status update SMS.
     * @param {string} mobileNumber 
     * @param {string} name 
     * @param {string} status - 'approved', 'rejected', or 'under_review'
     */
    async sendAccountStatusSms(mobileNumber, name, status) {
        let message = '';
        const nameToUse = name || 'User';

        let templateId = null;

        switch (status) {
            case 'approved':
                // Template: Dear {#var#}, your registration with Thara Nutrition has been approved successfully. You may now proceed with our services. Best regards, Thara Nutrition
                // Template Id: 1707177071246224670
                message = `Dear ${nameToUse}, your registration with Thara Nutrition has been approved successfully. You may now proceed with our services. Best regards, Thara Nutrition`;
                templateId = '1707177071246224670';
                break;
            case 'rejected':
                // Template: Dear {#var#}, we regret to inform you that your Thara Nutrition registration has not been approved. Please contact our support team for further information. Best regards, Thara Nutrition
                message = `Dear ${nameToUse}, we regret to inform you that your Thara Nutrition registration has not been approved. Please contact our support team for further information. Best regards, Thara Nutrition`;
                break;
            case 'under_review':
                // Template: Dear {#var#}, your Thara Nutrition registration is currently under review. You will be notified once the process is complete. Best regards, Thara Nutrition
                message = `Dear ${nameToUse}, your Thara Nutrition registration is currently under review. You will be notified once the process is complete. Best regards, Thara Nutrition`;
                break;
            default:
                throw new Error('Invalid account status for SMS');
        }

        return await this.sendSms(mobileNumber, message, templateId, null);
    }
    /**
     * Sends AI completion SMS immediately after record creation.
     * @param {string} mobileNumber 
     * @param {string} farmerName 
     * @param {string} animalTag 
     * @param {string} veterinarianName 
     * @param {string} dateOfAi 
     */
    async sendAiCompletionSms(mobileNumber, farmerName, animalTag, veterinarianName, dateOfAi) {
        // Template: Dear {#var#} On {#var#} your animal, {#var#} was artificially inseminated by {#var#}. Please keep track of the necessary care steps. Best Regards, Thara Nutrition
        const message = `Dear ${farmerName} On ${dateOfAi} your animal, ${animalTag} was artificially inseminated by ${veterinarianName}. Please keep track of the necessary care steps. Best Regards, Thara Nutrition`;
        return await this.sendSms(mobileNumber, message, null, null);
    }

    /**
     * Sends daily calving reminder SMS.
     * @param {string} mobileNumber 
     * @param {string} farmerName 
     * @param {string} animalTag 
     * @param {string} dateRange 
     */
    async sendCalvingReminderSms(mobileNumber, farmerName, animalTag, dateRange) {
        // Template: Dear {#var#}, Your {#var#}, is expected to calve between {#var#}. Please prepare accordingly to ensure a smooth process. Best regards, Thara Nutrition
        const message = `Dear ${farmerName}, Your ${animalTag}, is expected to calve between ${dateRange}. Please prepare accordingly to ensure a smooth process. Best regards, Thara Nutrition`;
        return await this.sendSms(mobileNumber, message, null, null);
    }

    /**
     * Sends daily heat/oestrus reminder SMS.
     * @param {string} mobileNumber 
     * @param {string} farmerName 
     * @param {string} animalTag 
     * @param {string} daysSinceAi 
     */
    async sendHeatReminderSms(mobileNumber, farmerName, animalTag, daysSinceAi) {
        // Template: Dear {#var#} It's been {#var#} since the artificial insemination of your {#var#}. Please observe the animal closely for any heat symptoms. Best regards, Thara Nutrition
        const message = `Dear ${farmerName} It's been ${daysSinceAi} since the artificial insemination of your ${animalTag}. Please observe the animal closely for any heat symptoms. Best regards, Thara Nutrition`;
        return await this.sendSms(mobileNumber, message, null, null);
    }
}

module.exports = new OtpService();
