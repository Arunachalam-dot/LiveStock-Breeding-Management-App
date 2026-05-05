const { Profile, InventoryLog } = require('../models');
const InventoryService = require('../services/inventory.service');
const { sequelize } = require('../config/database');

async function runTest() {
    try {
        // 1. Setup a test profile
        await sequelize.sync({ alter: true }); // Ensure InventoryLog table exists

        // We'll borrow any random user as context for 'req.user'
        const user = await Profile.findOne();
        if (!user) throw new Error("Need at least one user in DB to run test");

        console.log(`\nUsing User context: ${user.display_name} (${user.id})`);

        // 2. CREATE
        console.log("\n--- TEST: CREATE Inventory ---");
        const itemData = {
            product_name: 'Test Semen Straw - Holstein',
            product_type: 'Holstein',
            quantity: 100,
            profile_id: user.id
        };
        const createdItem = await InventoryService.createInventory(itemData, user);
        console.log(`Created Item ID: ${createdItem.id} | Quantity: ${createdItem.quantity}`);

        // 3. UPDATE
        console.log("\n--- TEST: UPDATE Inventory ---");
        const updateData = { quantity: 120 };
        const updatedItem = await InventoryService.updateInventory(createdItem.id, updateData, user);
        console.log(`Updated Item Quantity (should be 120): ${updatedItem.quantity}`);

        // 4. ADD_QUANTITY
        console.log("\n--- TEST: ADD QUANTITY ---");
        const addedItem = await InventoryService.addQuantity(createdItem.id, 50, "Restock from supplier", user);
        console.log(`Added Quantity (+50). New Total (should be 170): ${addedItem.quantity}`);

        // 5. DELETE
        console.log("\n--- TEST: DELETE Inventory ---");
        await InventoryService.deleteInventory(createdItem.id, user);
        console.log(`Item ${createdItem.id} deleted.`);

        // 6. FETCH LOGS
        console.log("\n--- TEST: FETCH LOGS ---");
        const filters = { profile_id: user.id, inventory_item_id: createdItem.id };
        const logs = await InventoryService.getInventoryLogs(filters);

        console.log(`Total Logs directly related to Item ${createdItem.id}: ${logs.pagination.total}`);

        logs.data.forEach(log => {
            console.log(`Log [${log.action_type}] | ${log.old_quantity} -> ${log.new_quantity} | Delta: ${log.quantity_changed} | Notes: ${log.notes || 'N/A'}`);
        });

    } catch (err) {
        console.error("Test Error:", err);
    } finally {
        process.exit(0);
    }
}

runTest();
