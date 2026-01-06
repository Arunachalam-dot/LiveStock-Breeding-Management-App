const express = require('express');
const router = express.Router();
const AnimalController = require('../../controllers/animal.controller');

// Create animal
router.post('/', AnimalController.createAnimal);

// Get animals by farmer ID
router.get('/farmer/:farmerId', AnimalController.getAnimalsByFarmer);

// Get animal by ID
router.get('/:id', AnimalController.getAnimal);

// Update animal
router.put('/:id', AnimalController.updateAnimal);

// Delete animal
router.delete('/:id', AnimalController.deleteAnimal);

module.exports = router;
