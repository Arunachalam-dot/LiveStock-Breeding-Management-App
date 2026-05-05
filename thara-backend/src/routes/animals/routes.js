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

// --- Treatment Records Routes (MUST be before /:id to avoid conflict) ---
const TreatmentController = require('../../controllers/treatment.controller');

// PUT /api/animals/treatment-records/:id
router.put('/treatment-records/:id', TreatmentController.updateTreatment);

// DELETE /api/animals/treatment-records/:id
router.delete('/treatment-records/:id', TreatmentController.deleteTreatment);

// --- Animal by ID routes ---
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

// POST /api/animals/:animal_id/ai-records
router.post('/:animal_id/ai-records', AIRecordController.createAIRecord);

// --- Treatment Records Nested Routes ---
// GET /api/animals/:animal_id/treatment-records
router.get('/:animal_id/treatment-records', TreatmentController.getTreatments);

// POST /api/animals/:animal_id/treatment-records
router.post('/:animal_id/treatment-records', TreatmentController.createTreatment);

module.exports = router;
