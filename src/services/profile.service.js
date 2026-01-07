const jwt = require('jsonwebtoken');
const Profile = require('../models/profile.model');
const { Op } = require('sequelize');
const UploadService = require('../services/upload.service');

class ProfileService {
  // Create new profile (called after OTP verification in mobile app)
  static async createProfile(data) {
    try {
      // Check if mobile, email, or registered_number already exists
      const whereConditions = [
        { mobile: data.mobile },
        { email: data.email }
      ];

      if (data.registered_number) {
        whereConditions.push({ registered_number: data.registered_number });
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
          if (activeProfile.mobile === data.mobile) throw new Error('Mobile number already exists');
          if (activeProfile.email === data.email) throw new Error('Email address already exists');
          if (data.registered_number && activeProfile.registered_number === data.registered_number) {
            throw new Error('Registered number already exists');
          }
          // Fallback generic error
          throw new Error('Profile with these details already exists');
        }

        // If we are here, it means all matching profiles are inactive (soft deleted).
        // We will reactivate the first one we found.
        let profileToReactivate = existingProfiles.find(p => p.mobile === data.mobile);
        if (!profileToReactivate) {
          profileToReactivate = existingProfiles.find(p => p.email === data.email);
        }
        if (!profileToReactivate) {
          profileToReactivate = existingProfiles[0];
        }

        // Reactivate and update
        const updatedData = {
          ...data,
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
        };
      }

      // Create new profile
      const profile = await Profile.create(data);

      // Generate token
      const token = this.generateToken(profile.getJWTPayload());

      // Sign URLs
      await this._signProfileUrls(profile);

      return {
        profile,
        token,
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
      const profile = await Profile.findOne({ where: { mobile } });
      if (!profile) {
        throw new Error('Profile not found');
      }

      // Update last login
      await profile.update({ last_login: new Date() });

      // Generate token
      const token = this.generateToken(profile.getJWTPayload());

      // Sign URLs
      await this._signProfileUrls(profile);

      return {
        profile,
        token,
      };
    } catch (err) {
      throw err;
    }
  }

  // Check if profile exists by mobile, email, or registered_number
  static async checkProfileExists(data) {
    try {
      const whereConditions = [];
      if (data.mobile) whereConditions.push({ mobile: data.mobile });
      if (data.email) whereConditions.push({ email: data.email });
      if (data.registered_number) whereConditions.push({ registered_number: data.registered_number });

      if (whereConditions.length === 0) {
        // If nothing provided, we can't check. But to avoid erroring out if logic deeper expects something, let's just return false
        // or throw. Controller guarantees at least one.
        return { exists: false, profile: null };
      }

      // Check for ANY active profile (even if inactive, it blocks registration of unique fields usually unless we use the reactivation logic)
      // Actually, for 'check-exists' purposes for the UI to show "Already registered", we should probably show true if IT EXISTS (even inactive)
      // OR we can mimic create logic: if inactive, we might say "doesn't exist" to allow registration flow (which then reactivates).
      // However, if we say "doesn't exist" and they try to register with DIFFERENT details but same unique key, it might conflict if we don't handle it perfectly.
      // But we just handled reactivation.
      // IF the user wants "Registered number already exists", that implies we SHOULD return true if it is taken.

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
      await profile.update(data);

      await profile.reload();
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