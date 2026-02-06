const express = require('express');
const router = express.Router();
const FarmerController = require('../../controllers/farmer.controller');
const { protect } = require('../../middleware/auth.middleware');

// All farmer routes require authentication
router.use(protect);

// Create farmer
router.post('/', FarmerController.createFarmer);

// Get all farmers
router.get('/', FarmerController.getAllFarmers);

// Get farmer by ID
router.get('/:id', FarmerController.getFarmer);

// Update farmer
router.put('/:id', FarmerController.updateFarmer);

// Delete farmer
router.delete('/:id', FarmerController.deleteFarmer);

module.exports = router;
