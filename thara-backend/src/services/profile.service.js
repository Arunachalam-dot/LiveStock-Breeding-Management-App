const jwt = require('jsonwebtoken');
const { Profile, Farmer, Animal, Treatment, sequelize } = require('../models');
const { Op } = require('sequelize');
const UploadService = require('../services/upload.service');

class ProfileService {
  // Create new profile
  static async createProfile(data) {
    try {
      // Protect system fields from being set manually during creation
      // Especially if the app sends 'null', which breaks the 'allowNull: false' constraint
      const safeData = { ...data };
      if (safeData.approval_status === null || safeData.approval_status === undefined) {
        delete safeData.approval_status;
      }
      delete safeData.rejection_reason;
      delete safeData.has_seen_approval_notification;

      if (safeData.education && typeof safeData.education === 'string') {
        safeData.education = safeData.education.trim();
      }
      if (safeData.employed_in && typeof safeData.employed_in === 'string') {
        safeData.employed_in = safeData.employed_in.trim();
      }


      // Check if mobile, email, or registered_number already exists
      const whereConditions = [
        { mobile: safeData.mobile },
        { email: safeData.email }
      ];

      if (safeData.registered_number) {
        whereConditions.push({ registered_number: safeData.registered_number });
      }

      const existingProfiles = await Profile.findAll({
        where: {
          [Op.or]: whereConditions
        }
      });

      if (existingProfiles.length > 0) {
        // Check if there is any active profile
        const activeProfile = existingProfiles.find(p => p.is_active);

        if (activeProfile) {
          if (activeProfile.mobile === safeData.mobile) throw new Error('Mobile number already exists');
          if (activeProfile.email === safeData.email) throw new Error('Email address already exists');
          if (safeData.registered_number && activeProfile.registered_number === safeData.registered_number) {
            throw new Error('Registered number already exists');
          }
          // Fallback generic error
          throw new Error('Profile with these details already exists');
        }

        // If we are here, it means all matching profiles are inactive (soft deleted).
        // We will reactivate the first one we found.
        let profileToReactivate = existingProfiles.find(p => p.mobile === safeData.mobile);
        if (!profileToReactivate) {
          profileToReactivate = existingProfiles.find(p => p.email === safeData.email);
        }
        if (!profileToReactivate) {
          profileToReactivate = existingProfiles[0];
        }

        // Reactivate and update
        const updatedData = {
          ...safeData,
          is_active: true,
          status: 'incomplete',
        };

        await profileToReactivate.update(updatedData);

        // Generate token
        const token = this.generateToken(profileToReactivate.getJWTPayload());

        // Sign URLs
        await this._signProfileUrls(profileToReactivate);

        return {
          profile: profileToReactivate,
          token,
          role: profileToReactivate.role,
        };
      }

      // Create new profile
      const profile = await Profile.create(safeData);

      // Generate token
      const token = this.generateToken(profile.getJWTPayload());

      // Sign URLs
      await this._signProfileUrls(profile);

      return {
        profile,
        token,
        role: profile.role,
      };
    } catch (err) {
      if (err.name === 'SequelizeValidationError' || err.name === 'SequelizeUniqueConstraintError') {
        const messages = err.errors.map(e => e.message).join(', ');
        throw new Error(messages);
      }
      throw err;
    }
  }

  // Get profile by ID
  static async getProfileById(id) {
    try {
      const profile = await Profile.findByPk(id);
      if (!profile) {
        throw new Error('Profile not found');
      }

      // Sign URLs
      await this._signProfileUrls(profile);

      return profile;
    } catch (err) {
      throw err;
    }
  }

  // Get profile by mobile (for OTP login)
  static async getProfileByMobile(mobile) {
    try {
      const mobile10 = mobile.replace(/\D/g, '').slice(-10);
      const profile = await Profile.findOne({
        where: {
          mobile: {
            [Op.or]: [
              mobile10,
              `+91${mobile10}`,
              `91${mobile10}`,
              `+91 ${mobile10}`
            ]
          }
        }
      });
      if (!profile) {
        throw new Error('Profile not found');
      }

      await profile.update({ last_login: new Date() });

      // Generate token
      const token = this.generateToken(profile.getJWTPayload());

      // Sign URLs
      await this._signProfileUrls(profile);

      return {
        profile,
        token,
        role: profile.role,
      };
    } catch (err) {
      throw err;
    }
  }

