const { sequelize } = require('../config/database');
const Inventory = require('./inventory.model');
const Profile = require('./profile.model');
const Farmer = require('./farmer.model');
const Animal = require('./animal.model');
const Reminder = require('./reminder.model');
const Otp = require('./otp.model');
const Species = require('./species.model');
const Breed = require('./breed.model');
const CalvingPeriod = require('./calving_period.model');
const StrawType = require('./straw_type.model');
const AIRecord = require('./ai_record.model');
const InventoryLog = require('./inventory_log.model');
const Treatment = require('./treatment.model');

const db = {
  sequelize,
  Inventory,
  Profile,
  Farmer,
  Animal,
  Reminder,
  Otp,
  Species,
  Breed,
  CalvingPeriod,
  StrawType,
  AIRecord,
  InventoryLog,
  Treatment,
};

// Define associations here
Profile.hasMany(Farmer, { foreignKey: 'profile_id', as: 'farmers' });
Farmer.belongsTo(Profile, { foreignKey: 'profile_id', as: 'profile' });

Farmer.hasMany(Animal, { foreignKey: 'farmer_id', as: 'animals' });
Animal.belongsTo(Farmer, { foreignKey: 'farmer_id', as: 'farmer' });

Species.hasMany(Breed, { foreignKey: 'species_id', as: 'breeds' });
Breed.belongsTo(Species, { foreignKey: 'species_id', as: 'species' });

Inventory.belongsTo(Profile, { foreignKey: 'profile_id', as: 'doctor' });
Profile.hasMany(Inventory, { foreignKey: 'profile_id', as: 'inventories' });

Animal.belongsTo(Profile, { foreignKey: 'practitioner_id', as: 'practitioner' });
Profile.hasMany(Animal, { foreignKey: 'practitioner_id', as: 'assigned_animals' });

// AI Record associations
Animal.hasMany(AIRecord, { foreignKey: 'animal_id', as: 'ai_records' });
AIRecord.belongsTo(Animal, { foreignKey: 'animal_id', as: 'animal' });

Profile.hasMany(AIRecord, { foreignKey: 'user_id', as: 'created_ai_records' });
AIRecord.belongsTo(Profile, { foreignKey: 'user_id', as: 'creator' });

// Treatment associations
Animal.hasMany(Treatment, { foreignKey: 'animal_id', as: 'treatments' });
Treatment.belongsTo(Animal, { foreignKey: 'animal_id', as: 'animal' });

Profile.hasMany(Treatment, { foreignKey: 'user_id', as: 'created_treatments' });
Treatment.belongsTo(Profile, { foreignKey: 'user_id', as: 'creator' });

module.exports = db;