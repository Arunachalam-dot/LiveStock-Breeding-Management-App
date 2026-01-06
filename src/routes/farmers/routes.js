const express = require('express');
const router = express.Router();
const FarmerController = require('../../controllers/farmer.controller');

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
