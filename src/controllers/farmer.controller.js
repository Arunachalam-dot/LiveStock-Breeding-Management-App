const FarmerService = require('../services/farmer.service');

class FarmerController {
    // POST /api/farmers
    static async createFarmer(req, res) {
        try {
            // Map 'image' to 'farmer_photo' if provided (legacy support)
            if (req.body.image) {
                req.body.farmer_photo = req.body.image;
            }

            const farmer = await FarmerService.createFarmer(req.body);
            res.status(201).json({
                success: true,
                message: 'Farmer created successfully',
                data: farmer,
            });
        } catch (err) {
            res.status(400).json({
                success: false,
                message: err.message,
            });
        }
    }

    // GET /api/farmers/:id
    static async getFarmer(req, res) {
        try {
            const farmer = await FarmerService.getFarmerById(req.params.id);
            res.status(200).json({
                success: true,
                data: farmer,
            });
        } catch (err) {
            res.status(404).json({
                success: false,
                message: err.message,
            });
        }
    }

    // PUT /api/farmers/:id
    static async updateFarmer(req, res) {
        try {
            // Map 'image' to 'farmer_photo' if provided
            if (req.body.image) {
                req.body.farmer_photo = req.body.image;
            }

            const farmer = await FarmerService.updateFarmer(req.params.id, req.body);
            res.status(200).json({
                success: true,
                message: 'Farmer updated successfully',
                data: farmer,
            });
        } catch (err) {
            res.status(400).json({
                success: false,
                message: err.message,
            });
        }
    }

    // DELETE /api/farmers/:id
    static async deleteFarmer(req, res) {
        try {
            const result = await FarmerService.deleteFarmer(req.params.id);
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

    // GET /api/farmers
    static async getAllFarmers(req, res) {
        try {
            const filters = {
                search: req.query.search,
            };

            const farmers = await FarmerService.getAllFarmers(filters);
            res.status(200).json({
                success: true,
                count: farmers.length,
                data: farmers,
            });
        } catch (err) {
            res.status(500).json({
                success: false,
                message: err.message,
            });
        }
    }
}

module.exports = FarmerController;
