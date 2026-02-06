const AIRecordService = require('../services/ai_record.service');

class AIRecordController {

    // GET /api/ai-records OR /api/animals/:animal_id/ai-records
    static async getAIRecords(req, res) {
        try {
            const animal_id = req.params.animal_id || req.query.animal_id;
            const { profile_id } = req.query;

            if (!animal_id) {
                return res.status(400).json({
                    success: false,
                    message: 'animal_id is required'
                });
            }

            const records = await AIRecordService.getAIRecordsByAnimal(animal_id, profile_id);
            res.status(200).json({
                success: true,
                data: records
            });
        } catch (err) {
            res.status(500).json({
                success: false,
                message: err.message
            });
        }
    }

    // POST /api/ai-records OR /api/animals/:animal_id/ai-records
    static async createAIRecord(req, res) {
        try {
            const animal_id = req.params.animal_id || req.body.animal_id;
            if (!animal_id) {
                return res.status(400).json({
                    success: false,
                    message: 'animal_id is required'
                });
            }

            const record = await AIRecordService.createAIRecord({ ...req.body, animal_id }, req.user.id);
            res.status(201).json({
                success: true,
                message: 'AI record created successfully',
                data: record
            });
        } catch (err) {
            res.status(400).json({
                success: false,
                message: err.message
            });
        }
    }

    // PUT /api/ai-records/:ai_id/status
    static async updateAIRecordStatus(req, res) {
        try {
            const { status } = req.body;

            if (!status) {
                return res.status(400).json({
                    success: false,
                    message: 'status is required'
                });
            }

            const result = await AIRecordService.updateAIRecordStatus(req.params.ai_id, status);
            res.status(200).json({
                success: true,
                message: `AI status updated to ${status}`,
                data: result
            });
        } catch (err) {
            res.status(400).json({
                success: false,
                message: err.message
            });
        }
    }

    // PUT /api/ai-records/:ai_id
    static async updateAIRecord(req, res) {
        try {
            const record = await AIRecordService.updateAIRecord(req.params.ai_id, req.body);
            res.status(200).json({
                success: true,
                message: 'AI record updated successfully',
                data: record
            });
        } catch (err) {
            res.status(400).json({
                success: false,
                message: err.message
            });
        }
    }

    // DELETE /api/ai-records/:ai_id
    static async deleteAIRecord(req, res) {
        try {
            const result = await AIRecordService.deleteAIRecord(req.params.ai_id);
            res.status(200).json({
                success: true,
                message: result.message
            });
        } catch (err) {
            res.status(404).json({
                success: false,
                message: err.message
            });
        }
    }

    static async getAISchedules(req, res) {
        try {
            let profileId;

            // Strict Filtering Logic:
            // 1. If Admin: Allow viewing all (null) OR filtering by specific profile_id Query Param
            // 2. If Non-Admin (Practitioner, etc.): FORCE filter by their own req.user.id
            if (req.user.role === 'admin') {
                profileId = req.query.profile_id || null;
            } else {
                profileId = req.user.id;
            }

            const schedules = await AIRecordService.getAISchedules(profileId);

            res.status(200).json({
                status: "success",
                data: schedules
            });
        } catch (err) {
            res.status(500).json({
                status: "error",
                message: err.message
            });
        }
    }
}

module.exports = AIRecordController;
