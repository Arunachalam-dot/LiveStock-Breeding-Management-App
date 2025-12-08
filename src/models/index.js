const { sequelize } = require('../config/database');
const Inventory = require('./inventory.model');


const db = {
  sequelize,
  Inventory,
  // Farmer,
};

// Define associations here
// Example:
// db.Inventory.belongsTo(db.Farmer, { foreignKey: 'farmer_id' });
// db.Farmer.hasMany(db.Inventory, { foreignKey: 'farmer_id' });

module.exports = db;