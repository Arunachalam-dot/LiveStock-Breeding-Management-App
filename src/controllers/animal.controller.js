const AnimalService = require('../services/animal.service');

class AnimalController {
    // POST /api/animals
    static async createAnimal(req, res) {
        try {
            const animal = await AnimalService.createAnimal(req.body);
            res.status(201).json({
                success: true,
                message: 'Animal created successfully',
                data: animal,
            });
        } catch (err) {
            res.status(400).json({
                success: false,
                message: err.message,
            });
        }
    }

    // GET /api/animals/:id
    static async getAnimal(req, res) {
        try {
            const animal = await AnimalService.getAnimalById(req.params.id);
            res.status(200).json({
                success: true,
                data: animal,
            });
        } catch (err) {
            res.status(404).json({
                success: false,
                message: err.message,
            });
        }
    }

    // PUT /api/animals/:id
    static async updateAnimal(req, res) {
        try {
            const animal = await AnimalService.updateAnimal(req.params.id, req.body);
            res.status(200).json({
                success: true,
                message: 'Animal updated successfully',
                data: animal,
            });
        } catch (err) {
            res.status(400).json({
                success: false,
                message: err.message,
            });
        }
    }

    // DELETE /api/animals/:id
    static async deleteAnimal(req, res) {
        try {
            const result = await AnimalService.deleteAnimal(req.params.id);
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

    // GET /api/animals/farmer/:farmerId
    static async getAnimalsByFarmer(req, res) {
        try {
            const animals = await AnimalService.getAnimalsByFarmerId(req.params.farmerId);
            res.status(200).json({
                success: true,
                count: animals.length,
                data: animals,
            });
        } catch (err) {
            res.status(500).json({
                success: false,
                message: err.message,
            });
        }
    }
}

module.exports = AnimalController;
