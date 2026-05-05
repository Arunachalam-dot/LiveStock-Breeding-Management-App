// src/controllers/profile/profile.controller.js
const ProfileService = require('../services/profile.service');

class ProfileController {
  // POST /api/profile - Create new profile (after OTP verification)
  static async createProfile(req, res) {
    try {
      const result = await ProfileService.createProfile(req.body);
      res.status(201).json({
        success: true,
        message: 'Profile created successfully',
        data: result,
      });
    } catch (err) {
      res.status(400).json({
        success: false,
        message: err.message,
      });
    }
  }

  // POST /api/profile/check-exists - Check if profile exists by mobile, email, or registered_number
  static async checkProfileExists(req, res) {
    try {
      const { mobile, email, registered_number } = req.body;

      if (!mobile && !email && !registered_number) {
        return res.status(400).json({
          success: false,
          message: 'Mobile number, email, or registered number is required',
        });
      }

      const result = await ProfileService.checkProfileExists({ mobile, email, registered_number });
      res.status(200).json({
        success: true,
        data: result,
      });
    } catch (err) {
      res.status(500).json({
        success: false,
        message: err.message,
      });
    }
  }

  // POST /api/profile/acknowledge-approval - Acknowledge approval notification
  static async acknowledgeApproval(req, res) {
    try {
      const result = await ProfileService.acknowledgeApproval(req.user.id);
      res.status(200).json({
        success: true,
        message: result.message,
      });
    } catch (err) {
      res.status(400).json({
        success: false,
        message: err.message,
      });
    }
  }

  // POST /api/profile/login-mobile - Login with mobile (after OTP verification)
  static async loginWithMobile(req, res) {
    try {
      const { mobile } = req.body;

      if (!mobile) {
        return res.status(400).json({
          success: false,
          message: 'Mobile number is required',
        });
      }

      const result = await ProfileService.getProfileByMobile(mobile);
      res.status(200).json({
        success: true,
        message: 'Login successful',
        data: result,
      });
    } catch (err) {
      res.status(404).json({
        success: false,
        message: err.message,
      });
    }
  }

  // GET /api/profile/:id - Get profile by ID
  static async getProfile(req, res) {
    try {
      const profile = await ProfileService.getProfileById(req.params.id);
      res.status(200).json({
        success: true,
        data: profile,
      });
    } catch (err) {
      res.status(404).json({
        success: false,
        message: err.message,
      });
    }
  }

  // GET /api/profile/me - Get current user profile (Protected)
  static async getCurrentProfile(req, res) {
    try {
      const profile = await ProfileService.getProfileById(req.user.id);
      res.status(200).json({
        success: true,
        data: profile,
      });
    } catch (err) {
      res.status(404).json({
        success: false,
        message: err.message,
      });
    }
  }

  // PUT /api/profile/:id - Update profile
  static async updateProfile(req, res) {
    try {
      const profile = await ProfileService.updateProfile(req.params.id, req.body);
      res.status(200).json({
        success: true,
        message: 'Profile updated successfully',
        data: profile,
      });
    } catch (err) {
      res.status(400).json({
        success: false,
        message: err.message,
      });
    }
  }

  // PUT /api/profile/me - Update current user profile (Protected)
  static async updateCurrentProfile(req, res) {
    try {
      const profile = await ProfileService.updateProfile(req.user.id, req.body);
      res.status(200).json({
        success: true,
        message: 'Profile updated successfully',
        data: profile,
      });
    } catch (err) {
      res.status(400).json({
        success: false,
        message: err.message,
      });
    }
  }

  // DELETE /api/profile/me - Deactivate current user profile (Protected)
  static async deleteCurrentProfile(req, res) {
    try {
      const result = await ProfileService.deleteProfile(req.user.id);
      res.status(200).json({
        success: true,
        message: result.message,
      });
    } catch (err) {
      res.status(400).json({
        success: false,
        message: err.message,
      });
    }
  }

  // DELETE /api/profile/:id - Delete/Deactivate profile
  static async deleteProfile(req, res) {
    try {
      const result = await ProfileService.deleteProfile(req.params.id);
      res.status(200).json({
        success: true,
        message: result.message,
      });
    } catch (err) {
      res.status(404).json({
        success: false,
        message: err.message,
      });
    }
  }

  // GET /api/profile - Get all profiles (for admin, with filters)
  static async getAllProfiles(req, res) {
    try {
      const filters = {
        is_active: req.query.is_active === 'true' ? true : req.query.is_active === 'false' ? false : undefined,
        search: req.query.search,
      };

      const profiles = await ProfileService.getAllProfiles(filters);
      res.status(200).json({
        success: true,
        count: profiles.length,
        data: profiles,
      });
    } catch (err) {
      res.status(500).json({
        success: false,
        message: err.message,
      });
    }
  }

  // GET /api/profile/:id/stats - Get individual dashboard stats
  static async getDashboardStats(req, res) {
    try {
      const stats = await ProfileService.getIndividualDashboardStats(req.params.id);
      res.status(200).json({
        success: true,
        data: stats,
      });
    } catch (err) {
      res.status(500).json({
        success: false,
        message: err.message,
      });
    }
  }
}

module.exports = ProfileController;