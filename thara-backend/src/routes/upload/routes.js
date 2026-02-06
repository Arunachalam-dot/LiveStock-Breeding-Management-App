const express = require('express');
const router = express.Router();
const multer = require('multer');
const UploadController = require('../../controllers/upload.controller');

// Configure multer for memory storage
const upload = multer({
    storage: multer.memoryStorage(),
    limits: {
        fileSize: 5 * 1024 * 1024, // 5MB limit
    },
});

// POST /api/upload
router.post('/', upload.single('file'), UploadController.uploadFile);

module.exports = router;
