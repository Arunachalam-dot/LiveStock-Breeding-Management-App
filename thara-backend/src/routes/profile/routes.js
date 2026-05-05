// src/routes/profile/profile.routes.js
const express = require('express');
const router = express.Router();
const ProfileController = require('../../controllers/profile.controller');
const { protect } = require('../../middleware/auth.middleware');

// Public routes (called from mobile app after OTP verification)
router.post('/', ProfileController.createProfile);
router.post('/check-exists', ProfileController.checkProfileExists);
router.post('/login-mobile', ProfileController.loginWithMobile);

// Protected routes
router.get('/me', protect, ProfileController.getCurrentProfile);
router.put('/me', protect, ProfileController.updateCurrentProfile);
router.delete('/me', protect, ProfileController.deleteCurrentProfile);
router.post('/acknowledge-approval', protect, ProfileController.acknowledgeApproval);

// Admin route - Get all profiles
router.get('/all', ProfileController.getAllProfiles);

// Profile management by ID
router.get('/:id', ProfileController.getProfile);
router.get('/:id/stats', ProfileController.getDashboardStats);
router.put('/:id', ProfileController.updateProfile);
router.delete('/:id', ProfileController.deleteProfile);

module.exports = router;