  // Check if profile exists by mobile, email, or registered_number
  static async checkProfileExists(data) {
    try {
      const whereConditions = [];
      if (data.mobile) {
        // Handle potential format differences in DB (e.g. +91)
        const mobile10 = data.mobile.replace(/\D/g, '').slice(-10);
        whereConditions.push({
          mobile: {
            [Op.or]: [
              mobile10,
              `+91${mobile10}`,
              `91${mobile10}`,
              `+91 ${mobile10}`
            ]
          }
        });
      }
      if (data.email) whereConditions.push({ email: data.email });
      if (data.registered_number) whereConditions.push({ registered_number: data.registered_number });

      if (whereConditions.length === 0) {
        return { exists: false, profile: null };
      }

      const profile = await Profile.findOne({
        where: {
          [Op.or]: whereConditions
        }
      });

      return {
        exists: !!profile,
        profile: profile || null,
      };
    } catch (err) {
      throw err;
    }
  }

  // Acknowledge approval notification
  static async acknowledgeApproval(id) {
    try {
      const profile = await Profile.findByPk(id);
      if (!profile) {
        throw new Error('Profile not found');
      }

      await profile.update({ has_seen_approval_notification: true });
      return { message: 'Notification acknowledged' };
    } catch (err) {
      throw err;
    }
  }

  // Update profile
  static async updateProfile(id, data) {
    try {
      console.log(`[ProfileService.updateProfile] ID: ${id}`);
      console.log(`[ProfileService.updateProfile] Incoming Data:`, JSON.stringify(data, null, 2));

      const profile = await Profile.findByPk(id);
      if (!profile) {
        throw new Error('Profile not found');
      }

      console.log(`[ProfileService.updateProfile] Current Profile Data:`, JSON.stringify(profile.toJSON(), null, 2));

      // Check if trying to update mobile to an existing one
      if (data.mobile && data.mobile !== profile.mobile) {
        const existingMobile = await Profile.findOne({
          where: {
            mobile: data.mobile,
            id: { [Op.ne]: id }
          }
        });
        if (existingMobile) {
          throw new Error('Mobile number already exists');
        }
      }

      // Check if trying to update email to an existing one
      if (data.email && data.email !== profile.email) {
        const existingEmail = await Profile.findOne({
          where: {
            email: data.email,
            id: { [Op.ne]: id }
          }
        });
        if (existingEmail) {
          throw new Error('Email already exists');
        }
      }

      console.log(`[ProfileService.updateProfile] Performing update...`);

      // Protect system fields from being overwritten by user updates
      const safeData = { ...data };
      delete safeData.approval_status;
      delete safeData.role;
      delete safeData.is_verified;
      delete safeData.rejection_reason; // Users shouldn't be able to clear their own rejection reason

      if (safeData.education && typeof safeData.education === 'string') {
        safeData.education = safeData.education.trim();
      }
      if (safeData.employed_in && typeof safeData.employed_in === 'string') {
        safeData.employed_in = safeData.employed_in.trim();
      }


      // RE-APPLICATION LOGIC: If user is currently rejected, reset status to allow re-review
      if (profile.approval_status === 'rejected' || profile.status === 'rejected') {
        console.log(`[ProfileService] User ${id} is re-applying. Resetting status to pending.`);
        safeData.approval_status = 'pending';
        safeData.status = 'under_review';
        safeData.is_verified = false;
        safeData.rejection_reason = null; // Clear the rejection reason so UI doesn't show it anymore
      }

      const oldStatus = profile.status;
      await profile.update(safeData);

      await profile.reload();

      // If status changed to under_review, notify user and admins
      if (data.status === 'under_review' && oldStatus !== 'under_review') {
        console.log(`[ProfileService.updateProfile] Profile ${id} submitted for review. Triggering notifications...`);
        try {
          const { sendNotification } = require('./notification.service');
          const OtpService = require('./otp.service');

          // 1. Notify Admins (Push)
          const admins = await Profile.findAll({
            where: {
              role: 'admin',
              fcm_token: { [Op.ne]: null }
            }
          });

          console.log(`[ProfileService] Found ${admins.length} admins to notify via Push.`);

          const adminNotificationPromises = admins.map(admin => {
            console.log(`[ProfileService] Sending push to Admin ${admin.id} using Token: ${admin.fcm_token ? admin.fcm_token.substring(0, 10) + '...' : 'null'}`);
            return sendNotification(
              admin.fcm_token,
              'New Approval Request',
              `${profile.display_name || 'A user'} has submitted their profile for approval.`,
              { type: 'admin_approval_request', userId: profile.id }
            ).catch(err => console.error(`[ProfileService] Failed to notify admin ${admin.id}:`, err.message));
          });

          await Promise.all(adminNotificationPromises);

          // Add a small delay to prevent the device from collapsing multiple messages arriving at once
          await new Promise(resolve => setTimeout(resolve, 1000));

          // 2. Notify User (Push)
          if (profile.fcm_token) {
            try {
              await sendNotification(
                profile.fcm_token,
                'Profile Under Review',
                'Your profile has been submitted successfully. We\'ll notify you once the verification is complete.',
                {
                  type: 'account_approval',
                  status: 'under_review'
                }
              );
            } catch (err) {
              console.error('[ProfileService] Failed to send under_review push to user:', err.message);
            }
          }

          // 3. Notify User (SMS)
          if (profile.mobile) {
            try {
              await OtpService.sendAccountStatusSms(profile.mobile, profile.display_name, 'under_review');
            } catch (err) {
              console.error('[ProfileService] Failed to send under_review SMS to user:', err.message);
            }
          }
        } catch (err) {
          console.error('[ProfileService] Critical failure in status update notifications:', err.message);
        }
      }

      console.log(`[ProfileService.updateProfile] Updated Profile Data:`, JSON.stringify(profile.toJSON(), null, 2));

      // Sign URLs
      await this._signProfileUrls(profile);

      return profile;
    } catch (err) {
      console.error(`[ProfileService.updateProfile] Error:`, err);
      if (err.name === 'SequelizeValidationError' || err.name === 'SequelizeUniqueConstraintError') {
        const messages = err.errors.map(e => e.message).join(', ');
        throw new Error(messages);
      }
      throw err;
    }
  }

