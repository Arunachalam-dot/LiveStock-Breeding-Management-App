const Animal = require('../models/animal.model');
const Farmer = require('../models/farmer.model'); // For validation
const { Op } = require('sequelize');
const { sequelize } = require('../config/database');
const UploadService = require('./upload.service');

class AnimalService {

    // Helper: Generate next Pet ID (e.g., P-1001)
    static async generateNextPetId(transaction = null) {
        try {
            // Find the animal with the highest pet_id that matches the pattern P-XXXX
            // We can sort by id desc or created_at desc, but really we want the max numeric value of pet_id.
            // Since pet_id is string, we'll fetch the last created one. 
            // A robust way is to fetch last record by createdAt.
            const lastAnimal = await Animal.findOne({
                where: {
                    pet_id: {
                        [Op.regexp]: '^P-[0-9]+$' // Only consider IDs matching our pattern
                    }
                },
                order: [['created_at', 'DESC']],
                transaction
            });

            let nextNum = 1001;
            if (lastAnimal && lastAnimal.pet_id) {
                const parts = lastAnimal.pet_id.split('-');
                if (parts.length === 2) {
                    const currentNum = parseInt(parts[1], 10);
                    if (!isNaN(currentNum)) {
                        nextNum = currentNum + 1;
                    }
                }
            }

            return `P-${nextNum}`;
        } catch (err) {
            return `P-${Date.now()}`;
        }
    }

    // Create new animal
    static async createAnimal(data) {
        try {
            /* Validate farmer existence */
            const farmer = await Farmer.findByPk(data.farmer_id);
            if (!farmer) {
                throw new Error('Invalid farmer_id: Farmer not found');
            }

            /* Generate pet_id if not provided */
            if (!data.pet_id) {
                data.pet_id = await this.generateNextPetId();
            }

            const animal = await Animal.create(data);

            // Sign URL for response
            if (animal.animal_photo) {
                animal.dataValues.animal_photo = await UploadService.getSignedUrl(animal.animal_photo);
            }

            return animal;
        } catch (err) {
            if (err.name === 'SequelizeValidationError' || err.name === 'SequelizeUniqueConstraintError') {
                const messages = err.errors.map(e => e.message).join(', ');
                throw new Error(messages);
            }
            throw err;
        }
    }

    static async getAnimalById(id) {
        try {
            const animal = await Animal.findByPk(id, {
                include: [{ model: Farmer, as: 'farmer', attributes: ['id', 'owner_name', 'mobile'] }]
            });
            if (!animal) {
                throw new Error('Animal not found');
            }

            // Sign URL
            if (animal.animal_photo) {
                animal.dataValues.animal_photo = await UploadService.getSignedUrl(animal.animal_photo);
            }

            return animal;
        } catch (err) {
            throw err;
        }
    }

    static async updateAnimal(id, data) {
        try {
            const animal = await Animal.findByPk(id);
            if (!animal) {
                throw new Error('Animal not found');
            }

            /* If updating pet_id, check uniqueness */
            if (data.pet_id && data.pet_id !== animal.pet_id) {
                const existing = await Animal.findOne({ where: { pet_id: data.pet_id, id: { [Op.ne]: id } } });
                if (existing) throw new Error('Pet ID already exists');
            }

            await animal.update(data);
            await animal.reload();

            // Sign URL
            if (animal.animal_photo) {
                animal.dataValues.animal_photo = await UploadService.getSignedUrl(animal.animal_photo);
            }

            return animal;
        } catch (err) {
            if (err.name === 'SequelizeValidationError' || err.name === 'SequelizeUniqueConstraintError') {
                const messages = err.errors.map(e => e.message).join(', ');
                throw new Error(messages);
            }
            throw err;
        }
    }

    static async deleteAnimal(id) {
        try {
            const animal = await Animal.findByPk(id);
            if (!animal) {
                throw new Error('Animal not found');
            }
            await animal.destroy();
            return { message: 'Animal deleted successfully' };
        } catch (err) {
            throw err;
        }
    }

    static async getAnimalsByFarmerId(farmerId) {
        try {
            const animals = await Animal.findAll({
                where: { farmer_id: farmerId },
                order: [['created_at', 'DESC']],
            });

            // Sign URLs
            await Promise.all(animals.map(async (animal) => {
                if (animal.animal_photo) {
                    animal.dataValues.animal_photo = await UploadService.getSignedUrl(animal.animal_photo);
                }
            }));

            return animals;
        } catch (err) {
            throw err;
        }
    }
}

module.exports = AnimalService;
