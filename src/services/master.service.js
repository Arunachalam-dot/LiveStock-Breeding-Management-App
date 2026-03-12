const { Species, Breed, CalvingPeriod, StrawType, sequelize } = require('../models');
const { Op } = require('sequelize');

class MasterService {
    // --- Species & Breeds ---

    static async getAllSpecies() {
        return await Species.findAll({
            include: [{ model: Breed, as: 'breeds' }],
            order: [['name', 'ASC']]
        });
    }

    static async createSpecies(data) {
        return await Species.create(data);
    }

    static async updateSpecies(id, data) {
        const transaction = await sequelize.transaction();
        try {
            console.log(`[MasterService] Updating Species ${id}`, JSON.stringify(data));

            const species = await Species.findByPk(id, { transaction });
            if (!species) throw new Error('Species not found');

            // Update species name if provided
            const newName = data.name || data.animal_name;
            if (newName) {
                await species.update({ name: newName }, { transaction });
            }

            // Sync breeds if provided
            // 'breeds' alias 'species' in payload
            const breedsList = data.breeds || data.species;

            if (breedsList && Array.isArray(breedsList)) {
                console.log(`[MasterService] Syncing breeds: ${breedsList.length} items`);

                // Strategy: 
                // To safely handle both string and object inputs and ensure strict sync (what is sent is what exists):
                // We will fetch existing, compare, delete missing, create new.

                const existingBreeds = await Breed.findAll({ where: { species_id: id }, transaction });
                const existingNames = existingBreeds.map(b => b.name);

                const inputsToKeepNames = []; // Names we want to keep/have
                const detailedInputs = []; // Normalized inputs

                // Normalize inputs to objects { name, id? }
                for (const item of breedsList) {
                    if (typeof item === 'string') {
                        detailedInputs.push({ name: item });
                        inputsToKeepNames.push(item);
                    } else if (typeof item === 'object' && item.name) {
                        detailedInputs.push(item);
                        inputsToKeepNames.push(item.name);
                    }
                }

                // 1. Delete breeds that are NOT in the input list (by name or id)
                // For simplicity and to match the "string array" behavior requested (replace list), 
                // any existing breed whose name is NOT in the new list should be deleted.
                // (Assuming names are unique per species which is a reasonable constraint for a dropdown list)

                const namesToDelete = existingBreeds
                    .filter(b => !inputsToKeepNames.includes(b.name))
                    .map(b => b.name);

                if (namesToDelete.length > 0) {
                    console.log(`[MasterService] Deleting breeds: ${namesToDelete.join(', ')}`);
                    await Breed.destroy({
                        where: {
                            species_id: id,
                            name: { [Op.in]: namesToDelete }
                        },
                        transaction
                    });
                }

                // 2. Create new breeds that don't exist yet
                const namesToCreate = inputsToKeepNames.filter(name => !existingNames.includes(name));

                if (namesToCreate.length > 0) {
                    console.log(`[MasterService] Creating breeds: ${namesToCreate.join(', ')}`);
                    const newBreeds = namesToCreate.map(name => ({ name, species_id: id }));
                    await Breed.bulkCreate(newBreeds, { transaction });
                }

                // 3. Rename/Update logic? 
                // If the user sent Objects with IDs, we might want to update. 
                // But for the simplified "string list" payload, delete/create by name is safest to ensure exact match.
            }

            await transaction.commit();

            // Return updated structure
            return await Species.findByPk(id, { include: [{ model: Breed, as: 'breeds' }] });
        } catch (err) {
            await transaction.rollback();
            console.error('[MasterService] Update Error:', err);
            throw err;
        }
    }

    static async deleteSpecies(id) {
        const species = await Species.findByPk(id);
        if (!species) throw new Error('Species not found');
        return await species.destroy();
    }

    static async addBreed(speciesId, data) {
        const species = await Species.findByPk(speciesId);
        if (!species) throw new Error('Species not found');
        return await Breed.create({ ...data, species_id: speciesId });
    }

    static async updateBreed(id, data) {
        const breed = await Breed.findByPk(id);
        if (!breed) throw new Error('Breed not found');
        return await breed.update(data);
    }

    static async deleteBreed(id) {
        const breed = await Breed.findByPk(id);
        if (!breed) throw new Error('Breed not found');
        return await breed.destroy();
    }

    // --- Calving Periods ---

    static async getAllCalvingPeriods() {
        return await CalvingPeriod.findAll({ order: [['animal_type', 'ASC']] });
    }

    static async createCalvingPeriod(data) {
        return await CalvingPeriod.create(data);
    }

    static async updateCalvingPeriod(id, data) {
        const period = await CalvingPeriod.findByPk(id);
        if (!period) throw new Error('Calving period not found');
        return await period.update(data);
    }

    static async deleteCalvingPeriod(id) {
        const period = await CalvingPeriod.findByPk(id);
        if (!period) throw new Error('Calving period not found');
        return await period.destroy();
    }

    // --- Straw Types ---

    static async getAllStrawTypes() {
        return await StrawType.findAll({ order: [['straw_code', 'ASC']] });
    }

    static async createStrawType(data) {
        return await StrawType.create(data);
    }

    static async updateStrawType(id, data) {
        const straw = await StrawType.findByPk(id);
        if (!straw) throw new Error('Straw type not found');
        return await straw.update(data);
    }

    static async deleteStrawType(id) {
        const straw = await StrawType.findByPk(id);
        if (!straw) throw new Error('Straw type not found');
        return await straw.destroy();
    }
}

module.exports = MasterService;
