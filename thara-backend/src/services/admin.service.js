const { Profile, Farmer, Animal, Inventory, sequelize } = require('../models');
const { Op } = require('sequelize');
const UploadService = require('./upload.service');

class AdminService {
    static async getDashboardStats() {
        const animalsCount = await Animal.count();
        const farmersCount = await Farmer.count();
        const doctorsCount = await Profile.count({ where: { role: 'doctor' } });
        const aiPractitionersCount = await Profile.count({ where: { role: 'ai_practitioner' } });

        const speciesList = await Animal.findAll({
            attributes: ['species', [process.env.DB_DIALECT === 'postgres' ? sequelize.fn('COUNT', sequelize.col('species')) : sequelize.fn('COUNT', 'species'), 'count']],
            group: ['species']
        });

        const speciesDistribution = {};
        speciesList.forEach(s => {
            speciesDistribution[s.species.toLowerCase()] = parseInt(s.dataValues.count, 10);
        });

        const aiCompleted = 0;
        const treatments = 0;
        const revenue = 0;


        return {
            animals_count: animalsCount,
            farmers_count: farmersCount,
            ai_completed: aiCompleted,
            doctors_count: doctorsCount,
            ai_practitioners: aiPractitionersCount,
            treatments: treatments,
            revenue: revenue,
            species_distribution: speciesDistribution
        };
    }

    static async getUserDetails(userId) {
        const user = await Profile.findByPk(userId);
        if (!user) throw new Error('User not found');

        // Sign certificate URLs
        if (user.veterinary_degree_certificate) {
            user.dataValues.veterinary_degree_certificate = await UploadService.getSignedUrl(user.veterinary_degree_certificate);
        }
        if (user.additional_certificates) {
            user.dataValues.additional_certificates = await UploadService.getSignedUrl(user.additional_certificates);
        }
        if (user.profile_image) {
            user.dataValues.profile_image = await UploadService.getSignedUrl(user.profile_image);
        }

        return {
            id: user.id,
            name: user.display_name || `${user.first_name} ${user.last_name}`,
            email: user.email,
            mobile: user.mobile,
            gender: user.gender,
            dob: user.dob,
            education: user.education,
            veterinary_degree_certificate: user.veterinary_degree_certificate,
            additional_certificates: user.additional_certificates,
            profile_image: user.profile_image,
            registered_number: user.registered_number,
            approval_status: user.approval_status
        };
    }

    static async getPendingApprovals() {
        // Pending logic: (approval_status is pending OR null) AND is_profile_filled is true
        const pendingUsers = await Profile.findAll({
            where: {
                [Op.and]: [
                    {
                        [Op.or]: [
                            { approval_status: 'pending' },
                            { approval_status: null }
                        ]
                    },
                    { is_profile_filled: true }
                ]
            },
            attributes: ['id', 'display_name', 'first_name', 'last_name', 'district', 'registered_number', 'profile_image', 'role', 'mobile']
        });

        return Promise.all(pendingUsers.map(async (user) => {
            const animalsCount = await Animal.count({
                include: [{ model: Farmer, as: 'farmer', where: { profile_id: user.id } }]
            });

            let profileImageSigned = null;
            if (user.profile_image) {
                profileImageSigned = await UploadService.getSignedUrl(user.profile_image);
            }

            return {
                id: user.id,
                name: user.display_name || `${user.first_name} ${user.last_name}`,
                location: user.district || 'Unknown',
                animals_count: animalsCount,
                ai_treatment_count: 0,
                code: user.registered_number,
                profile_image: profileImageSigned,
                role: user.role,
                mobile: user.mobile
            };
        }));
    }

    static async approveUser(userId, action, rejectionReason = null) {
        const profile = await Profile.findByPk(userId);
        if (!profile) throw new Error('User not found');

        const { sendNotification } = require('./notification.service');
        const OtpService = require('./otp.service');

        if (action === 'approve') {
            await profile.update({
                approval_status: 'approved',
                is_verified: true,
                is_active: true,
                status: 'active',
                rejection_reason: null // Clear rejection reason on approval
            });

            // Notify user of approval (Push)
            if (profile.fcm_token) {
                try {
                    await sendNotification(
                        profile.fcm_token,
                        'Account Approved!',
                        'Welcome to Thara Nutrition! Your account is now active. Explore all features now.',
                        {
                            type: 'account_approval',
                            status: 'approved'
                        }
                    );
                } catch (err) {
                    console.error('[AdminService] Failed to send approval push:', err.message);
                }
            }

            // Notify user of approval (SMS)
            if (profile.mobile) {
                try {
                    await OtpService.sendAccountStatusSms(profile.mobile, profile.display_name, 'approved');
                } catch (err) {
                    console.error('[AdminService] Failed to send approval SMS:', err.message);
                }
            }
        } else if (action === 'reject') {
            if (!rejectionReason) throw new Error('Rejection reason is required when rejecting a user');

            await profile.update({
                approval_status: 'rejected',
                is_verified: false,
                is_active: false,
                status: 'incomplete', // Note: User status is incomplete until they fix it, though UI might show 'rejected'
                rejection_reason: rejectionReason // Store rejection reason
            });

            if (profile.fcm_token) {
                try {
                    await sendNotification(
                        profile.fcm_token,
                        'Account Status Update',
                        `Outcome: Action Required. Reason: ${rejectionReason}. Please update your profile to re-apply.`,
                        {
                            type: 'account_approval',
                            status: 'rejected',
                            reason: rejectionReason
                        }
                    );
                } catch (err) {
                    console.error('[AdminService] Failed to send rejection push:', err.message);
                }
            }

            // Notify user of rejection (SMS)
            if (profile.mobile) {
                try {
                    await OtpService.sendAccountStatusSms(profile.mobile, profile.display_name, 'rejected');
                } catch (err) {
                    console.error('[AdminService] Failed to send rejection SMS:', err.message);
                }
            }
        } else {
            throw new Error('Invalid action');
        }

        return { message: `User ${action}d successfully` };
    }

