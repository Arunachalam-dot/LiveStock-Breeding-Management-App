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
      const item = await InventoryService.createInventory(req.body, req.user);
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
      const item = await InventoryService.updateInventory(req.params.id, req.body, req.user);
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
      const { notes } = req.body || {};
      const result = await InventoryService.deleteInventory(req.params.id, notes, req.user);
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

  /* PATCH /api/inventory/:id/add-quantity */
  static async addQuantity(req, res) {
    try {
      const { quantity_to_add, notes } = req.body;
      const item = await InventoryService.addQuantity(req.params.id, quantity_to_add, notes, req.user);
      res.status(200).json({
        success: true,
        message: 'Quantity added successfully',
        data: item,
      });
    } catch (err) {
      res.status(err.message === 'Inventory item not found' ? 404 : 400).json({
        success: false,
        message: err.message,
      });
    }
  }

  /* GET /api/inventory/logs */
  static async getLogs(req, res) {
    try {
      // By default scope to their own profile unless they are admin (future feature)
      const filters = {
        ...req.query,
        profile_id: req.user.id
      };

      const { data, pagination } = await InventoryService.getInventoryLogs(filters);
      res.status(200).json({
        success: true,
        data,
        pagination
      });
    } catch (err) {
      res.status(500).json({
        success: false,
        message: err.message,
      });
    }
  }

  /* GET /api/inventory/:id/logs */
  static async getItemLogs(req, res) {
    try {
      const filters = {
        ...req.query,
        inventory_item_id: req.params.id,
        profile_id: req.user.id
      };

      const { data, pagination } = await InventoryService.getInventoryLogs(filters);
      res.status(200).json({
        success: true,
        data,
        pagination
      });
    } catch (err) {
      res.status(500).json({
        success: false,
        message: err.message,
      });
    }
  }
}

module.exports = InventoryController;