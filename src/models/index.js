const { sequelize } = require('../config/database');
const Inventory = require('./inventory.model');
const Profile = require('./profile.model');
const Farmer = require('./farmer.model');
const Animal = require('./animal.model');

const db = {
  sequelize,
  Inventory,
  Profile,
  Farmer,
  Animal,
};

// Define associations here
Farmer.hasMany(Animal, { foreignKey: 'farmer_id', as: 'animals' });
Animal.belongsTo(Farmer, { foreignKey: 'farmer_id', as: 'farmer' });

module.exports = db;