const express = require('express');
const router = express.Router();
const InventoryController = require('../../controllers/inventory.controller');
const { protect } = require('../../middleware/auth.middleware');

// Apply protection to all inventory routes
router.use(protect);

/* GET /api/inventory/search?q=searchTerm */
router.get('/search', InventoryController.searchInventory);

/* GET /api/inventory/logs */
router.get('/logs', InventoryController.getLogs);

/* GET /api/inventory/:id/logs */
router.get('/:id/logs', InventoryController.getItemLogs);

router.get('/', InventoryController.getAllInventory);

router.get('/:id', InventoryController.getInventoryById);

router.post('/', (req, res, next) => {
  console.log('POST / route hit with body:', req.body);
  InventoryController.createInventory(req, res).catch(next);
});

router.put('/:id', InventoryController.updateInventory);

router.patch('/:id/add-quantity', InventoryController.addQuantity);

router.delete('/:id', InventoryController.deleteInventory);

module.exports = router;
