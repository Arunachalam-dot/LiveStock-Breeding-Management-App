const AnimalService = require('../services/animal.service');
const FarmerService = require('../services/farmer.service');

class AnimalController {
    // POST /api/animals
    static async createAnimal(req, res) {
        try {
            // Verify farmer belongs to logged-in user
            await FarmerService.getFarmerById(req.body.farmer_id, req.user.id);

            const animal = await AnimalService.createAnimal(req.body);
            res.status(201).json({
                success: true,
                message: 'Animal created successfully',
                data: animal,
            });
        } catch (err) {
            const status = err.message === 'Not authorized' ? 403 : 400;
            res.status(status).json({
                success: false,
                message: err.message,
            });
        }
    }

    // GET /api/animals/:id
    static async getAnimal(req, res) {
        try {
            const animal = await AnimalService.getAnimalById(req.params.id, req.user.id);
            res.status(200).json({
                success: true,
                data: animal,
            });
        } catch (err) {
            const status = err.message === 'Animal not found' ? 404 : 403;
            res.status(status).json({
                success: false,
                message: err.message,
            });
        }
    }

    // PUT /api/animals/:id
    static async updateAnimal(req, res) {
        try {
            const animal = await AnimalService.updateAnimal(req.params.id, req.body, req.user.id);
            res.status(200).json({
                success: true,
                message: 'Animal updated successfully',
                data: animal,
            });
        } catch (err) {
            const status = err.message === 'Animal not found' ? 404 : (err.message === 'Not authorized' ? 403 : 400);
            res.status(status).json({
                success: false,
                message: err.message,
            });
        }
    }

    // DELETE /api/animals/:id
    static async deleteAnimal(req, res) {
        try {
            const result = await AnimalService.deleteAnimal(req.params.id, req.user.id);
            res.status(200).json({
                success: true,
                message: result.message,
            });
        } catch (err) {
            const status = err.message === 'Animal not found' ? 404 : 403;
            res.status(status).json({
                success: false,
                message: err.message,
            });
        }
    }

    // GET /api/animals/farmer/:farmerId
    static async getAnimalsByFarmer(req, res) {
        try {
            // Verify farmer belongs to logged-in user
            await FarmerService.getFarmerById(req.params.farmerId, req.user.id);

            const animals = await AnimalService.getAnimalsByFarmerId(req.params.farmerId);
            res.status(200).json({
                success: true,
                meta: {
                    total_count: animals.length,
                    filtered_count: animals.length,
                    page: 1,
                    limit: animals.length
                },
                data: animals,
            });
        } catch (err) {
            const status = err.message === 'Not authorized' ? 403 : (err.message === 'Farmer not found' ? 404 : 500);
            res.status(status).json({
                success: false,
                message: err.message,
            });
        }
    }

    // GET /api/animals
    static async getAllAnimals(req, res) {
        try {
            const filters = {
                search: req.query.search,
                profile_id: req.user.id,
                sort: req.query.sort,
                page: req.query.page,
                limit: req.query.limit,
                species: req.query.species,
            };

            const { animals, meta } = await AnimalService.getAllAnimals(filters);
            res.status(200).json({
                success: true,
                meta,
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
