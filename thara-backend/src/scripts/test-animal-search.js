const { Animal } = require('../models');
const AnimalService = require('../services/animal.service');

async function runTest() {
    try {
        console.log("--- TEST: Animal Search Scenarios ---");

        // We will test the functionality of AnimalService.getAllAnimals directly
        // Let's create a simulated req.user and req.query equivalent

        // 1. Search by pet_id
        const searchPetId = await AnimalService.getAllAnimals({ search: 'A001', sort: 'createdAt:desc' });
        console.log(`\nSearch 'A001': Found ${searchPetId.meta.filtered_count} animals`);

        // 2. Search by animal name
        const searchAnimalName = await AnimalService.getAllAnimals({ search: 'Bella' });
        console.log(`Search 'Bella': Found ${searchAnimalName.meta.filtered_count} animals`);

        // 3. Search by Farmer name (e.g. John)
        const searchFarmerName = await AnimalService.getAllAnimals({ search: 'John' });
        console.log(`Search 'John': Found ${searchFarmerName.meta.filtered_count} animals`);

        // 4. Search by Farmer phone (partial)
        const searchPhonePartial = await AnimalService.getAllAnimals({ search: '9876' });
        console.log(`Search '9876': Found ${searchPhonePartial.meta.filtered_count} animals`);

        // 5. Search by Farmer phone (full with prefix)
        const searchPhoneFull = await AnimalService.getAllAnimals({ search: '+91 9876543210' });
        console.log(`Search '+91 9876543210': Found ${searchPhoneFull.meta.filtered_count} animals`);

        // 6. Search empty
        const searchEmpty = await AnimalService.getAllAnimals({});
        console.log(`Search Empty: Found ${searchEmpty.meta.filtered_count} animals`);

        console.log("\nIf no errors crashed the script, syntax and logical DB configuration are correct.");

    } catch (err) {
        console.error("Test Error:", err);
    } finally {
        process.exit(0);
    }
}

runTest();
