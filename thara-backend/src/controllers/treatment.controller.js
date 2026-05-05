const TreatmentService = require('../services/treatment.service');

class TreatmentController {

    // POST /api/animals/:animal_id/treatment-records
    static async createTreatment(req, res) {
        try {
            const animal_id = req.params.animal_id;
            if (!animal_id) {
                return res.status(400).json({
                    success: false,
                    message: 'animal_id is required',
                });
            }

            const record = await TreatmentService.createTreatment(
                { ...req.body, animal_id },
                req.user.id
            );

            res.status(201).json({
                success: true,
                message: 'Treatment record created successfully',
                data: record,
            });
        } catch (err) {
            res.status(400).json({
                success: false,
                message: err.message,
            });
        }
    }

    // GET /api/animals/:animal_id/treatment-records
    static async getTreatments(req, res) {
        try {
            const animal_id = req.params.animal_id;
            if (!animal_id) {
                return res.status(400).json({
                    success: false,
                    message: 'animal_id is required',
                });
            }

            const records = await TreatmentService.getTreatmentsByAnimal(animal_id);
            res.status(200).json({
                success: true,
                data: records,
            });
        } catch (err) {
            res.status(500).json({
                success: false,
                message: err.message,
            });
        }
    }
    // PUT /api/treatment-records/:id
    static async updateTreatment(req, res) {
        try {
            const id = req.params.id;
            if (!id) {
                return res.status(400).json({
                    success: false,
                    message: 'Treatment ID is required',
                });
            }

            const record = await TreatmentService.updateTreatment(id, req.body);
            res.status(200).json({
                success: true,
                message: 'Treatment record updated successfully',
                data: record,
            });
        } catch (err) {
            res.status(400).json({
                success: false,
                message: err.message,
            });
        }
    }

    // DELETE /api/treatment-records/:id
    static async deleteTreatment(req, res) {
        try {
            const id = req.params.id;
            if (!id) {
                return res.status(400).json({
                    success: false,
                    message: 'Treatment ID is required',
                });
            }

            const result = await TreatmentService.deleteTreatment(id);
            res.status(200).json({
                success: true,
                message: result.message,
            });
        } catch (err) {
            res.status(404).json({
                success: false,
                message: err.message,
            });
        }
    }
}

module.exports = TreatmentController;
