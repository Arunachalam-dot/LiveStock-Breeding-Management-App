const { Treatment, Animal, Profile } = require('../models');

class TreatmentService {

    // Create a new Treatment record
    static async createTreatment(data, profileId) {
        try {
            const animal = await Animal.findByPk(data.animal_id);
            if (!animal) {
                throw new Error('Animal not found');
            }

            // Get doctor name from profile if not provided
            let doctorName = data.doctor_name;
            if (!doctorName && profileId) {
                try {
                    const profile = await Profile.findByPk(profileId);
                    if (profile) doctorName = profile.display_name;
                } catch (e) {
                    // ignore
                }
            }

            const record = await Treatment.create({
                animal_id: data.animal_id,
                user_id: profileId,
                treatment_date: data.treatment_date || new Date(),
                tentative_diagnosis: data.tentative_diagnosis || null,
                drugs: data.drugs || [],
                notes: data.notes || null,
                doctor_name: doctorName || null,
            });

            return {
                id: record.id,
                animal_id: record.animal_id,
                user_id: record.user_id,
                treatment_date: record.treatment_date,
                tentative_diagnosis: record.tentative_diagnosis,
                drugs: record.drugs,
                notes: record.notes,
                doctor_name: record.doctor_name,
                created_at: record.created_at,
                updated_at: record.updated_at,
            };
        } catch (err) {
            if (err.name === 'SequelizeValidationError' || err.name === 'SequelizeUniqueConstraintError') {
                const messages = err.errors.map(e => e.message).join(', ');
                throw new Error(messages);
            }
            throw err;
        }
    }

    // Get Treatment records by Animal ID
    static async getTreatmentsByAnimal(animalId) {
        try {
            const records = await Treatment.findAll({
                where: { animal_id: animalId },
                include: [
                    {
                        model: Profile,
                        as: 'creator',
                        attributes: ['id', 'display_name'],
                    }
                ],
                order: [['created_at', 'DESC']],
            });

            return records.map(record => ({
                id: record.id,
                animal_id: record.animal_id,
                user_id: record.user_id,
                treatment_date: record.treatment_date,
                tentative_diagnosis: record.tentative_diagnosis,
                drugs: record.drugs || [],
                notes: record.notes,
                doctor_name: record.doctor_name || record.creator?.display_name || null,
                created_at: record.created_at,
                updated_at: record.updated_at,
            }));
        } catch (err) {
            throw err;
        }
    }
    // Update a Treatment record
    static async updateTreatment(treatmentId, data) {
        try {
            const record = await Treatment.findByPk(treatmentId);
            if (!record) {
                throw new Error('Treatment record not found');
            }

            await record.update({
                treatment_date: data.treatment_date ?? record.treatment_date,
                tentative_diagnosis: data.tentative_diagnosis ?? record.tentative_diagnosis,
                drugs: data.drugs ?? record.drugs,
                notes: data.notes !== undefined ? data.notes : record.notes,
                doctor_name: data.doctor_name ?? record.doctor_name,
            });

            await record.reload();

            return {
                id: record.id,
                animal_id: record.animal_id,
                user_id: record.user_id,
                treatment_date: record.treatment_date,
                tentative_diagnosis: record.tentative_diagnosis,
                drugs: record.drugs || [],
                notes: record.notes,
                doctor_name: record.doctor_name,
                created_at: record.created_at,
                updated_at: record.updated_at,
            };
        } catch (err) {
            throw err;
        }
    }

    // Delete a Treatment record
    static async deleteTreatment(treatmentId) {
        try {
            const record = await Treatment.findByPk(treatmentId);
            if (!record) {
                throw new Error('Treatment record not found');
            }

            await record.destroy();
            return { message: 'Treatment record deleted successfully' };
        } catch (err) {
            throw err;
        }
    }
}

module.exports = TreatmentService;
