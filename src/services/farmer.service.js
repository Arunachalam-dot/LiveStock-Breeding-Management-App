const { Farmer, Animal, sequelize } = require('../models');
const { Op } = require('sequelize');
const UploadService = require('./upload.service');

class FarmerService {
    // Create new farmer (with optional animals)
    static async createFarmer(data) {
        const transaction = await sequelize.transaction();
        let farmerId;

        try {
            /* Check if mobile or email already exists */
            const existingFarmer = await Farmer.findOne({
                where: {
                    [Op.or]: [
                        { mobile: data.mobile },
                        { email: data.email || '' }
                    ]
                },
                transaction
            });

            if (existingFarmer) {
                if (existingFarmer.mobile === data.mobile) {
                    throw new Error('Mobile number already exists');
                }
                if (data.email && existingFarmer.email === data.email) {
                    throw new Error('Email already exists');
                }
            }

            const farmer = await Farmer.create(data, { transaction });
            farmerId = farmer.id;

            if (data.animals && Array.isArray(data.animals) && data.animals.length > 0) {
                const animalsData = [];
                for (const animal of data.animals) {
                    let petId = animal.pet_id;
                    if (!petId) {
                        // Generate ID if missing.
                        // Note: In a real high-concurrency app, we might need a better strategy (e.g. sequence table).
                        // Here we simply call the generator. Since we are inside a transaction,
                        // we should pass the transaction to the generator if it supported reading uncommitted,
                        // but our generator reads committed.
                        // To avoid collisions in this very batch, we need to track the latest generated ID locally.

                        // For MVP: We will trust the generator but we might get collisions if we don't handle local increment.
                        // Let's rely on AnimalService.generateNextPetId but we must implement a way to "reserve" it.
                        // Actually, the simplest way for this batch is to generate them one by one.
                        // petId = await AnimalService.generateNextPetId(transaction); // This line is commented out as per the new logic

                        // If we get the SAME ID because the previous one isn't committed yet (visible to other queries),
                        // we have a problem.
                        // FIX: generatedNextPetId query currently sees "last created".
                        // Since our new animals are not yet in DB (bulkCreate happens later),
                        // checks against DB will return the same "last" ID.

                        // Better approach:
                        // 1. Get last ID from DB ONCE.
                        // 2. Increment locally for this batch.

                        // Let's implement that inline here for safety.
                    }
                    animalsData.push({
                        ...animal,
                        pet_id: petId,
                        farmer_id: farmer.id
                    });
                }

                const animalsToCreate = [];
                let lastIdNum = 1000;

                // Find if we need to generate IDs
                const needsGeneration = data.animals.some(a => !a.pet_id);

                if (needsGeneration) {
                    const lastAnimal = await Animal.findOne({
                        where: { pet_id: { [Op.regexp]: '^P-[0-9]+$' } },
                        order: [['created_at', 'DESC']],
                        transaction
                    });
                    if (lastAnimal && lastAnimal.pet_id) {
                        const parts = lastAnimal.pet_id.split('-');
                        if (parts.length === 2) lastIdNum = parseInt(parts[1], 10) || 1000;
                    }
                }

                for (const animal of data.animals) {
                    let petId = animal.pet_id;
                    if (!petId) {
                        lastIdNum++;
                        petId = `P-${lastIdNum}`;
                    }
                    animalsToCreate.push({
                        ...animal,
                        pet_id: petId,
                        farmer_id: farmer.id
                    });
                }

                await Animal.bulkCreate(animalsToCreate, { transaction, validate: true });
            }

            await transaction.commit();

        } catch (err) {
            await transaction.rollback();
            console.log("ERROR-->", err);
            if (err.name === 'SequelizeValidationError' || err.name === 'SequelizeUniqueConstraintError') {
                const messages = err.errors.map(e => e.message).join(', ');
                throw new Error(messages);
            }
            throw err;
        }

        const createdFarmer = await this.getFarmerById(farmerId);

        return createdFarmer;
    }

    static async getFarmerById(id, profileId = null) {
        try {
            const farmer = await Farmer.findByPk(id, {
                include: [{ model: Animal, as: 'animals' }]
            });
            if (!farmer) {
                throw new Error('Farmer not found');
            }

            // Verify ownership if profileId is provided
            if (profileId && farmer.profile_id !== profileId) {
                throw new Error('Not authorized');
            }

            // Sign URLs and filter fields for nested animals
            if (farmer.animals && farmer.animals.length > 0) {
                const allowedAnimalFields = [
                    'id', 'farmer_id', 'species', 'name', 'pet_id',
                    'breed', 'milk_yield', 'animal_id', 'notes', 'animal_photo'
                ];

                await Promise.all(farmer.animals.map(async (animal) => {
                    if (animal.animal_photo) {
                        animal.dataValues.animal_photo = await UploadService.getSignedUrl(animal.animal_photo);
                    }

                    // Filter attributes
                    const filteredData = {};
                    allowedAnimalFields.forEach(field => {
                        filteredData[field] = animal.dataValues[field];
                    });
                    animal.dataValues = filteredData;
                }));
            }

            if (farmer.farmer_photo) {
                farmer.dataValues.farmer_photo = await UploadService.getSignedUrl(farmer.farmer_photo);
            }

            return farmer;
        } catch (err) {
            throw err;
        }
    }

