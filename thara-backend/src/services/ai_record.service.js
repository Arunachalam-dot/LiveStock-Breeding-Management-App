const { AIRecord, Animal, Profile, CalvingPeriod, Farmer } = require('../models');
const { Op } = require('sequelize');
const UploadService = require('./upload.service');
const InventoryService = require('./inventory.service');
const OtpService = require('./otp.service');

class AIRecordService {

    // Generate next AI ID like AI-001, AI-002, etc.
    static async generateNextAiId() {
        try {
            const lastRecord = await AIRecord.findOne({
                where: {
                    ai_id: {
                        [Op.regexp]: '^AI-[0-9]+$'
                    }
                },
                order: [['created_at', 'DESC']]
            });

            let nextNum = 1;
            if (lastRecord && lastRecord.ai_id) {
                const parts = lastRecord.ai_id.split('-');
                if (parts.length === 2) {
                    const currentNum = parseInt(parts[1], 10);
                    if (!isNaN(currentNum)) {
                        nextNum = currentNum + 1;
                    }
                }
            }

            return `AI-${String(nextNum).padStart(3, '0')}`;
        } catch (err) {
            return `AI-${Date.now()}`;
        }
    }

    // Calculate dates based on CalvingPeriod master data
    static async calculateDates(dateOfAi, species) {
        const calvingPeriod = await CalvingPeriod.findOne({
            where: {
                animal_type: {
                    [Op.like]: species
                }
            }
        });

        if (!calvingPeriod) {
            // Return null dates if no master data found
            return {
                oestrus_from_date: null,
                oestrus_to_date: null,
                calving_from_date: null,
                calving_to_date: null,
                diagnosis_date: null
            };
        }

        const dateAi = new Date(dateOfAi);

        // Oestrus from/to calculation (Default 18-24 days)
        const oestrusFromDate = new Date(dateAi);
        oestrusFromDate.setDate(oestrusFromDate.getDate() + (calvingPeriod.oestrus_from || 18));
        oestrusFromDate.setHours(15, 0, 0, 0);

        const oestrusToDate = new Date(dateAi);
        oestrusToDate.setDate(oestrusToDate.getDate() + (calvingPeriod.oestrus_to || 24));
        oestrusToDate.setHours(15, 0, 0, 0);

        // Calving from/to calculation
        const calvingFromDate = new Date(dateAi);
        calvingFromDate.setDate(calvingFromDate.getDate() + calvingPeriod.duration_from);
        calvingFromDate.setHours(15, 0, 0, 0);

        const calvingToDate = new Date(dateAi);
        calvingToDate.setDate(calvingToDate.getDate() + calvingPeriod.duration_to);
        calvingToDate.setHours(15, 0, 0, 0);

        const diagnosisDate = new Date(dateAi);
        diagnosisDate.setDate(diagnosisDate.getDate() + (calvingPeriod.first_diagnosis_days || 60));
        diagnosisDate.setHours(15, 0, 0, 0);

        return {
            oestrus_from_date: oestrusFromDate.toISOString(),
            oestrus_to_date: oestrusToDate.toISOString(),
            calving_from_date: calvingFromDate.toISOString(),
            calving_to_date: calvingToDate.toISOString(),
            diagnosis_date: diagnosisDate.toISOString()
        };
    }

