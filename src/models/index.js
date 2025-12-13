const { sequelize } = require('../config/database');
const Inventory = require('./inventory.model');
const Profile = require('./profile.model');


const db = {
  sequelize,
  Inventory,
  Profile
  // Farmer,
};

// Define associations here
// Example:
// db.Inventory.belongsTo(db.Farmer, { foreignKey: 'farmer_id' });
// db.Farmer.hasMany(db.Inventory, { foreignKey: 'farmer_id' });

module.exports = db;