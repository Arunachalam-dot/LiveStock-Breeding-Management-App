const express = require('express');
const router = express.Router();
const AIRecordController = require('../../controllers/ai_record.controller');
const { protect } = require('../../middleware/auth.middleware');

// GET /api/ai/schedules - Get AI upcoming/pending schedules
router.get('/schedules', protect, AIRecordController.getAISchedules);

module.exports = router;
