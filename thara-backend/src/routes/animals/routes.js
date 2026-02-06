const express = require('express');
const router = express.Router();
const AnimalController = require('../../controllers/animal.controller');
const { protect } = require('../../middleware/auth.middleware');

// All animal routes require authentication
router.use(protect);

// Get all animals (across all farmers of the profile)
router.get('/', AnimalController.getAllAnimals);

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

// --- AI Records Nested Routes ---
const AIRecordController = require('../../controllers/ai_record.controller');

// GET /api/animals/:animal_id/ai-records
router.get('/:animal_id/ai-records', AIRecordController.getAIRecords);

// Alias: GET /api/animals/:animal_id/treatment-records
router.get('/:animal_id/treatment-records', AIRecordController.getAIRecords);

// POST /api/animals/:animal_id/ai-records
router.post('/:animal_id/ai-records', AIRecordController.createAIRecord);

module.exports = router;
