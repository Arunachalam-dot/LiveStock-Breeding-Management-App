const InventoryService = require('../services/inventory.service');

class InventoryController {
  /* GET /api/inventory - Get all inventory items (optionally filter by profile_id) */
  static async getAllInventory(req, res) {
    try {
      const { profile_id } = req.query;
      const items = await InventoryService.getAllInventory(profile_id);
      res.status(200).json({
        success: true,
        count: items.length,
        data: items,
      });
    } catch (err) {
      res.status(500).json({
        success: false,
        message: err.message,
      });
    }
  }

  /* GET /api/inventory/:id - Get single inventory item */
  static async getInventoryById(req, res) {
    try {
      const item = await InventoryService.getInventoryById(req.params.id);
      res.status(200).json({
        success: true,
        data: item,
      });
    } catch (err) {
      res.status(404).json({
        success: false,
        message: err.message,
      });
    }
  }

  /* POST /api/inventory - Create new inventory item */
  static async createInventory(req, res) {
    try {
      const item = await InventoryService.createInventory(req.body);
      res.status(201).json({
        success: true,
        message: 'Inventory item created successfully',
        data: item,
      });
    } catch (err) {
      res.status(400).json({
        success: false,
        message: err.message,
      });
    }
  }

  /* PUT /api/inventory/:id - Update inventory item */
  static async updateInventory(req, res) {
    try {
      const item = await InventoryService.updateInventory(req.params.id, req.body);
      res.status(200).json({
        success: true,
        message: 'Inventory item updated successfully',
        data: item,
      });
    } catch (err) {
      res.status(400).json({
        success: false,
        message: err.message,
      });
    }
  }

  /* DELETE /api/inventory/:id - Delete inventory item */
  static async deleteInventory(req, res) {
    try {
      const result = await InventoryService.deleteInventory(req.params.id);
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

  /* GET /api/inventory/search?q=searchTerm - Search inventory */
  static async searchInventory(req, res) {
    try {
      const items = await InventoryService.searchInventory(req.query.q);
      res.status(200).json({
        success: true,
        count: items.length,
        data: items,
      });
    } catch (err) {
      res.status(400).json({
        success: false,
        message: err.message,
      });
    }
  }
}

module.exports = InventoryController;