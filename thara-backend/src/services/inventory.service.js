const Inventory = require('../models/inventory.model');
const InventoryLog = require('../models/inventory_log.model');
const { Op } = require('sequelize');
const { sequelize } = require('../config/database');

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
  static async createInventory(data, user) {
    const t = await sequelize.transaction();
    try {
      const item = await Inventory.create(data, { transaction: t });

      if (user) {
        await InventoryLog.create({
          inventory_item_id: item.id,
          product_name: item.product_name,
          product_type: item.product_type,
          action_type: 'CREATE',
          old_quantity: null,
          new_quantity: item.quantity,
          quantity_changed: item.quantity,
          changed_by_user_id: user.id,
          changed_by_user_name: user.display_name || `${user.first_name} ${user.last_name || ''}`.trim(),
          notes: data.notes || null,
        }, { transaction: t });
      }

      await t.commit();
      return item;
    } catch (err) {
      await t.rollback();
      if (err.name === 'SequelizeValidationError') {
        const messages = err.errors.map(e => e.message).join(', ');
        throw new Error(messages);
      }
      throw err;
    }
  }

  /* Update inventory item */
  static async updateInventory(id, data, user) {
    const t = await sequelize.transaction();
    try {
      const item = await Inventory.findByPk(id, { transaction: t });
      if (!item) {
        throw new Error('Inventory item not found');
      }

      const oldQuantity = item.quantity;
      await item.update(data, { transaction: t });

      if (user && 'quantity' in data && data.quantity !== oldQuantity) {
        await InventoryLog.create({
          inventory_item_id: item.id,
          product_name: item.product_name,
          product_type: item.product_type,
          action_type: 'UPDATE',
          old_quantity: oldQuantity,
          new_quantity: item.quantity,
          quantity_changed: item.quantity - oldQuantity,
          changed_by_user_id: user.id,
          changed_by_user_name: user.display_name || `${user.first_name} ${user.last_name || ''}`.trim(),
          notes: data.notes || null,
        }, { transaction: t });
      }

      await t.commit();
      return item;
    } catch (err) {
      await t.rollback();
      if (err.name === 'SequelizeValidationError') {
        const messages = err.errors.map(e => e.message).join(', ');
        throw new Error(messages);
      }
      throw err;
    }
  }

  /* Delete inventory item */
  static async deleteInventory(id, notes, user) {
    const t = await sequelize.transaction();
    try {
      const item = await Inventory.findByPk(id, { transaction: t });
      if (!item) {
        throw new Error('Inventory item not found');
      }

      const oldQuantity = item.quantity;
      const productName = item.product_name;
      const productType = item.product_type;

      // Ensure the log is generated FIRST while the inventory_item_id relationship is still valid
      if (user) {
        await InventoryLog.create({
          inventory_item_id: id,
          product_name: productName,
          product_type: productType,
          action_type: 'DELETE',
          old_quantity: oldQuantity,
          new_quantity: null,
          quantity_changed: -oldQuantity,
          changed_by_user_id: user.id,
          changed_by_user_name: user.display_name || `${user.first_name} ${user.last_name || ''}`.trim(),
          notes: notes || null,
        }, { transaction: t });
      }

      // Finally, destroy the item. The DB's ON DELETE SET NULL on the log table 
      // will transition 'inventory_item_id' from 'id' to 'NULL' behind the scenes.
      await item.destroy({ transaction: t });

      await t.commit();
      return { message: 'Inventory item deleted successfully' };
    } catch (err) {
      await t.rollback();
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

  /* Add Quantity using atomic transaction */
  static async addQuantity(id, quantityToAdd, notes, user) {
    const t = await sequelize.transaction();
    try {
      quantityToAdd = parseInt(quantityToAdd, 10);
      if (isNaN(quantityToAdd) || quantityToAdd <= 0) {
        throw new Error('Invalid quantity value. Must be a positive integer.');
      }

      const item = await Inventory.findByPk(id, { transaction: t });
      if (!item) {
        throw new Error('Inventory item not found');
      }

      const oldQuantity = item.quantity;
      // Atomically increment quantity using Sequelize's builtin method within transaction context
      await item.increment('quantity', { by: quantityToAdd, transaction: t });

      // We must reload since increment mutates DB but not immediately the JS object strictly (depending on options)
      await item.reload({ transaction: t });

      if (user) {
        await InventoryLog.create({
          inventory_item_id: item.id,
          product_name: item.product_name,
          product_type: item.product_type,
          action_type: 'ADD_QUANTITY',
          old_quantity: oldQuantity,
          new_quantity: item.quantity,
          quantity_changed: quantityToAdd,
          changed_by_user_id: user.id,
          changed_by_user_name: user.display_name || `${user.first_name} ${user.last_name || ''}`.trim(),
          notes: notes || null,
        }, { transaction: t });
      }

      await t.commit();
      return item;
    } catch (err) {
      await t.rollback();
      throw err;
    }
  }

  /* Get logs with pagination / filtering */
  static async getInventoryLogs(filters) {
    try {
      const { inventory_item_id, limit = 50, offset = 0, action_type, start_date, end_date, profile_id } = filters;
      const where = {};

      if (profile_id) {
        where.changed_by_user_id = profile_id;
      }

      if (inventory_item_id) {
        where.inventory_item_id = inventory_item_id;
      }

      if (action_type) {
        where.action_type = action_type;
      }

      if (start_date || end_date) {
        where.timestamp = {};
        if (start_date) where.timestamp[Op.gte] = new Date(start_date);
        if (end_date) where.timestamp[Op.lte] = new Date(end_date);
      }

      const limitNum = parseInt(limit, 10);
      const offsetNum = parseInt(offset, 10);

      const { rows, count } = await InventoryLog.findAndCountAll({
        where,
        order: [['timestamp', 'DESC']],
        limit: limitNum <= 200 ? limitNum : 200, // Max 200 limit
        offset: offsetNum,
      });

      return {
        data: rows,
        pagination: {
          total: count,
          limit: limitNum,
          offset: offsetNum,
          has_more: offsetNum + rows.length < count
        }
      };
    } catch (err) {
      throw err;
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