    // Create new AI Record
    static async createAIRecord(data, profileId) {
        try {
            // Get the animal WITH farmer association (needed for SMS)
            const animal = await Animal.findByPk(data.animal_id, {
                include: [{ model: Farmer, as: 'farmer' }]
            });
            if (!animal) {
                throw new Error('Animal not found');
            }

            // Generate AI ID
            const ai_id = await this.generateNextAiId();

            // Calculate dates from master data
            const calculatedDates = await this.calculateDates(data.date_of_ai, animal.species);

            // Determine user_id
            const creatorProfileId = data.user_id || profileId;

            const record = await AIRecord.create({
                ai_id,
                animal_id: data.animal_id,
                user_id: creatorProfileId,
                veterinarian_name: data.veterinarian_name || data.doctor_name,
                veterinarian_image: data.veterinarian_image,
                date_of_ai: data.date_of_ai || new Date(),
                oestrus_from_date: data.oestrus_from_date || calculatedDates.oestrus_from_date,
                oestrus_to_date: data.oestrus_to_date || calculatedDates.oestrus_to_date,
                calving_from_date: data.calving_from_date || calculatedDates.calving_from_date,
                calving_to_date: data.calving_to_date || calculatedDates.calving_to_date,
                diagnosis_date: data.diagnosis_date || calculatedDates.diagnosis_date,
                status: data.status || 'Injected',
                status_update_date: new Date(),
                is_previously_inseminated: data.is_previously_inseminated ?? false,
                last_calving_date: data.last_calving_date,
                service_fee: data.service_fee,
                straw_type: data.straw_type,
                straw_used: data.straw_used,
                discharge_nature: data.discharge_nature,
                ai_experience: data.ai_experience,
                diagnosis_interval: data.diagnosis_interval,
                notes: data.notes || "",
                doctor_name: data.doctor_name
            });

            // Reduce straw count in inventory if used
            if (record.straw_type && record.straw_used > 0) {
                await InventoryService.reduceQuantityByName(record.straw_type, record.straw_used, creatorProfileId);
            }

            // Fetch vet profile for SMS name and push notification
            let vetProfile = null;
            if (creatorProfileId) {
                try {
                    vetProfile = await Profile.findByPk(creatorProfileId);
                } catch (e) {
                    console.warn('[AIRecordService] Could not fetch vet profile:', e.message);
                }
            }

            // Send AI Completion SMS to Farmer
            if (animal.farmer && animal.farmer.mobile) {
                const dateFormatted = new Date(record.date_of_ai).toLocaleDateString('en-GB'); // DD/MM/YYYY
                let vetName = (vetProfile && vetProfile.display_name) || record.veterinarian_name || record.doctor_name || 'Veterinarian';
                const animalLabel = animal.name ? `${animal.name} (${animal.pet_id})` : animal.pet_id;

                try {
                    await OtpService.sendAiCompletionSms(
                        animal.farmer.mobile,
                        animal.farmer.owner_name,
                        animalLabel,
                        vetName,
                        dateFormatted
                    );
                    console.log(`[AIRecordService] Sent AI Completion SMS to ${animal.farmer.mobile}`);
                } catch (smsError) {
                    console.error('[AIRecordService] Failed to send AI Completion SMS:', smsError.message);
                    // Do not block the API response; just log the error
                }

                // Send Push Notification to Vet/Technician (Creator)
                if (vetProfile && vetProfile.fcm_token) {
                    try {
                        const { sendNotification } = require('./notification.service');
                        await sendNotification(
                            vetProfile.fcm_token,
                            'AI Record Created',
                            `AI Record created successfully for Animal: ${animal.pet_id} (Farmer: ${animal.farmer.owner_name})`,
                            {
                                type: 'ai_record_created',
                                animal_id: animal.id,
                                ai_id: record.ai_id
                            }
                        );
                        console.log(`[AIRecordService] Sent AI Completion Push to Vet ${vetProfile.id}`);
                    } catch (pushError) {
                        console.error('[AIRecordService] Failed to send AI Completion Push:', pushError.message);
                    }
                }
            } else {
                console.warn(`[AIRecordService] Cannot send SMS: farmer=${!!animal.farmer}, mobile=${animal.farmer?.mobile || 'N/A'}`);
            }

            // Return mapped response for consistency
            return {
                ai_id: record.ai_id,
                aiId: record.ai_id,
                user_id: record.user_id,
                date_of_ai: record.date_of_ai,
                oestrus_from_date: record.oestrus_from_date,
                oestrus_to_date: record.oestrus_to_date,
                calving_from_date: record.calving_from_date,
                calving_to_date: record.calving_to_date,
                diagnosis_date: record.diagnosis_date,
                status: record.status,
                is_previously_inseminated: record.is_previously_inseminated,
                last_calving_date: record.last_calving_date,
                service_fee: record.service_fee ? parseFloat(record.service_fee) : null,
                straw_type: record.straw_type,
                straw_used: record.straw_used ? parseInt(record.straw_used, 10) : null,
                discharge_nature: record.discharge_nature,
                ai_experience: record.ai_experience,
                diagnosis_interval: record.diagnosis_interval || 0,
                notes: record.notes || "",
                doctor_name: record.doctor_name || record.veterinarian_name,
                status_update_date: record.status_update_date
            };
        } catch (err) {
            if (err.name === 'SequelizeValidationError' || err.name === 'SequelizeUniqueConstraintError') {
                const messages = err.errors.map(e => e.message).join(', ');
                throw new Error(messages);
            }
            throw err;
        }
    }

