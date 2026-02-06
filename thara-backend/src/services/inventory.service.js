const Inventory = require('../models/inventory.model');
const { Op } = require('sequelize');

class InventoryService {
  /* Get all inventory items, optionally filtered by profile_id */
  static async getAllInventory(profileId = null) {
    try {
      const where = {};
      if (profileId) {
        where.profile_id = profileId;
      }
      return await Inventory.findAll({
        where,
        order: [['id', 'DESC']],
      });
    } catch (err) {
      throw new Error(`Error fetching inventory: ${err.message}`);
    }
  }

  /* Get inventory by ID */
  static async getInventoryById(id) {
    try {
      const item = await Inventory.findByPk(id);
      if (!item) {
        throw new Error('Inventory item not found');
      }
      return item;
    } catch (err) {
      throw err;
    }
  }

  /* Create new inventory item */
  static async createInventory(data) {
    try {
      return await Inventory.create(data);
    } catch (err) {
      if (err.name === 'SequelizeValidationError') {
        const messages = err.errors.map(e => e.message).join(', ');
        throw new Error(messages);
      }
      throw err;
    }
  }

  /* Update inventory item */
  static async updateInventory(id, data) {
    try {
      const item = await Inventory.findByPk(id);
      if (!item) {
        throw new Error('Inventory item not found');
      }

      await item.update(data);
      return item;
    } catch (err) {
      if (err.name === 'SequelizeValidationError') {
        const messages = err.errors.map(e => e.message).join(', ');
        throw new Error(messages);
      }
      throw err;
    }
  }

  /* Delete inventory item */
  static async deleteInventory(id) {
    try {
      const item = await Inventory.findByPk(id);
      if (!item) {
        throw new Error('Inventory item not found');
      }

      await item.destroy();
      return { message: 'Inventory item deleted successfully' };
    } catch (err) {
      throw err;
    }
  }

  /* Search inventory */
  static async searchInventory(searchTerm) {
    try {
      if (!searchTerm) {
        throw new Error('Search term is required');
      }

      return await Inventory.findAll({
        where: {
          [Op.or]: [
            { product_name: { [Op.like]: `%${searchTerm}%` } },
            { product_type: { [Op.like]: `%${searchTerm}%` } },
          ],
        },
        order: [['id', 'DESC']],
      });
    } catch (err) {
      throw err;
    }
  }

  // Sum revenue for a profile (for dashboard)
  // Reduce quantity of a product by name and profile ID
  static async reduceQuantityByName(productName, quantityToReduce, profileId) {
    try {
      const item = await Inventory.findOne({
        where: {
          product_name: productName,
          profile_id: profileId,
          product_type: 'straw'
        }
      });

      if (!item) {
        console.warn(`Inventory item not found for product: ${productName} and profile: ${profileId}`);
        return null;
      }

      const newQuantity = Math.max(0, item.quantity - quantityToReduce);
      await item.update({ quantity: newQuantity });
      return item;
    } catch (err) {
      console.error(`Error reducing inventory quantity: ${err.message}`);
      // We don't throw here to avoid failing the AI record creation if inventory update fails
      return null;
    }
  }

  /* Get inventory statistics */
  static async getInventoryStats() {
    try {
      const totalItems = await Inventory.count();
      const totalQuantity = await Inventory.sum('quantity');
      const lowStock = await Inventory.count({
        where: {
          quantity: { [Op.lt]: 10 },
        },
      });

      return {
        totalItems,
        totalQuantity: totalQuantity || 0,
        lowStock,
      };
    } catch (err) {
      throw new Error(`Error fetching inventory stats: ${err.message}`);
    }
  }
}

module.exports = InventoryService;