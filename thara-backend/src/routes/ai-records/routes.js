const express = require('express');
const router = express.Router();
const AIRecordController = require('../../controllers/ai_record.controller');
const { protect } = require('../../middleware/auth.middleware');

// GET /api/ai-records - List AI Records (requires animal_id query param)
router.get('/', AIRecordController.getAIRecords);

// POST /api/ai-records - Create new AI Record (protected)
router.post('/', protect, AIRecordController.createAIRecord);

// PUT /api/ai-records/:ai_id/status - Quick status update (protected)
router.put('/:ai_id/status', protect, AIRecordController.updateAIRecordStatus);

// PATCH /api/ai-records/:ai_id - Update status (protected)
router.patch('/:ai_id', protect, AIRecordController.updateAIRecordStatus);

// PUT /api/ai-records/:ai_id - Full update (protected)
router.put('/:ai_id', protect, AIRecordController.updateAIRecord);

// DELETE /api/ai-records/:ai_id - Delete (protected)
router.delete('/:ai_id', protect, AIRecordController.deleteAIRecord);

module.exports = router;
