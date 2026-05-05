const Animal = require('../models/animal.model');
const Farmer = require('../models/farmer.model');
const { Op } = require('sequelize');
const { sequelize } = require('../config/database');
const UploadService = require('./upload.service');

class AnimalService {

    static async generateNextPetId(transaction = null) {
        try {
            const lastAnimal = await Animal.findOne({
                where: {
                    pet_id: {
                        [Op.regexp]: '^P-[0-9]+$'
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

    static async createAnimal(data) {
        try {
            /* Normalize incoming data for camelCase/snake_case consistency */
            if (data.petId && !data.pet_id) data.pet_id = data.petId;
            if (data.animalId && !data.animal_id) data.animal_id = data.animalId;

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
            let signedPhoto = null;
            if (animal.animal_photo) {
                signedPhoto = await UploadService.getSignedUrl(animal.animal_photo);
            }

            // Return only requested fields
            const allowedFields = [
                'id', 'farmer_id', 'species', 'name', 'pet_id',
                'breed', 'milk_yield', 'animal_id', 'notes'
            ];

            const filteredData = {};
            allowedFields.forEach(field => {
                filteredData[field] = animal.dataValues[field];
            });

            filteredData.animal_photo = signedPhoto;
            filteredData.animal_photo_path = animal.animal_photo;

            return filteredData;
        } catch (err) {
            if (err.name === 'SequelizeValidationError' || err.name === 'SequelizeUniqueConstraintError') {
                const messages = err.errors.map(e => e.message).join(', ');
                throw new Error(messages);
            }
            throw err;
        }
    }

    static async getAnimalById(id, profileId = null) {
        try {
            const animal = await Animal.findByPk(id, {
                include: [{ model: Farmer, as: 'farmer', attributes: ['id', 'owner_name', 'mobile', 'profile_id'] }]
            });
            if (!animal) {
                throw new Error('Animal not found');
            }

            // Verify ownership if profileId is provided
            if (profileId && animal.farmer && animal.farmer.profile_id !== profileId) {
                throw new Error('Not authorized');
            }

            // Sign URL
            if (animal.animal_photo) {
                animal.dataValues.animal_photo = await UploadService.getSignedUrl(animal.animal_photo);
            }

            // Sign URL
            let signedPhoto = null;
            if (animal.animal_photo) {
                signedPhoto = await UploadService.getSignedUrl(animal.animal_photo);
            }

            // Return only requested fields
            const allowedFields = [
                'id', 'farmer_id', 'species', 'name', 'pet_id',
                'breed', 'milk_yield', 'animal_id', 'notes'
            ];

            const filteredData = {};
            allowedFields.forEach(field => {
                filteredData[field] = animal.dataValues[field];
            });

            filteredData.animal_photo = signedPhoto;
            filteredData.animal_photo_path = animal.animal_photo;

            if (animal.farmer) {
                filteredData.farmer = animal.farmer;
            }

            return filteredData;
        } catch (err) {
            throw err;
        }
    }

    static async updateAnimal(id, data, profileId = null) {
        try {
            const animal = await Animal.findByPk(id, {
                include: [{ model: Farmer, as: 'farmer', attributes: ['id', 'profile_id'] }]
            });
            if (!animal) {
                throw new Error('Animal not found');
            }

            // Verify ownership if profileId is provided
            if (profileId && animal.farmer && animal.farmer.profile_id !== profileId) {
                throw new Error('Not authorized');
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

    static async deleteAnimal(id, profileId = null) {
        try {
            const animal = await Animal.findByPk(id, {
                include: [{ model: Farmer, as: 'farmer', attributes: ['id', 'profile_id'] }]
            });
            if (!animal) {
                throw new Error('Animal not found');
            }

            // Verify ownership if profileId is provided
            if (profileId && animal.farmer && animal.farmer.profile_id !== profileId) {
                throw new Error('Not authorized');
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

            // Return only requested fields
            const allowedFields = [
                'id', 'farmer_id', 'species', 'name', 'pet_id',
                'breed', 'milk_yield', 'animal_id', 'notes'
            ];

            return await Promise.all(animals.map(async (animal) => {
                const filteredData = {};
                allowedFields.forEach(field => {
                    filteredData[field] = animal.dataValues[field];
                });

                // Sign URL
                let signedPhoto = null;
                if (animal.animal_photo) {
                    signedPhoto = await UploadService.getSignedUrl(animal.animal_photo);
                }
                filteredData.animal_photo = signedPhoto;
                filteredData.animal_photo_path = animal.animal_photo;

                return filteredData;
            }));
        } catch (err) {
            throw err;
        }
    }

    static async getAllAnimals(filters = {}) {
        try {
            const { search, profile_id, sort, page, limit, species } = filters;
            const where = {};
            const farmerWhere = {};

            // Filter by profile_id (required for scoping)
            if (profile_id) {
                farmerWhere.profile_id = profile_id;
            }

            if (search) {
                // If search looks like a phone number (e.g. contains digits), clean it. Otherwise use as is.
                const isPhoneSearch = /^\+?\d+$/.test(search.replace(/\s+/g, ''));
                let phoneSearch1 = search;
                let phoneSearch2 = search;

                if (isPhoneSearch) {
                    const cleanedPhone = search.replace(/\D/g, '').slice(-10); // get last 10 digits
                    phoneSearch1 = `+91 ${cleanedPhone}`;
                    phoneSearch2 = cleanedPhone;
                }

                where[Op.or] = [
                    { pet_id: { [Op.like]: `%${search}%` } },
                    { name: { [Op.like]: `%${search}%` } },
                    { species: { [Op.like]: `%${search}%` } },
                    { '$farmer.owner_name$': { [Op.like]: `%${search}%` } },
                    { '$farmer.mobile$': { [Op.like]: `%${phoneSearch1}%` } },
                    { '$farmer.mobile$': { [Op.like]: `%${phoneSearch2}%` } }
                ];
            }


            if (species) {
                where.species = species;
            }

            const { parseSort, getPagination } = require('./../utils/query.utils');
            const order = parseSort(sort, 'created_at');
            const { limit: l, offset } = getPagination(page, limit);

            // Get total count for this profile
            const total_count = await Animal.count({
                include: [{
                    model: Farmer,
                    as: 'farmer',
                    where: farmerWhere
                }]
            });

            const { count: filtered_count, rows: animals } = await Animal.findAndCountAll({
                where,
                order,
                limit: l,
                offset,
                distinct: true,
                include: [{
                    model: Farmer,
                    as: 'farmer',
                    where: farmerWhere,
                    attributes: ['id', 'owner_name', 'mobile', 'profile_id', 'address']
                }]
            });

            // Return only requested fields
            const allowedFields = [
                'id', 'farmer_id', 'species', 'name', 'pet_id',
                'breed', 'milk_yield', 'animal_id', 'notes'
            ];

            const result = await Promise.all(animals.map(async (animal) => {
                const filteredData = {};
                allowedFields.forEach(field => {
                    filteredData[field] = animal.dataValues[field];
                });

                // Sign URL
                let signedPhoto = null;
                if (animal.animal_photo) {
                    signedPhoto = await UploadService.getSignedUrl(animal.animal_photo);
                }
                filteredData.animal_photo = signedPhoto;
                filteredData.animal_photo_path = animal.animal_photo;

                if (animal.farmer) {
                    filteredData.farmer = animal.farmer;
                }
                return filteredData;
            }));

            // Determine sort string for metadata
            const currentSort = sort || 'createdAt:desc';

            return {
                animals: result,
                meta: {
                    total_count,
                    filtered_count,
                    current_sort: currentSort,
                    page: parseInt(page, 10) || 1,
                    limit: l
                }
            };
        } catch (err) {
            throw err;
        }
    }
}

module.exports = AnimalService;