    static async updateFarmer(id, data, profileId = null) {
        try {
            const farmer = await Farmer.findByPk(id);
            if (!farmer) {
                throw new Error('Farmer not found');
            }

            // Verify ownership if profileId is provided
            if (profileId && farmer.profile_id !== profileId) {
                throw new Error('Not authorized');
            }

            if (data.mobile && data.mobile !== farmer.mobile) {
                const existing = await Farmer.findOne({ where: { mobile: data.mobile, id: { [Op.ne]: id } } });
                if (existing) throw new Error('Mobile number already exists');
            }

            if (data.email && data.email !== farmer.email) {
                const existing = await Farmer.findOne({ where: { email: data.email, id: { [Op.ne]: id } } });
                if (existing) throw new Error('Email already exists');
            }

            // Prevent changing profile_id
            delete data.profile_id;

            await farmer.update(data);
            await farmer.reload();

            // Sign URL
            if (farmer.farmer_photo) {
                farmer.dataValues.farmer_photo = await UploadService.getSignedUrl(farmer.farmer_photo);
            }

            return farmer;
        } catch (err) {
            if (err.name === 'SequelizeValidationError' || err.name === 'SequelizeUniqueConstraintError') {
                const messages = err.errors.map(e => e.message).join(', ');
                throw new Error(messages);
            }
            throw err;
        }
    }

    static async deleteFarmer(id, profileId = null) {
        try {
            const farmer = await Farmer.findByPk(id);
            if (!farmer) {
                throw new Error('Farmer not found');
            }

            // Verify ownership if profileId is provided
            if (profileId && farmer.profile_id !== profileId) {
                throw new Error('Not authorized');
            }

            await farmer.destroy();
            return { message: 'Farmer deleted successfully' };
        } catch (err) {
            throw err;
        }
    }

    static async getAllFarmers(filters = {}) {
        try {
            const { search, profile_id, sort, page, limit, species } = filters;
            const where = {};

            // Filter by profile_id (required for scoping)
            if (profile_id) {
                where.profile_id = profile_id;
            }

            if (search) {
                where[Op.or] = [
                    { owner_name: { [Op.like]: `%${search}%` } },
                    { mobile: { [Op.like]: `%${search}%` } },
                    { email: { [Op.like]: `%${search}%` } },
                ];
            }

            const include = [{
                model: Animal,
                as: 'animals',
                required: !!species,
                where: species ? { species } : undefined
            }];

            const { parseSort, getPagination } = require('./../utils/query.utils');
            const order = parseSort(sort);
            const { limit: l, offset } = getPagination(page, limit);

            // Get total count for this profile (ignoring filters)
            const total_count = await Farmer.count({ where: { profile_id } });

            const { count: filtered_count, rows: farmers } = await Farmer.findAndCountAll({
                where,
                order,
                limit: l,
                offset,
                distinct: true,
                include
            });

            // Sign URLs and filter fields for nested animals
            await Promise.all(farmers.map(async (farmer) => {
                if (farmer.farmer_photo) {
                    farmer.dataValues.farmer_photo = await UploadService.getSignedUrl(farmer.farmer_photo);
                }

                if (farmer.animals && farmer.animals.length > 0) {
                    const allowedAnimalFields = [
                        'id', 'farmer_id', 'species', 'name', 'pet_id',
                        'breed', 'milk_yield', 'animal_id', 'notes', 'animal_photo'
                    ];

                    await Promise.all(farmer.animals.map(async (animal) => {
                        let signedPhoto = null;
                        if (animal.animal_photo) {
                            signedPhoto = await UploadService.getSignedUrl(animal.animal_photo);
                        }

                        // Filter attributes
                        const filteredData = {};
                        allowedAnimalFields.forEach(field => {
                            filteredData[field] = animal.dataValues[field];
                        });

                        filteredData.animal_photo = signedPhoto;
                        filteredData.animal_photo_path = animal.animal_photo;

                        animal.dataValues = filteredData;
                    }));
                }
            }));

            // Determine sort string for metadata
            const currentSort = sort || 'createdAt:desc';

            return {
                farmers,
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

module.exports = FarmerService;