  // Delete profile (soft delete by deactivating)
  static async deleteProfile(id) {
    try {
      const profile = await Profile.findByPk(id);
      if (!profile) {
        throw new Error('Profile not found');
      }

      // Soft delete - just deactivate
      await profile.update({ is_active: false });

      return { message: 'Profile deactivated successfully' };
    } catch (err) {
      throw err;
    }
  }

  // Get all profiles (for admin)
  static async getAllProfiles(filters = {}) {
    try {
      const where = {};

      if (filters.is_active !== undefined) {
        where.is_active = filters.is_active;
      }

      if (filters.search) {
        where[Op.or] = [
          { display_name: { [Op.like]: `%${filters.search}%` } },
          { email: { [Op.like]: `%${filters.search}%` } },
          { mobile: { [Op.like]: `%${filters.search}%` } },
        ];
      }

      const profiles = await Profile.findAll({
        where,
        order: [['created_at', 'DESC']],
      });

      // Sign URLs for all profiles
      await Promise.all(profiles.map(p => this._signProfileUrls(p)));

      return profiles;
    } catch (err) {
      throw err;
    }
  }

  // Get individual dashboard stats
  static async getIndividualDashboardStats(profileId) {
    try {
      const farmersCount = await Farmer.count({ where: { profile_id: profileId } });

      const animalsCount = await Animal.count({
        include: [{
          model: Farmer,
          as: 'farmer',
          where: { profile_id: profileId },
          required: true
        }]
      });

      const speciesList = await Animal.findAll({
        attributes: [
          'species',
          [sequelize.fn('COUNT', sequelize.col('Animal.species')), 'count']
        ],
        include: [{
          model: Farmer,
          as: 'farmer',
          where: { profile_id: profileId },
          attributes: [],
          required: true
        }],
        group: ['Animal.species'],
        raw: true
      });

      const speciesDistribution = {};
      speciesList.forEach(s => {
        if (s.species) {
          speciesDistribution[s.species.toLowerCase()] = parseInt(s.count, 10);
        }
      });

      // Get AI Records count and revenue
      const AIRecordService = require('./ai_record.service');
      const aiCompleted = await AIRecordService.countAIRecordsByProfile(profileId);
      const revenue = await AIRecordService.sumRevenueByProfile(profileId);

      // Get actual treatment count
      const treatmentsCount = await Treatment.count({ where: { user_id: profileId } });

      return {
        farmers_count: farmersCount,
        animals_count: animalsCount,
        ai_completed: aiCompleted,
        treatments: treatmentsCount,
        revenue: parseFloat(revenue) || 0,
        species_distribution: speciesDistribution
      };
    } catch (err) {
      throw err;
    }
  }

  // Generate JWT token
  static generateToken(payload) {
    return jwt.sign(
      payload,
      process.env.JWT_SECRET || 'your-secret-key',
      { expiresIn: process.env.JWT_EXPIRES_IN || '30d' }
    );
  }

  // Verify JWT token
  static verifyToken(token) {
    try {
      return jwt.verify(token, process.env.JWT_SECRET || 'your-secret-key');
    } catch (err) {
      throw new Error('Invalid or expired token');
    }
  }

  // Private helper to sign all profile URLs
  static async _signProfileUrls(profile) {
    if (!profile) return;

    if (profile.profile_image) {
      profile.dataValues.profile_image = await UploadService.getSignedUrl(profile.profile_image);
    }
    if (profile.veterinary_degree_certificate) {
      profile.dataValues.veterinary_degree_certificate = await UploadService.getSignedUrl(profile.veterinary_degree_certificate);
    }
    if (profile.additional_certificates) {
      profile.dataValues.additional_certificates = await UploadService.getSignedUrl(profile.additional_certificates);
    }
  }
}

module.exports = ProfileService;