    static async getOverallDoctors() {
        const doctors = await Profile.findAll({
            where: {
                role: { [Op.in]: ['doctor', 'ai_practitioner'] },
                approval_status: 'approved'
            },
            attributes: ['id', 'display_name', 'first_name', 'last_name', 'district', 'registered_number', 'profile_image', 'role']
        });

        return Promise.all(doctors.map(async (doctor) => {
            const animalsCount = await Animal.count({
                include: [{
                    model: Farmer,
                    as: 'farmer',
                    where: { profile_id: doctor.id }
                }]
            });

            /* Count available straws from inventory */
            const strawCount = await Inventory.sum('quantity', {
                where: { profile_id: doctor.id, product_type: { [Op.like]: '%straw%' } }
            }) || 0;

            let profileImageSigned = null;
            if (doctor.profile_image) {
                profileImageSigned = await UploadService.getSignedUrl(doctor.profile_image);
            }

            return {
                id: doctor.id,
                name: doctor.display_name || `${doctor.first_name} ${doctor.last_name}`,
                location: doctor.district || 'Unknown',
                code: doctor.registered_number,
                profile_image: profileImageSigned,
                role: doctor.role,
                animals_count: animalsCount,
                ai_treatment_count: 0,
                available_straw: strawCount
            };
        }));
    }

    static async getOverallAnimals() {
        const animals = await Animal.findAll({
            include: [
                {
                    model: Farmer,
                    as: 'farmer',
                    include: [{ model: Profile, as: 'profile', attributes: ['id', 'display_name', 'first_name', 'last_name', 'registered_number', 'role', 'profile_image'] }]
                },
                {
                    model: Profile,
                    as: 'practitioner',
                    attributes: ['id', 'display_name', 'first_name', 'last_name', 'registered_number', 'role', 'profile_image']
                }
            ],
            order: [['created_at', 'DESC']]
        });

        return Promise.all(animals.map(async (animal) => {
            let animalPhotoSigned = null;
            if (animal.animal_photo) {
                animalPhotoSigned = await UploadService.getSignedUrl(animal.animal_photo);
            }

            let farmerPhotoSigned = null;
            if (animal.farmer && animal.farmer.farmer_photo) {
                farmerPhotoSigned = await UploadService.getSignedUrl(animal.farmer.farmer_photo);
            }

            // Map staff info
            const mapStaff = async (profile) => {
                if (!profile) return null;
                let img = null;
                if (profile.profile_image) {
                    img = await UploadService.getSignedUrl(profile.profile_image);
                }
                return {
                    id: profile.id,
                    name: profile.display_name || `${profile.first_name} ${profile.last_name}`,
                    code: profile.registered_number,
                    role: profile.role,
                    profile_image: img
                };
            };

            const doctor = await mapStaff(animal.farmer?.profile);
            const practitioner = await mapStaff(animal.practitioner);

            return {
                id: animal.id,
                pet_id: animal.pet_id,
                name: animal.name,
                species: animal.species,
                animal_photo: animalPhotoSigned,
                farmer: animal.farmer ? {
                    id: animal.farmer.id,
                    name: animal.farmer.owner_name,
                    farmer_photo: farmerPhotoSigned
                } : null,
                doctor,
                practitioner
            };
        }));
    }

    static async getOverallFarmers() {
        const farmers = await Farmer.findAll({
            include: [{ model: Profile, as: 'profile', attributes: ['id', 'display_name', 'first_name', 'last_name', 'registered_number'] }],
            order: [['created_at', 'DESC']]
        });

        return Promise.all(farmers.map(async (farmer) => {
            const animalsCount = await Animal.count({ where: { farmer_id: farmer.id } });

            let farmerPhotoSigned = null;
            if (farmer.farmer_photo) {
                farmerPhotoSigned = await UploadService.getSignedUrl(farmer.farmer_photo);
            }

            return {
                id: farmer.id,
                name: farmer.owner_name,
                location: farmer.address || 'Unknown',
                mobile: farmer.mobile,
                farmer_photo: farmerPhotoSigned,
                animals_count: animalsCount,
                doctor: farmer.profile ? {
                    id: farmer.profile.id,
                    name: farmer.profile.display_name || `${farmer.profile.first_name} ${farmer.profile.last_name}`,
                    code: farmer.profile.registered_number
                } : null
            };
        }));
    }
}

module.exports = AdminService;
