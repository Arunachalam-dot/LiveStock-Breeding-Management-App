// src/services/profile/profile.service.js
const jwt = require('jsonwebtoken');
const Profile = require('../models/profile.model');
const { Op } = require('sequelize');

class ProfileService {
  // Create new profile (called after OTP verification in mobile app)
  static async createProfile(data) {
    try {
      // Check if mobile or email already exists
      const existingProfile = await Profile.findOne({
        where: {
          [Op.or]: [
            { mobile: data.mobile },
            { email: data.email }
          ]
        }
      });

      if (existingProfile) {
        throw new Error('Mobile number or email already exists');
      }

      // Create profile
      const profile = await Profile.create(data);
      
      // Generate token
      const token = this.generateToken(profile.getJWTPayload());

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

      return {
        profile,
        token,
      };
    } catch (err) {
      throw err;
    }
  }

  // Check if profile exists by mobile
  static async checkProfileExists(mobile) {
    try {
      const profile = await Profile.findOne({ where: { mobile } });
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
      const profile = await Profile.findByPk(id);
      if (!profile) {
        throw new Error('Profile not found');
      }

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

      await profile.update(data);
      return profile;
    } catch (err) {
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
}

module.exports = ProfileService;