    // Get AI Records by Animal ID
    static async getAIRecordsByAnimal(animalId, profileId = null) {
        try {
            const where = { animal_id: animalId };
            if (profileId) {
                where.user_id = profileId;
            }

            const records = await AIRecord.findAll({
                where,
                order: [['created_at', 'DESC']]
            });

            return records.map(record => ({
                ai_id: record.ai_id,
                aiId: record.ai_id,
                user_id: record.user_id,
                date_of_ai: record.date_of_ai,
                oestrus_from_date: record.oestrus_from_date,
                oestrus_to_date: record.oestrus_to_date,
                calving_from_date: record.calving_from_date,
                calving_to_date: record.calving_to_date,
                diagnosis_date: record.diagnosis_date,
                status: record.status,
                is_previously_inseminated: record.is_previously_inseminated,
                last_calving_date: record.last_calving_date,
                service_fee: record.service_fee ? parseFloat(record.service_fee) : null,
                straw_type: record.straw_type,
                straw_used: record.straw_used ? parseInt(record.straw_used, 10) : null,
                discharge_nature: record.discharge_nature,
                ai_experience: record.ai_experience,
                diagnosis_interval: record.diagnosis_interval || 0,
                notes: record.notes || "",
                doctor_name: record.doctor_name || record.veterinarian_name,
                status_update_date: record.status_update_date
            }));
        } catch (err) {
            throw err;
        }
    }

    // Update AI Record Status (quick update)
    static async updateAIRecordStatus(aiId, status) {
        try {
            const record = await AIRecord.findOne({ where: { ai_id: aiId } });
            if (!record) {
                throw new Error('AI record not found');
            }

            await record.update({
                status,
                status_update_date: new Date()
            });

            return {
                ai_id: record.ai_id,
                status: record.status,
                updated_at: record.updated_at
            };
        } catch (err) {
            throw err;
        }
    }

    // Update full AI Record
    static async updateAIRecord(aiId, data) {
        try {
            const record = await AIRecord.findOne({ where: { ai_id: aiId } });
            if (!record) {
                throw new Error('AI record not found');
            }

            const updateData = { ...data };
            if (data.status) {
                updateData.status_update_date = new Date();
            }

            await record.update(updateData);
            await record.reload();

            return record;
        } catch (err) {
            if (err.name === 'SequelizeValidationError') {
                const messages = err.errors.map(e => e.message).join(', ');
                throw new Error(messages);
            }
            throw err;
        }
    }

    // Delete AI Record
    static async deleteAIRecord(aiId) {
        try {
            const record = await AIRecord.findOne({ where: { ai_id: aiId } });
            if (!record) {
                throw new Error('AI record not found');
            }

            await record.destroy();
            return { message: 'AI record deleted successfully' };
        } catch (err) {
            throw err;
        }
    }

    // Count AI Records for a profile (for dashboard)
    static async countAIRecordsByProfile(profileId) {
        return await AIRecord.count({ where: { user_id: profileId } });
    }

    // Sum revenue for a profile (for dashboard)
    static async sumRevenueByProfile(profileId) {
        const result = await AIRecord.sum('service_fee', { where: { user_id: profileId } });
        return result || 0;
    }

    // Get AI Schedules (Upcoming/Pending/History)
    static async getAISchedules(profileId = null) {
        try {
            const { Farmer, Animal } = require('../models');

            const where = {};
            if (profileId) {
                where.user_id = profileId;
            }

            const records = await AIRecord.findAll({
                where,
                include: [
                    {
                        model: Animal,
                        as: 'animal',
                        attributes: ['name', 'pet_id'],
                        include: [
                            {
                                model: Farmer,
                                as: 'farmer',
                                attributes: ['owner_name', 'mobile', 'address', 'farmer_photo']
                            }
                        ]
                    }
                ],
                order: [['oestrus_from_date', 'ASC']]
            });

            return Promise.all(records.map(async (record) => {
                const farmer = record.animal?.farmer;

                let farmerPhotoSigned = null;
                if (farmer?.farmer_photo) {
                    farmerPhotoSigned = await UploadService.getSignedUrl(farmer.farmer_photo);
                }

                // Map status "Injected" to null for frontend "Upcoming/Pending" logic
                let resultStatus = record.status;
                if (resultStatus === 'Injected') {
                    resultStatus = null;
                }

                return {
                    id: record.ai_id,
                    farmer_id: farmer?.mobile ? `#${farmer.mobile}` : null,
                    farmer_name: farmer?.owner_name || 'N/A',
                    location: farmer?.address || 'N/A',
                    farmer_image: farmerPhotoSigned,
                    animal_name: record.animal?.name || 'N/A',
                    pet_id: record.animal?.pet_id || 'N/A',
                    due_date: record.oestrus_from_date,
                    oestrus_to_date: record.oestrus_to_date,
                    result_status: resultStatus
                };
            }));
        } catch (err) {
            throw err;
        }
    }
}

module.exports = AIRecordService;
