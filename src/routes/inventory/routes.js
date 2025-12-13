const express = require('express');
const router = express.Router();
const InventoryController = require('../../controllers/inventory.controller');

/* GET /api/inventory/search?q=searchTerm */
router.get('/search', InventoryController.searchInventory);

router.get('/', InventoryController.getAllInventory);

router.get('/:id', InventoryController.getInventoryById);

router.post('/', (req, res, next) => {
  console.log('POST / route hit with body:', req.body);
  InventoryController.createInventory(req, res).catch(next);
});

router.put('/:id', InventoryController.updateInventory);

router.delete('/:id', InventoryController.deleteInventory);

module.exports = router;